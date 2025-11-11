<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Event Registration System - ${event == null ? 'Add New Event' : 'Edit Event'}</title>
   <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/style.css">
</head>
<body>
    <div class="container">
        <header>
            <h1>${event == null ? 'Add New Event' : 'Edit Event'}</h1>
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
            <form action="${pageContext.request.contextPath}/event" method="post" class="form">
                <input type="hidden" name="action" value="${event == null ? 'add' : 'edit'}">
                <c:if test="${event != null}">
                    <input type="hidden" name="id" value="${event.id}">
                </c:if>

                <div class="form-group">
                    <label for="name">Event Name:</label>
                    <input type="text" id="name" name="name" value="${event.name}" required>
                </div>

                <div class="form-group">
                    <label for="date">Date:</label>
                    <input type="date" id="date" name="date" value="${event.date}" required>
                </div>

                <div class="form-group">
                    <label for="venue">Venue:</label>
                    <input type="text" id="venue" name="venue" value="${event.venue}" required>
                </div>

                <div class="form-group">
                    <label for="capacity">Capacity:</label>
                    <input type="number" id="capacity" name="capacity" value="${event.capacity}" min="1" required>
                </div>

                <div class="form-group">
                    <label for="description">Description:</label>
                    <textarea id="description" name="description" rows="4" required>${event.description}</textarea>
                </div>

                <div class="form-actions">
                    <button type="submit" class="button primary">${event == null ? 'Add Event' : 'Update Event'}</button>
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
        // Set minimum date to today (guarded)
        document.addEventListener('DOMContentLoaded', function() {
            const dateInput = document.getElementById('date');
            if (!dateInput) return;
            const today = new Date().toISOString().split('T')[0];
            dateInput.min = today;
        });
   </script>
</body>
</html>