<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Event Registration System - Register for Event</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/style.css">
</head>
<body>
    <div class="container">
        <header>
            <h1>Register for Event</h1>
            <nav>
                <a href="${pageContext.request.contextPath}/">Home</a>
                <a href="${pageContext.request.contextPath}/event">Events</a>
                <c:choose>
                    <c:when test="${not empty sessionScope.username}">
                        <span class="nav-user">${sessionScope.username}</span>
                        <c:if test="${sessionScope.isAdmin}">
                            <a href="${pageContext.request.contextPath}/admin/dashboard" class="button">Dashboard</a>
                        </c:if>
                        <form action="${pageContext.request.contextPath}/logout" method="post" style="display:inline;">
                            <button type="submit" class="button">Logout</button>
                        </form>
                    </c:when>
                    <c:otherwise>
                        <a href="${pageContext.request.contextPath}/login" class="button">Login</a>
                    </c:otherwise>
                </c:choose>
            </nav>
        </header>

        <main>
            <form action="${pageContext.request.contextPath}/participant" method="post" class="form">
                <input type="hidden" name="action" value="register">
                <input type="hidden" name="eventId" value="${eventId}">

                <div class="form-group">
                    <label for="name">Name:</label>
                    <input type="text" id="name" name="name" required>
                </div>

                <div class="form-group">
                    <label for="email">Email:</label>
                    <input type="email" id="email" name="email" required>
                </div>

                <div class="form-group">
                    <label for="contact">Contact Number:</label>
                    <input type="tel" id="contact" name="contact" required>
                </div>

                <div class="form-actions">
                    <button type="submit" class="button primary">Register</button>
                    <a href="${pageContext.request.contextPath}/event" class="button">Cancel</a>
                </div>
            </form>
        </main>

        <footer>
            <p>&copy; 2025 Event Registration System. All rights reserved.</p>
        </footer>
    </div>

    <script src="${pageContext.request.contextPath}/resources/js/theme.js"></script>
    <script>
        // Basic form validation
        document.querySelector('form').addEventListener('submit', function(e) {
            const email = document.getElementById('email').value;
            const contact = document.getElementById('contact').value;
            
            if (!email.includes('@')) {
                alert('Please enter a valid email address');
                e.preventDefault();
                return;
            }

            if (!/^\d{10}$/.test(contact.replace(/[\s-]/g, ''))) {
                alert('Please enter a valid 10-digit contact number');
                e.preventDefault();
                return;
            }
        });
    </script>
</body>
</html>