<%@ page import="java.sql.*" %>
<%
    if(session.getAttribute("username") == null || !"manager".equals(session.getAttribute("role"))) {
        response.sendRedirect("login.jsp");
        return;
    }
    String username = (String) session.getAttribute("username");
    int totalBaristas = 0, totalCashiers = 0, totalCustomers = 0, pendingOrders = 0;
    double todaySales = 0;
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/dassystem", "root", "admin");
        ResultSet rs = conn.createStatement().executeQuery("SELECT COUNT(*) as count FROM barista"); if(rs.next()) totalBaristas = rs.getInt("count"); rs.close();
        rs = conn.createStatement().executeQuery("SELECT COUNT(*) as count FROM cashier"); if(rs.next()) totalCashiers = rs.getInt("count"); rs.close();
        rs = conn.createStatement().executeQuery("SELECT COUNT(*) as count FROM customer"); if(rs.next()) totalCustomers = rs.getInt("count"); rs.close();
        rs = conn.createStatement().executeQuery("SELECT COUNT(*) as count FROM orders WHERE orderStatus = 'Pending'"); if(rs.next()) pendingOrders = rs.getInt("count"); rs.close();
        PreparedStatement pstmt = conn.prepareStatement("SELECT COALESCE(SUM(paymentAmount), 0) as total FROM payment WHERE paymentDate = CURDATE() AND paymentStatus = 'Completed'");
        rs = pstmt.executeQuery(); if(rs.next()) todaySales = rs.getDouble("total");
        rs.close(); pstmt.close(); conn.close();
    } catch(Exception e) { e.printStackTrace(); }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Manager Dashboard - Coffee Shop</title>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
<div class="header"><h1>Coffee Shop Management System</h1><p>Store Manager Dashboard</p></div>
<div class="container">
    <div class="welcome-card"><h2>Welcome, <%= username %>!</h2><p>Manage your staff and track business performance</p></div>
    <div class="stats-grid">
        <div class="stat-box"><div class="stat-number"><%= totalBaristas %></div><div class="stat-label">Baristas</div></div>
        <div class="stat-box"><div class="stat-number"><%= totalCashiers %></div><div class="stat-label">Cashiers</div></div>
        <div class="stat-box"><div class="stat-number"><%= totalCustomers %></div><div class="stat-label">Customers</div></div>
        <div class="stat-box"><div class="stat-number"><%= pendingOrders %></div><div class="stat-label">Pending Orders</div></div>
        <div class="stat-box"><div class="stat-number">RM <%= String.format("%.2f", todaySales) %></div><div class="stat-label">Today's Sales</div></div>
    </div>
    <div class="menu-grid">
        <a href="manageStaff.jsp" class="menu-card"><div class="menu-icon"></div><h3>Staff Management</h3><p>Manage baristas and cashiers</p></a>
        <a href="reports.jsp" class="menu-card"><div class="menu-icon"></div><h3>Sales Reports</h3><p>View sales analytics and reports</p></a>
    </div>
    <div style="text-align: center;"><a href="logout.jsp" class="logout-btn">Logout</a></div>
</div>
<div class="footer"><p>&copy; 2026 DAS Coffee System - Serving the best beverages</p></div>
</body>
</html>