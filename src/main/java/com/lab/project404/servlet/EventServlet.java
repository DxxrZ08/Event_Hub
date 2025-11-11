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
    private static final String FEATURED_EVENTS_QUERY = 
        "SELECT e.*, COUNT(r.id) as registered_count " +
        "FROM events e LEFT JOIN registrations r ON e.id = r.event_id " +
        "WHERE e.featured = true " +
        "GROUP BY e.id ORDER BY e.date LIMIT 5";
    
    private static final String LIST_EVENTS_QUERY = 
        "SELECT e.*, COUNT(r.id) as registered_count " +
        "FROM events e LEFT JOIN registrations r ON e.id = r.event_id " +
        "GROUP BY e.id ";
        
    private static final String SEARCH_EVENTS_QUERY = 
        "SELECT e.*, COUNT(r.id) as registered_count " +
        "FROM events e LEFT JOIN registrations r ON e.id = r.event_id " +
        "WHERE LOWER(e.name) LIKE ? OR LOWER(e.venue) LIKE ? OR e.category = ? " +
        "GROUP BY e.id ";
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String pathInfo = request.getPathInfo();
        
        if (pathInfo == null || pathInfo.equals("/")) {
            // List all events with search/filter
            String searchQuery = request.getParameter("search");
            String category = request.getParameter("category");
            String sortBy = request.getParameter("sortBy");
            listEvents(request, response, searchQuery, category, sortBy);
        } else if (pathInfo.equals("/add")) {
            // Show add event form
            loadEventCategories(request);
            request.getRequestDispatcher("/addEvent.jsp").forward(request, response);
        } else if (pathInfo.startsWith("/edit/")) {
            // Show edit event form
            int eventId = Integer.parseInt(pathInfo.substring(6));
            loadEventCategories(request);
            getEvent(request, response, eventId);
        } else if (pathInfo.startsWith("/view/")) {
            // View event details page
            int eventId = Integer.parseInt(pathInfo.substring(6));
            getEventDetails(request, response, eventId);
        } else if (pathInfo.equals("/featured")) {
            // Get featured events for homepage carousel
            getFeaturedEvents(request, response);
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

    private void listEvents(HttpServletRequest request, HttpServletResponse response, 
            String searchQuery, String category, String sortBy)
            throws ServletException, IOException {
        try (Connection conn = DBConnection.getConnection()) {
            StringBuilder sql = new StringBuilder(LIST_EVENTS_QUERY);
            List<Object> params = new ArrayList<>();
            boolean featuredOnly = "true".equals(request.getParameter("featured"));

            // Add search conditions if provided
            if (searchQuery != null && !searchQuery.trim().isEmpty()) {
                sql.append("WHERE (LOWER(e.name) LIKE ? OR LOWER(e.venue) LIKE ? OR LOWER(e.description) LIKE ?) ");
                String searchPattern = "%" + searchQuery.toLowerCase() + "%";
                params.add(searchPattern);
                params.add(searchPattern);
                params.add(searchPattern);
            }

            // Add category filter if provided
            if (category != null && !category.trim().isEmpty()) {
            sql.append(searchQuery == null ? "WHERE" : "AND");
            sql.append(" e.category = ? ");
            params.add(category);
        }

        // Add sorting
        sql.append("ORDER BY ");
        if ("capacity".equals(sortBy)) {
            sql.append("(e.capacity - COUNT(r.id)) DESC");
        } else if ("newest".equals(sortBy)) {
            sql.append("e.created_at DESC");
        } else {
            sql.append("e.date");
        }
        
        // Add limit if needed
        if (featuredOnly) {
            sql.append(" LIMIT 5");
        }            try (PreparedStatement stmt = conn.prepareStatement(sql.toString())) {
                // Set parameters
                for (int i = 0; i < params.size(); i++) {
                    stmt.setObject(i + 1, params.get(i));
                }

                ResultSet rs = stmt.executeQuery();
                List<Event> events = new ArrayList<>();
                while (rs.next()) {
                    Event event = mapResultSetToEvent(rs);
                    events.add(event);
                }

                // Get categories for filter dropdown
                loadEventCategories(request);
                
                request.setAttribute("events", events);
                request.setAttribute("searchQuery", searchQuery);
                request.setAttribute("selectedCategory", category);
                request.setAttribute("sortBy", sortBy);
                request.getRequestDispatcher("/events.jsp").forward(request, response);

            }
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
                    request.getRequestDispatcher("/addEvent.jsp").forward(request, response);
                } else {
                    response.sendError(HttpServletResponse.SC_NOT_FOUND);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }

    private void getEventDetails(HttpServletRequest request, HttpServletResponse response, int eventId)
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
                    // optional fields if present
                    try { event.setCategory(rs.getString("category")); } catch (SQLException ignore) {}
                    try { event.setFeatured(rs.getBoolean("featured")); } catch (SQLException ignore) {}
                    try { event.setEarlyBirdLimit(rs.getInt("early_bird_limit")); } catch (SQLException ignore) {}
                    
                    request.setAttribute("event", event);
                    request.getRequestDispatcher("/eventDetails.jsp").forward(request, response);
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
                     "UPDATE events SET name=?, date=?, venue=?, capacity=?, description=?, " +
                     "category=?, featured=?, early_bird_limit=?, registration_deadline=? WHERE id=?")) {
            
            stmt.setString(1, request.getParameter("name"));
            stmt.setDate(2, Date.valueOf(request.getParameter("date")));
            stmt.setString(3, request.getParameter("venue"));
            stmt.setInt(4, Integer.parseInt(request.getParameter("capacity")));
            stmt.setString(5, request.getParameter("description"));
            stmt.setString(6, request.getParameter("category"));
            stmt.setBoolean(7, request.getParameter("featured") != null);
            stmt.setInt(8, Integer.parseInt(request.getParameter("earlyBirdLimit")));
            
            String deadline = request.getParameter("registrationDeadline");
            if (deadline != null && !deadline.trim().isEmpty()) {
                stmt.setTimestamp(9, Timestamp.valueOf(deadline.replace("T", " ") + ":00"));
            } else {
                stmt.setNull(9, Types.TIMESTAMP);
            }
            
            stmt.setInt(10, Integer.parseInt(request.getParameter("id")));
            
            stmt.executeUpdate();
            response.sendRedirect(request.getContextPath() + "/event");
        } catch (SQLException e) {
            e.printStackTrace();
            request.setAttribute("error", "Failed to update event: " + e.getMessage());
            getEvent(request, response, Integer.parseInt(request.getParameter("id")));
        }
    }
    
    private void loadEventCategories(HttpServletRequest request) throws ServletException {
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery("SELECT * FROM event_categories ORDER BY name")) {
            
            List<String> categories = new ArrayList<>();
            while (rs.next()) {
                categories.add(rs.getString("name"));
            }
            request.setAttribute("categories", categories);
        } catch (SQLException e) {
            throw new ServletException("Failed to load event categories", e);
        }
    }
    
    private Event mapResultSetToEvent(ResultSet rs) throws SQLException {
        Event event = new Event();
        event.setId(rs.getInt("id"));
        event.setName(rs.getString("name"));
        event.setDate(rs.getDate("date"));
        event.setVenue(rs.getString("venue"));
        event.setCapacity(rs.getInt("capacity"));
        event.setDescription(rs.getString("description"));
        event.setCategory(rs.getString("category"));
        event.setFeatured(rs.getBoolean("featured"));
        event.setEarlyBirdLimit(rs.getInt("early_bird_limit"));
        event.setRegistrationDeadline(rs.getTimestamp("registration_deadline"));
        event.setCreatedAt(rs.getTimestamp("created_at"));
        event.setUpdatedAt(rs.getTimestamp("updated_at"));
        event.setRegisteredParticipants(rs.getInt("registered_count"));
        return event;
    }
    
    private void getFeaturedEvents(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(FEATURED_EVENTS_QUERY)) {
            
            ResultSet rs = stmt.executeQuery();
            List<Event> featuredEvents = new ArrayList<>();
            while (rs.next()) {
                featuredEvents.add(mapResultSetToEvent(rs));
            }
            
            request.setAttribute("featuredEvents", featuredEvents);
            request.getRequestDispatcher("/featured.jsp").forward(request, response);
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