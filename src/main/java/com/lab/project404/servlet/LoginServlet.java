package com.lab.project404.servlet;

import com.lab.project404.util.DBConnection;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
    // Show login form
    request.getRequestDispatcher("/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String username = request.getParameter("username");
        String password = request.getParameter("password");

        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(
                     "SELECT u.id, u.username, u.password_hash, r.name AS role_name " +
                     "FROM users u JOIN user_roles r ON u.role_id = r.id WHERE u.username = ?")) {

            stmt.setString(1, username);

            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    String storedHash = rs.getString("password_hash");
                    boolean passwordMatches = password != null && password.equals(storedHash);

                    if (passwordMatches) {
                        HttpSession session = request.getSession();
                        session.setAttribute("userId", rs.getInt("id"));
                        session.setAttribute("username", rs.getString("username"));
                        boolean isAdmin = "ADMIN".equalsIgnoreCase(rs.getString("role_name"));
                        session.setAttribute("isAdmin", isAdmin);

                        if (isAdmin) {
                            response.sendRedirect(request.getContextPath() + "/admin/dashboard");
                        } else {
                            response.sendRedirect(request.getContextPath() + "/event");
                        }
                    } else {
                        // Fallback: check legacy admin_users table
                        try (PreparedStatement adminStmt = conn.prepareStatement(
                                "SELECT id, username FROM admin_users WHERE username = ? AND password = ?")) {
                            adminStmt.setString(1, username);
                            adminStmt.setString(2, password);
                            try (ResultSet adminRs = adminStmt.executeQuery()) {
                                if (adminRs.next()) {
                                    HttpSession session = request.getSession();
                                    session.setAttribute("userId", adminRs.getInt("id"));
                                    session.setAttribute("username", adminRs.getString("username"));
                                    session.setAttribute("isAdmin", true);
                                    response.sendRedirect(request.getContextPath() + "/admin/dashboard");
                                } else {
                                    request.setAttribute("error", "Invalid username or password");
                                    request.getRequestDispatcher("/login.jsp").forward(request, response);
                                }
                            }
                        }
                    }
                } else {
                    // Fallback: check legacy admin_users table when no users row found
                    try (PreparedStatement adminStmt = conn.prepareStatement(
                            "SELECT id, username FROM admin_users WHERE username = ? AND password = ?")) {
                        adminStmt.setString(1, username);
                        adminStmt.setString(2, password);
                        try (ResultSet adminRs = adminStmt.executeQuery()) {
                            if (adminRs.next()) {
                                HttpSession session = request.getSession();
                                session.setAttribute("userId", adminRs.getInt("id"));
                                session.setAttribute("username", adminRs.getString("username"));
                                session.setAttribute("isAdmin", true);
                                response.sendRedirect(request.getContextPath() + "/admin/dashboard");
                            } else {
                                request.setAttribute("error", "Invalid username or password");
                                request.getRequestDispatcher("/login.jsp").forward(request, response);
                            }
                        }
                    }
                }
            }
       } catch (SQLException e) {
    e.printStackTrace();
    request.setAttribute("error", "Database error occurred. Please try again later.");
    request.getRequestDispatcher("/login.jsp").forward(request, response);
}


    }
}