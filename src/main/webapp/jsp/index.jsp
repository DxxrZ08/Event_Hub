<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Event Registration System - Events</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <div class="container">
        <header>
            <h1>Event Registration System</h1>
            <nav>
                <a href="${pageContext.request.contextPath}/event" class="active">Events</a>
                <a href="${pageContext.request.contextPath}/participant">Participants</a>
                <a href="${pageContext.request.contextPath}/event/add" class="button">Add New Event</a>
            </nav>
        </header>

        <main>
            <section class="events-grid">
                <c:forEach var="event" items="${events}">
                    <div class="event-card">
                        <h2>${event.name}</h2>
                        <p class="date">Date: ${event.date}</p>
                        <p class="venue">Venue: ${event.venue}</p>
                        <p class="capacity">Capacity: ${event.capacity}</p>
                        <p class="description">${event.description}</p>
                        <div class="actions">
                            <a href="${pageContext.request.contextPath}/participant/register?eventId=${event.id}" class="button primary">Register</a>
                            <a href="${pageContext.request.contextPath}/participant/event/${event.id}" class="button">View Participants</a>
                            <a href="${pageContext.request.contextPath}/event/edit/${event.id}" class="button">Edit</a>
                            <form action="${pageContext.request.contextPath}/event" method="post" style="display: inline;">
                                <input type="hidden" name="action" value="delete">
                                <input type="hidden" name="id" value="${event.id}">
                                <button type="submit" class="button danger" onclick="return confirm('Are you sure you want to delete this event?')">Delete</button>
                            </form>
                        </div>
                    </div>
                </c:forEach>
            </section>
        </main>

        <footer>
            <p>&copy; 2025 Event Registration System. All rights reserved.</p>
        </footer>
    </div>
</body>
</html>