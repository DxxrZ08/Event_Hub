package com.lab.project404.dao;

import com.lab.project404.model.ActivityLog;
import com.lab.project404.util.DBConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

public class ActivityLogDAO {
    
    public List<ActivityLog> getLogs(Date startDate, Date endDate, String actionType) {
        List<ActivityLog> logs = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
            "SELECT id, username, action, event_name, details, timestamp " +
            "FROM activity_logs WHERE 1=1");
        
        List<Object> params = new ArrayList<>();
        
        if (startDate != null) {
            sql.append(" AND DATE(timestamp) >= ?");
            params.add(new java.sql.Date(startDate.getTime()));
        }
        
        if (endDate != null) {
            sql.append(" AND DATE(timestamp) <= ?");
            params.add(new java.sql.Date(endDate.getTime()));
        }
        
        if (actionType != null && !actionType.trim().isEmpty()) {
            sql.append(" AND action = ?");
            params.add(actionType);
        }
        
        sql.append(" ORDER BY timestamp DESC");
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql.toString())) {
            
            // Set parameters
            for (int i = 0; i < params.size(); i++) {
                stmt.setObject(i + 1, params.get(i));
            }
            
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    logs.add(new ActivityLog(
                        rs.getLong("id"),
                        rs.getString("username"),
                        rs.getString("action"),
                        rs.getString("event_name"),
                        rs.getString("details"),
                        rs.getTimestamp("timestamp")
                    ));
                }
            }
        } catch (SQLException e) {
            throw new RuntimeException("Error fetching activity logs", e);
        }
        
        return logs;
    }
    
    public void logActivity(String username, String action, String eventName, String details) {
        String sql = "INSERT INTO activity_logs (username, action, event_name, details) VALUES (?, ?, ?, ?)";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, username);
            stmt.setString(2, action);
            stmt.setString(3, eventName);
            stmt.setString(4, details);
            
            stmt.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("Error logging activity", e);
        }
    }
}