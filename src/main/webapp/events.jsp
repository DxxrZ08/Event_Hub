<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Explore Events</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/style.css">
</head>
<body>
    <header class="main-header">
        <div class="container">
            <h1>Explore Events</h1>
            <div class="nav-links">
                <a href="${pageContext.request.contextPath}/" class="nav-link">Home</a>
                <a href="${pageContext.request.contextPath}/event/add" class="nav-cta btn-primary">Host Event</a>
            </div>
        </div>
    </header>

    <main class="container">
        <section>
            <p class="muted" style="margin: 8px 0 16px;">Find upcoming and featured events. Join and make the most of your time!</p>
            <c:if test="${empty events}">
                <div class="no-data">No events available right now 😢</div>
            </c:if>

            <div class="events-grid">
                <c:forEach var="event" items="${events}">
                    <article class="event-card">
                        <c:if test="${event.featured}">
                            <div class="ribbon">FEATURED</div>
                        </c:if>
                        <h2>${event.name}</h2>
                        <div class="event-meta">
                            <span class="chip">📅 ${event.date}</span>
                            <span class="chip">📍 ${event.venue}</span>
                            <c:if test="${not empty event.category}">
                                <span class="badge badge-category">${event.category}</span>
                            </c:if>
                        </div>
                        <p class="muted" style="margin-top: 8px;">${event.description}</p>
                        <div class="actions" style="margin-top: 12px;">
                            <a href="${pageContext.request.contextPath}/event/view/${event.id}" class="button outline">View Details</a>
                        </div>
                    </article>
                </c:forEach>
            </div>
        </section>
    </main>
</body>
</html>
