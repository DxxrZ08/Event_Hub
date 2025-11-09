package com.lab.project404.servlet;

import com.lab.project404.model.Participant;
import com.lab.project404.model.Registration;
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

@WebServlet("/participant/*")
public class ParticipantServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String pathInfo = request.getPathInfo();
        
        if (pathInfo == null || pathInfo.equals("/")) {
            // List all participants
            listParticipants(request, response);
        } else if (pathInfo.equals("/register")) {
            // Show registration form
            int eventId = Integer.parseInt(request.getParameter("eventId"));
            request.setAttribute("eventId", eventId);
            request.getRequestDispatcher("/jsp/registerParticipant.jsp").forward(request, response);
        } else if (pathInfo.startsWith("/event/")) {
            // List participants for a specific event
            int eventId = Integer.parseInt(pathInfo.substring(7));
            listEventParticipants(request, response, eventId);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        
        if ("register".equals(action)) {
            registerParticipant(request, response);
        }
    }

    private void listParticipants(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery("SELECT * FROM participants ORDER BY name")) {

            List<Participant> participants = new ArrayList<>();
            while (rs.next()) {
                Participant participant = new Participant();
                participant.setId(rs.getInt("id"));
                participant.setName(rs.getString("name"));
                participant.setEmail(rs.getString("email"));
                participant.setContact(rs.getString("contact"));
                participants.add(participant);
            }
            
            request.setAttribute("participants", participants);
            request.getRequestDispatcher("/jsp/participants.jsp").forward(request, response);
        } catch (SQLException e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }

    private void listEventParticipants(HttpServletRequest request, HttpServletResponse response, int eventId)
            throws ServletException, IOException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(
                     "SELECT p.* FROM participants p " +
                     "JOIN registrations r ON p.id = r.participant_id " +
                     "WHERE r.event_id = ? ORDER BY p.name")) {
            
            stmt.setInt(1, eventId);
            ResultSet rs = stmt.executeQuery();

            List<Participant> participants = new ArrayList<>();
            while (rs.next()) {
                Participant participant = new Participant();
                participant.setId(rs.getInt("id"));
                participant.setName(rs.getString("name"));
                participant.setEmail(rs.getString("email"));
                participant.setContact(rs.getString("contact"));
                participants.add(participant);
            }
            
            request.setAttribute("eventId", eventId);
            request.setAttribute("participants", participants);
            request.getRequestDispatcher("/jsp/participants.jsp").forward(request, response);
        } catch (SQLException e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }

    private void registerParticipant(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            // First, check if participant already exists
            int participantId;
            try (PreparedStatement checkStmt = conn.prepareStatement(
                    "SELECT id FROM participants WHERE email = ?")) {
                checkStmt.setString(1, request.getParameter("email"));
                ResultSet rs = checkStmt.executeQuery();
                
                if (rs.next()) {
                    participantId = rs.getInt("id");
                } else {
                    // Insert new participant
                    try (PreparedStatement insertStmt = conn.prepareStatement(
                            "INSERT INTO participants (name, email, contact) VALUES (?, ?, ?)",
                            Statement.RETURN_GENERATED_KEYS)) {
                        
                        insertStmt.setString(1, request.getParameter("name"));
                        insertStmt.setString(2, request.getParameter("email"));
                        insertStmt.setString(3, request.getParameter("contact"));
                        insertStmt.executeUpdate();
                        
                        ResultSet keys = insertStmt.getGeneratedKeys();
                        keys.next();
                        participantId = keys.getInt(1);
                    }
                }
            }

            // Register participant for the event
            try (PreparedStatement regStmt = conn.prepareStatement(
                    "INSERT INTO registrations (event_id, participant_id) VALUES (?, ?)")) {
                
                regStmt.setInt(1, Integer.parseInt(request.getParameter("eventId")));
                regStmt.setInt(2, participantId);
                regStmt.executeUpdate();
            }

            conn.commit();
            response.sendRedirect(request.getContextPath() + "/event");
        } catch (SQLException e) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        }
    }
}