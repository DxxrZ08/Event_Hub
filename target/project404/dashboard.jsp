<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard - Event Registration System</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/style.css">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
</head>
<body class="admin-dashboard">
    <header>
        <div class="container">
            <h1>Admin Dashboard</h1>
            <nav>
                <a href="${pageContext.request.contextPath}/event" class="button outline">Back to Events</a>
                <a href="${pageContext.request.contextPath}/logs.jsp" class="button">Activity Logs</a>
                <c:choose>
                    <c:when test="${not empty sessionScope.username}">
                        <span class="nav-user">${sessionScope.username}</span>
                        <form action="${pageContext.request.contextPath}/logout" method="post" style="display:inline;">
                            <button type="submit" class="button danger">Logout</button>
                        </form>
                    </c:when>
                    <c:otherwise>
                        <a href="${pageContext.request.contextPath}/login" class="button">Login</a>
                    </c:otherwise>
                </c:choose>
            </nav>
        </div>
    </header>

    <main>
        <div class="container">
            <!-- Summary Cards -->
            <div class="summary-cards">
                <div class="card">
                    <div class="card-content">
                        <h3>Total Events</h3>
                        <p class="number">${stats.totalEvents}</p>
                        <p class="subtitle">Upcoming: ${stats.upcomingEvents}</p>
                    </div>
                </div>
                <div class="card">
                    <div class="card-content">
                        <h3>Total Registrations</h3>
                        <p class="number">${stats.totalRegistrations}</p>
                        <p class="subtitle">Early Bird: ${stats.earlyBirdRegistrations}</p>
                    </div>
                </div>
                <div class="card">
                    <div class="card-content">
                        <h3>Categories</h3>
                        <p class="number">${categoryStats.size()}</p>
                        <p class="subtitle">Active Categories</p>
                    </div>
                </div>
            </div>

            <!-- Charts Section -->
            <div class="charts-section">
                <div class="chart-container">
                    <h3>Registration Trend</h3>
                    <canvas id="registrationTrendChart"></canvas>
                </div>
                <div class="chart-container">
                    <h3>Category Distribution</h3>
                    <canvas id="categoryDistributionChart"></canvas>
                </div>
            </div>

            <!-- Popular Events Table -->
            <div class="table-section">
                <h3>Popular Events</h3>
                <div class="table-responsive">
                    <table>
                        <thead>
                            <tr>
                                <th>Event Name</th>
                                <th>Registrations</th>
                                <th>Capacity</th>
                                <th>Utilization</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="event" items="${popularEvents}">
                                <tr>
                                    <td>${event.name}</td>
                                    <td>${event.registrations}</td>
                                    <td>${event.capacity}</td>
                                    <td>
                                        <div class="progress-bar">
                                            <div class="progress" style="width: ${ (event.registrations / event.capacity) * 100 }%"></div>
                                        </div>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- Recent Activity -->
            <div class="activity-section">
                <h3>Recent Activity</h3>
                <div class="activity-feed">
                    <c:forEach var="log" items="${recentLogs}">
                        <div class="activity-item">
                            <span class="activity-icon ${log.action.toLowerCase()}"></span>
                            <div class="activity-content">
                                <p class="activity-text">
                                    <strong>${log.username}</strong> ${log.action.toLowerCase()} 
                                    <c:if test="${not empty log.eventName}">
                                        event <strong>${log.eventName}</strong>
                                    </c:if>
                                </p>
                                <p class="activity-time">
                                    <fmt:formatDate value="${log.timestamp}" pattern="MMM dd, yyyy HH:mm"/>
                                </p>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </div>
        </div>
    </main>

    <script src="${pageContext.request.contextPath}/resources/js/theme.js"></script>
    <script>
        // Registration Trend Chart
        (function() {
            const trendEl = document.getElementById('registrationTrendChart');
            if (trendEl) {
                const trendCtx = trendEl.getContext('2d');
                new Chart(trendCtx, {
                    type: 'line',
                    data: {
                        labels: ${registrationTrendLabels},
                        datasets: [{
                            label: 'Registrations',
                            data: ${registrationTrendData},
                            borderColor: 'rgb(52, 152, 219)',
                            tension: 0.3
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false
                    }
                });
            }
        })();

        // Category Distribution Chart
        (function() {
            const categoryEl = document.getElementById('categoryDistributionChart');
            if (categoryEl) {
                const categoryCtx = categoryEl.getContext('2d');
                new Chart(categoryCtx, {
                    type: 'doughnut',
                    data: {
                        labels: ${categoryLabels},
                        datasets: [{
                            data: ${categoryData},
                            backgroundColor: [
                                '#3498db',
                                '#2ecc71',
                                '#e74c3c',
                                '#f1c40f',
                                '#9b59b6'
                            ]
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false
                    }
                });
            }
        })();

        // Real-time updates
        function updateStats() {
            fetch('${pageContext.request.contextPath}/admin/dashboard/stats')
                .then(response => response.json())
                .then(data => {
                    // Update charts and statistics
                    // Implementation details here
                });
        }

        // Update stats every 30 seconds
        setInterval(updateStats, 30000);
    </script>
</body>
</html>