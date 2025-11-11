<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page isErrorPage="true"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Error - Event Registration System</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/style.css">
</head>
<body>
    <div class="container">
        <header>
            <h1>Oops! Something went wrong</h1>
            <nav>
                <a href="${pageContext.request.contextPath}/event">Back to Events</a>
            </nav>
        </header>

        <main>
            <div class="error-container" style="text-align: center; padding: 40px;">
                <h2>Error ${pageContext.errorData.statusCode}</h2>
                <p>${pageContext.exception.message}</p>
                <p style="margin-top: 20px;">
                    Please try again or contact the administrator if the problem persists.
                </p>
            </div>
        </main>

        <footer>
            <p>&copy; 2025 Event Registration System. All rights reserved.</p>
        </footer>
    </div>
           <script src="${pageContext.request.contextPath}/resources/js/theme.js"></script>
</body>
</html>