<%@ page contentType="text/html" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login - Event Registration System</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/style.css">
</head>
<body>
    <div class="container">
        <header>
            <h1>Login</h1>
            <nav>
                <a href="${pageContext.request.contextPath}/">Home</a>
                <a href="${pageContext.request.contextPath}/event">Events</a>
                <c:choose>
                    <c:when test="${not empty sessionScope.username}">
                        <span class="nav-user">${sessionScope.username}</span>
                      <form action="${pageContext.request.contextPath}/logout" method="post" class="login-form">

                            <button type="submit" class="button">Logout</button>
                        </form>
                    </c:when>
                    <c:otherwise>
                        <a href="${pageContext.request.contextPath}/login" class="button">Login</a>
                    </c:otherwise>
                </c:choose>
            </nav>
        </header>

        <!-- If already logged in, redirect appropriately -->
       <c:choose>
    <c:when test="${not empty sessionScope.username and sessionScope.isAdmin}">
        <c:redirect url="${pageContext.request.contextPath}/admin/dashboard" />
    </c:when>
    <c:when test="${not empty sessionScope.username}">
        <c:redirect url="${pageContext.request.contextPath}/event" />
    </c:when>
</c:choose>


        <main>
            <div class="form-container">
                <form action="${pageContext.request.contextPath}/login" method="post" class="login-form">
                    <c:if test="${error != null}">
                        <div class="error-message">
                            ${error}
                        </div>
                    </c:if>
                    
                    <div class="form-group">
                        <label for="username">Username:</label>
                        <input type="text" id="username" name="username" required>
                    </div>

                    <div class="form-group">
                        <label for="password">Password:</label>
                        <input type="password" id="password" name="password" required>
                    </div>

                    <div class="form-actions">
                        <button type="submit" class="button primary">Login</button>
                    </div>
                </form>
            </div>
        </main>

        <footer>
            <p>&copy; 2025 Event Registration System. All rights reserved.</p>
        </footer>
    </div>
    <script src="${pageContext.request.contextPath}/resources/js/theme.js"></script>
</body>
</html>