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
import java.util.ArrayList;
import java.util.List;

@WebServlet("/event/*")
public class EventServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String pathInfo = request.getPathInfo();
        
        if (pathInfo == null || pathInfo.equals("/")) {
            // List all events
            listEvents(request, response);
        } else if (pathInfo.equals("/add")) {
            // Show add event form
            request.getRequestDispatcher("/jsp/addEvent.jsp").forward(request, response);
        } else if (pathInfo.startsWith("/edit/")) {
            // Show edit event form
            int eventId = Integer.parseInt(pathInfo.substring(6));
            getEvent(request, response, eventId);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        
        if ("add".equals(action)) {
            addEvent(request, response);
        } else if ("edit".equals(action)) {
            updateEvent(request, response);
        } else if ("delete".equals(action)) {
            deleteEvent(request, response);
        }
    }

    private void listEvents(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery("SELECT * FROM events ORDER BY date")) {

            List<Event> events = new ArrayList<>();
            while (rs.next()) {
                Event event = new Event();
                event.setId(rs.getInt("id"));
                event.setName(rs.getString("name"));
                event.setDate(rs.getDate("date"));
                event.setVenue(rs.getString("venue"));
                event.setCapacity(rs.getInt("capacity"));
                event.setDescription(rs.getString("description"));
                events.add(event);
            }
            
            request.setAttribute("events", events);
            request.getRequestDispatcher("/jsp/index.jsp").forward(request, response);
        } catch (SQLException e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }

    private void getEvent(HttpServletRequest request, HttpServletResponse response, int eventId)
            throws ServletException, IOException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement("SELECT * FROM events WHERE id = ?")) {
            
            stmt.setInt(1, eventId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    Event event = new Event();
                    event.setId(rs.getInt("id"));
                    event.setName(rs.getString("name"));
                    event.setDate(rs.getDate("date"));
                    event.setVenue(rs.getString("venue"));
                    event.setCapacity(rs.getInt("capacity"));
                    event.setDescription(rs.getString("description"));
                    
                    request.setAttribute("event", event);
                    request.getRequestDispatcher("/jsp/addEvent.jsp").forward(request, response);
                } else {
                    response.sendError(HttpServletResponse.SC_NOT_FOUND);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }

    private void addEvent(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(
                     "INSERT INTO events (name, date, venue, capacity, description) VALUES (?, ?, ?, ?, ?)")) {
            
            stmt.setString(1, request.getParameter("name"));
            stmt.setDate(2, Date.valueOf(request.getParameter("date")));
            stmt.setString(3, request.getParameter("venue"));
            stmt.setInt(4, Integer.parseInt(request.getParameter("capacity")));
            stmt.setString(5, request.getParameter("description"));
            
            stmt.executeUpdate();
            response.sendRedirect(request.getContextPath() + "/event");
        } catch (SQLException e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }

    private void updateEvent(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(
                     "UPDATE events SET name=?, date=?, venue=?, capacity=?, description=? WHERE id=?")) {
            
            stmt.setString(1, request.getParameter("name"));
            stmt.setDate(2, Date.valueOf(request.getParameter("date")));
            stmt.setString(3, request.getParameter("venue"));
            stmt.setInt(4, Integer.parseInt(request.getParameter("capacity")));
            stmt.setString(5, request.getParameter("description"));
            stmt.setInt(6, Integer.parseInt(request.getParameter("id")));
            
            stmt.executeUpdate();
            response.sendRedirect(request.getContextPath() + "/event");
        } catch (SQLException e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }

    private void deleteEvent(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement("DELETE FROM events WHERE id=?")) {
            
            stmt.setInt(1, Integer.parseInt(request.getParameter("id")));
            stmt.executeUpdate();
            response.sendRedirect(request.getContextPath() + "/event");
        } catch (SQLException e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }
}