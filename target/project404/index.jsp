<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>EventHub - Discover Amazing Events</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(20px); }
            to { opacity: 1; transform: translateY(0); }
        }
        .hero-content {
            animation: fadeIn 1s ease-out;
        }
        html {
            scroll-behavior: smooth;
        }
    </style>
<body>
    <!-- Theme Switcher Button -->
    <div class="theme-switcher">
        <button class="theme-toggle-btn" id="themeToggle" aria-label="Toggle dark mode">
            <i class="fa fa-moon"></i>
        </button>
    </div>

    <!-- Header Navigation -->
    <header class="main-header">
        <div class="container">
            <a href="${pageContext.request.contextPath}/" class="logo">
                <h1><span>Event</span>Hub</h1>
            </a>
            <nav>
                <a href="${pageContext.request.contextPath}/event" class="nav-link">Browse Events</a>
                <a href="${pageContext.request.contextPath}/event/add" class="nav-link">Create Event</a>
                
                <!-- Login / Logout & Admin links -->
                <c:choose>
                    <c:when test="${not empty sessionScope.username}">
                        <span class="nav-user">Hello, ${sessionScope.username}</span>
                        <c:if test="${sessionScope.isAdmin}">
                            <a href="${pageContext.request.contextPath}/admin/dashboard" class="nav-link">Dashboard</a>
                        </c:if>
                        <form action="${pageContext.request.contextPath}/logout" method="post" style="display:inline;">
                            <button type="submit" class="nav-cta btn-primary">Logout</button>
                        </form>
                    </c:when>
                    <c:otherwise>
                        <a href="${pageContext.request.contextPath}/login" class="nav-cta btn-primary">Login</a>
                    </c:otherwise>
                </c:choose>
            </nav>
        </div>
    </header>

        <!-- Hero Section -->
        <section class="hero-section">
            <div class="container">
                <div class="hero-content">
                    <h1>Discover Amazing Events</h1>
                    <p>Join, Create, and Manage Events with Ease</p>
                    <div class="hero-buttons">
                        <a href="${pageContext.request.contextPath}/event" class="btn btn-primary">Explore Events</a>
                        <a href="${pageContext.request.contextPath}/event/add" class="button outline" style="color: white; border-color: rgba(255,255,255,0.5);">Host an Event</a>
                    </div>
                </div>
            </div>
        </section>

        <!-- Features Section -->
        <section class="container">
            <h2 class="center" style="margin: var(--space-xl) 0 var(--space-lg);">Why Choose EventHub?</h2>
            <div class="grid-3">
                <div class="card">
                    <div class="card-content">
                        <h3>🌐 All-in-One Event Platform</h3>
                        <p class="muted">Manage, register, and host events easily on our comprehensive platform.</p>
                    </div>
                </div>
                <div class="card">
                    <div class="card-content">
                        <h3>⚡ Seamless Management</h3>
                        <p class="muted">Track participants & activities effortlessly with our intuitive tools.</p>
                    </div>
                </div>
                <div class="card">
                    <div class="card-content">
                        <h3>🔒 Secure & Reliable</h3>
                        <p class="muted">Built on robust Java EE & JDBC for maximum security and reliability.</p>
                    </div>
                </div>
            </div>
        </section>

        <!-- Footer -->
        <footer class="main-footer">
            <div class="container">
                <p>© 2025 EventHub | Crafted with ❤️ by Project404 Team</p>
                <div class="footer-section" style="margin-top: var(--space-md);">
                    <a href="#" style="margin: 0 var(--space-sm);">Terms</a>
                    <a href="#" style="margin: 0 var(--space-sm);">Privacy</a>
                    <a href="#" style="margin: 0 var(--space-sm);">Contact</a>
                </div>
            </div>
        </footer>

    <script src="${pageContext.request.contextPath}/resources/js/theme.js"></script>
</body>
</html>
