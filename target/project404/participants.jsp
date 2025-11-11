<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Event Registration System - Participants</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/style.css">
</head>
<body>
    <div class="container">
        <header>
            <h1>Participants List</h1>
            <nav>
                <a href="${pageContext.request.contextPath}/">Home</a>
                <a href="${pageContext.request.contextPath}/event">Events</a>
                <a href="${pageContext.request.contextPath}/participant" class="active">Participants</a>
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
            <div class="table-responsive">
                <table>
                    <thead>
                        <tr>
                            <th>Name</th>
                            <th>Email</th>
                            <th>Contact</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="participant" items="${participants}">
                            <tr>
                                <td>${participant.name}</td>
                                <td>${participant.email}</td>
                                <td>${participant.contact}</td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
            
            <c:if test="${empty participants}">
                <p class="no-data">No participants found.</p>
            </c:if>
        </main>

        <footer>
            <p>&copy; 2025 Event Registration System. All rights reserved.</p>
        </footer>
    </div>
    <script src="${pageContext.request.contextPath}/resources/js/theme.js"></script>
</body>
</html>