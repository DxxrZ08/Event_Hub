<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Activity Logs - Admin Dashboard</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/style.css">
     <style>
        .filters-section {
            background: white;
            border-radius: var(--border-radius);
            padding: 1.5rem;
            margin-bottom: 2rem;
            box-shadow: var(--box-shadow);
        }

        .filters-form {
            display: flex;
            gap: 1rem;
            flex-wrap: wrap;
            align-items: flex-end;
        }

        .filters-form .form-group {
            flex: 1;
            min-width: 200px;
            margin-bottom: 0;
        }

        .badge {
            padding: 0.25rem 0.5rem;
            border-radius: 20px;
            font-size: 0.875rem;
            font-weight: 500;
            color: white;
        }

        .badge.create { background-color: #2ecc71; }
        .badge.update { background-color: #3498db; }
        .badge.delete { background-color: #e74c3c; }
        .badge.register { background-color: #f1c40f; }
        .badge.cancel { background-color: #95a5a6; }

        @media (max-width: 768px) {
            .filters-form {
                flex-direction: column;
            }

            .filters-form .form-group {
                width: 100%;
                margin-bottom: 1rem;
            }
        }
    </style>
</head>
<body class="admin-dashboard">
    <header>
        <div class="container">
            <h1>Activity Logs</h1>
            <nav>
                <a href="${pageContext.request.contextPath}/admin/dashboard" class="button">Back to Dashboard</a>
                <c:choose>
                    <c:when test="${not empty sessionScope.username}">
                        <span class="nav-user">${sessionScope.username}</span>
                        <form action="${pageContext.request.contextPath}/logout" method="post" style="display:inline;">
                            <button type="submit" class="button">Logout</button>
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
            <!-- Filters -->
            <div class="filters-section">
                <form action="${pageContext.request.contextPath}/admin/dashboard/logs" method="get" class="filters-form">
                    <div class="form-group">
                        <label for="startDate">Start Date</label>
                        <input type="date" id="startDate" name="startDate" value="${param.startDate}">
                    </div>
                    <div class="form-group">
                        <label for="endDate">End Date</label>
                        <input type="date" id="endDate" name="endDate" value="${param.endDate}">
                    </div>
                    <div class="form-group">
                        <label for="actionType">Action Type</label>
                        <select id="actionType" name="actionType">
                            <option value="">All Actions</option>
                            <option value="CREATE" ${param.actionType == 'CREATE' ? 'selected' : ''}>Create</option>
                            <option value="UPDATE" ${param.actionType == 'UPDATE' ? 'selected' : ''}>Update</option>
                            <option value="DELETE" ${param.actionType == 'DELETE' ? 'selected' : ''}>Delete</option>
                            <option value="REGISTER" ${param.actionType == 'REGISTER' ? 'selected' : ''}>Register</option>
                            <option value="CANCEL" ${param.actionType == 'CANCEL' ? 'selected' : ''}>Cancel</option>
                        </select>
                    </div>
                    <div class="form-group">
                        <button type="submit" class="button primary">Apply Filters</button>
                        <a href="${pageContext.request.contextPath}/admin/dashboard/logs" class="button">Clear</a>
                    </div>
                </form>
            </div>

            <!-- Logs Table -->
            <div class="table-section">
                <div class="table-responsive">
                    <table>
                        <thead>
                            <tr>
                                <th>Date & Time</th>
                                <th>User</th>
                                <th>Action</th>
                                <th>Event</th>
                                <th>Details</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="log" items="${logs}">
                                <tr>
                                    <td>
                                        <fmt:formatDate value="${log.timestamp}" pattern="MMM dd, yyyy HH:mm:ss"/>
                                    </td>
                                    <td>${log.username}</td>
                                    <td>
                                        <span class="badge ${log.action.toLowerCase()}">${log.action}</span>
                                    </td>
                                    <td>${log.eventName}</td>
                                    <td>${log.details}</td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </main>

   
  <script src="${pageContext.request.contextPath}/resources/js/theme.js"></script>
</body>
</html>