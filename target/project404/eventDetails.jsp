<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>${event.name} • Event Details</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/style.css">
</head>
<body>
<header class="main-header">
    <div class="container">
        <a href="${pageContext.request.contextPath}/" class="logo"><h1><span>Event</span>Hub</h1></a>
        <nav class="nav-links">
            <a href="${pageContext.request.contextPath}/event" class="nav-link">Browse Events</a>
            <a href="${pageContext.request.contextPath}/event/add" class="nav-cta btn-primary">Host Event</a>
        </nav>
    </div>
</header>

<main class="container">
    <section class="card" style="max-width: 900px; margin: 24px auto;">
        <h2 style="margin-bottom: 8px;">${event.name}</h2>
        <div class="event-meta" style="margin-bottom: 12px;">
            <span class="chip">📅 ${event.date}</span>
            <span class="chip">📍 ${event.venue}</span>
            <c:if test="${not empty event.category}">
                <span class="badge badge-category">${event.category}</span>
            </c:if>
            <c:if test="${event.featured}">
                <span class="badge" style="background:#f59e0b;color:#fff;">Featured</span>
            </c:if>
        </div>
        <p class="muted" style="margin-bottom: 16px;">${event.description}</p>
        <div class="grid-3">
            <div class="card">
                <div class="card-content">
                    <h3>Capacity</h3>
                    <p class="number">${event.capacity}</p>
                </div>
            </div>
            <c:if test="${event.earlyBirdLimit > 0}">
                <div class="card">
                    <div class="card-content">
                        <h3>Early Bird</h3>
                        <p class="number">${event.earlyBirdLimit}</p>
                    </div>
                </div>
            </c:if>
            <c:if test="${not empty event.registrationDeadline}">
                <div class="card">
                    <div class="card-content">
                        <h3>Register Before</h3>
                        <p class="number">${event.registrationDeadline}</p>
                    </div>
                </div>
            </c:if>
        </div>
        <div class="form-actions" style="margin-top: 12px;">
            <a href="${pageContext.request.contextPath}/event" class="button ghost">Back to Events</a>
            <a href="#" class="button primary">Register</a>
        </div>
    </section>
</main>
</body>
</html>
