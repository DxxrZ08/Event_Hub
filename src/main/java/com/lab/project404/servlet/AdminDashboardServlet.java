package com.lab.project404.servlet;

import com.lab.project404.model.Event;
import com.lab.project404.util.DBConnection;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.*;
import java.util.*;
import java.sql.Date;
import com.google.gson.Gson;

@WebServlet("/admin/dashboard/*")
public class AdminDashboardServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String pathInfo = request.getPathInfo();
        
        if (pathInfo == null || pathInfo.equals("/")) {
            // Show main dashboard
            loadDashboardData(request, response);
        } else if (pathInfo.equals("/stats")) {
            // Return JSON statistics for AJAX updates
            loadStatistics(request, response);
        } else if (pathInfo.equals("/logs")) {
            // Show activity logs
            loadActivityLogs(request, response);
        }
    }

    private void loadDashboardData(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try (Connection conn = DBConnection.getConnection()) {
            // Load summary statistics
            Map<String, Object> stats = new HashMap<>();
            
            // Total events
            try (PreparedStatement stmt = conn.prepareStatement(
                    "SELECT COUNT(*) as total_events, " +
                    "SUM(CASE WHEN date >= CURRENT_DATE() THEN 1 ELSE 0 END) as upcoming_events " +
                    "FROM events")) {
                ResultSet rs = stmt.executeQuery();
                if (rs.next()) {
                    stats.put("totalEvents", rs.getInt("total_events"));
                    stats.put("upcomingEvents", rs.getInt("upcoming_events"));
                }
            }
            
            // Total registrations
            try (PreparedStatement stmt = conn.prepareStatement(
                    "SELECT COUNT(*) as total_registrations, " +
                    "SUM(CASE WHEN is_early_bird THEN 1 ELSE 0 END) as early_bird_registrations " +
                    "FROM registrations")) {
                ResultSet rs = stmt.executeQuery();
                if (rs.next()) {
                    stats.put("totalRegistrations", rs.getInt("total_registrations"));
                    stats.put("earlyBirdRegistrations", rs.getInt("early_bird_registrations"));
                }
            }
            
            // Popular events (top 5)
            List<Map<String, Object>> popularEvents = new ArrayList<>();
            try (PreparedStatement stmt = conn.prepareStatement(
                    "SELECT e.*, COUNT(r.id) as registration_count " +
                    "FROM events e LEFT JOIN registrations r ON e.id = r.event_id " +
                    "GROUP BY e.id ORDER BY registration_count DESC LIMIT 5")) {
                ResultSet rs = stmt.executeQuery();
                while (rs.next()) {
                    Map<String, Object> event = new HashMap<>();
                    event.put("id", rs.getInt("id"));
                    event.put("name", rs.getString("name"));
                    event.put("registrations", rs.getInt("registration_count"));
                    event.put("capacity", rs.getInt("capacity"));
                    popularEvents.add(event);
                }
            }
            
            // Recent activity logs
            List<Map<String, Object>> recentLogs = new ArrayList<>();
            try (PreparedStatement stmt = conn.prepareStatement(
                    "SELECT l.*, e.name as event_name, u.username " +
                    "FROM event_logs l " +
                    "LEFT JOIN events e ON l.event_id = e.id " +
                    "LEFT JOIN users u ON l.user_id = u.id " +
                    "ORDER BY l.created_at DESC LIMIT 10")) {
                ResultSet rs = stmt.executeQuery();
                while (rs.next()) {
                    Map<String, Object> log = new HashMap<>();
                    log.put("action", rs.getString("action_type"));
                    log.put("details", rs.getString("action_details"));
                    log.put("eventName", rs.getString("event_name"));
                    log.put("username", rs.getString("username"));
                    log.put("timestamp", rs.getTimestamp("created_at"));
                    recentLogs.add(log);
                }
            }
            
            // Category distribution
            Map<String, Integer> categoryStats = new HashMap<>();
            try (PreparedStatement stmt = conn.prepareStatement(
                    "SELECT category, COUNT(*) as count FROM events GROUP BY category")) {
                ResultSet rs = stmt.executeQuery();
                while (rs.next()) {
                    categoryStats.put(rs.getString("category"), rs.getInt("count"));
                }
            }

            request.setAttribute("stats", stats);
            request.setAttribute("popularEvents", popularEvents);
            request.setAttribute("recentLogs", recentLogs);
            request.setAttribute("categoryStats", categoryStats);
            
            request.getRequestDispatcher("/dashboard.jsp").forward(request, response);
        } catch (SQLException e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }

    private void loadStatistics(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try (Connection conn = DBConnection.getConnection()) {
            Map<String, Object> stats = new HashMap<>();
            
            // Registration trend (last 7 days)
            try (PreparedStatement stmt = conn.prepareStatement(
                    "SELECT DATE(r.registration_date) as date, COUNT(*) as count " +
                    "FROM registrations r " +
                    "WHERE r.registration_date >= DATE_SUB(CURRENT_DATE(), INTERVAL 7 DAY) " +
                    "GROUP BY DATE(r.registration_date) " +
                    "ORDER BY date")) {
                ResultSet rs = stmt.executeQuery();
                Map<String, Integer> registrationTrend = new HashMap<>();
                while (rs.next()) {
                    registrationTrend.put(
                        rs.getDate("date").toString(),
                        rs.getInt("count")
                    );
                }
                stats.put("registrationTrend", registrationTrend);
            }
            
            // Capacity utilization
            try (PreparedStatement stmt = conn.prepareStatement(
                    "SELECT e.id, e.name, e.capacity, COUNT(r.id) as registered " +
                    "FROM events e LEFT JOIN registrations r ON e.id = r.event_id " +
                    "WHERE e.date >= CURRENT_DATE() " +
                    "GROUP BY e.id ORDER BY e.date LIMIT 10")) {
                ResultSet rs = stmt.executeQuery();
                List<Map<String, Object>> capacityStats = new ArrayList<>();
                while (rs.next()) {
                    Map<String, Object> event = new HashMap<>();
                    event.put("name", rs.getString("name"));
                    event.put("capacity", rs.getInt("capacity"));
                    event.put("registered", rs.getInt("registered"));
                    capacityStats.add(event);
                }
                stats.put("capacityStats", capacityStats);
            }
            
            response.setContentType("application/json");
            Gson gson = new Gson();
            response.getWriter().write(gson.toJson(stats));
        } catch (SQLException e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }

    private void loadActivityLogs(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String startDate = request.getParameter("startDate");
        String endDate = request.getParameter("endDate");
        String actionType = request.getParameter("actionType");
        
        try (Connection conn = DBConnection.getConnection()) {
            StringBuilder sql = new StringBuilder(
                "SELECT l.*, e.name as event_name, u.username " +
                "FROM event_logs l " +
                "LEFT JOIN events e ON l.event_id = e.id " +
                "LEFT JOIN users u ON l.user_id = u.id WHERE 1=1 "
            );
            List<Object> params = new ArrayList<>();
            
            if (startDate != null && !startDate.trim().isEmpty()) {
                try {
                    sql.append("AND l.created_at >= ? ");
                    params.add(Date.valueOf(startDate));
                } catch (IllegalArgumentException e) {
                    // Log invalid date format
                    getServletContext().log("Invalid start date format: " + startDate);
                }
            }
            if (endDate != null && !endDate.trim().isEmpty()) {
                try {
                    sql.append("AND l.created_at < DATE_ADD(?, INTERVAL 1 DAY) ");
                    params.add(Date.valueOf(endDate));
                } catch (IllegalArgumentException e) {
                    // Log invalid date format
                    getServletContext().log("Invalid end date format: " + endDate);
                }
            }
            if (actionType != null && !actionType.trim().isEmpty()) {
                sql.append("AND l.action_type = ? ");
                params.add(actionType);
            }
            
            sql.append("ORDER BY l.created_at DESC");
            
            try (PreparedStatement stmt = conn.prepareStatement(sql.toString())) {
                for (int i = 0; i < params.size(); i++) {
                    stmt.setObject(i + 1, params.get(i));
                }
                
                ResultSet rs = stmt.executeQuery();
                List<Map<String, Object>> logs = new ArrayList<>();
                while (rs.next()) {
                    Map<String, Object> log = new HashMap<>();
                    log.put("action", rs.getString("action_type"));
                    log.put("details", rs.getString("action_details"));
                    log.put("eventName", rs.getString("event_name"));
                    log.put("username", rs.getString("username"));
                    log.put("timestamp", rs.getTimestamp("created_at"));
                    logs.add(log);
                }
                
                request.setAttribute("logs", logs);
                request.getRequestDispatcher("/logs.jsp").forward(request, response);
            }
        } catch (SQLException e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }
}