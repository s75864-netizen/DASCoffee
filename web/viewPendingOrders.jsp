<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html>
<head>
    <title>Pending Orders - Barista</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
<div class="container">
    <h2>Pending Orders</h2>
    <%
        if(session.getAttribute("username") == null || !"barista".equals(session.getAttribute("role"))) {
            response.sendRedirect("login.jsp");
            return;
        }
        String success = request.getParameter("success");
        String error = request.getParameter("error");
        if(success != null) out.println("<div class='message success'>" + success + "</div>");
        if(error != null) out.println("<div class='message error'>Error: " + error + "</div>");
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/dassystem", "root", "admin");
            String sql = "SELECT o.orderID, o.orderDate, TIME_FORMAT(o.orderTime, '%h:%i %p') as formattedTime, o.orderStatus, c.username FROM orders o INNER JOIN customer c ON o.userID = c.userID WHERE o.orderStatus = 'Pending' ORDER BY o.orderDate DESC, o.orderTime DESC";
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
    %>
    <table class="orders-table"><thead><tr><th>Order ID</th><th>Customer</th><th>Date</th><th>Time</th><th>Status</th><th>Action</th></tr></thead><tbody>
    <%
        boolean hasOrders = false;
        while(rs.next()) { hasOrders = true;
    %>
        <tr><td><%= rs.getInt("orderID") %></td><td><%= rs.getString("username") %></td><td><%= rs.getDate("orderDate") %></td><td><%= rs.getString("formattedTime") %></td><td><%= rs.getString("orderStatus") %></td><td><form action="updateOrderStatus.jsp" method="post"><input type="hidden" name="orderID" value="<%= rs.getInt("orderID") %>"><button type="submit" class="complete-btn">Complete Order</button></form></td></tr>
    <%
        }
        if(!hasOrders) out.println("<tr><td colspan='6' style='text-align:center; padding:20px;'>No pending orders found.</td></tr>");
    %>
    </tbody></table>
    <%
        } catch(Exception e) { out.println("<div class='error'>Error: " + e.getMessage() + "</div>");
        } finally { try { if(rs != null) rs.close(); if(pstmt != null) pstmt.close(); if(conn != null) conn.close(); } catch(Exception e) {} }
    %>
    <br><a href="baristaDashboard.jsp" class="back-btn">Back to Dashboard</a>
</div>
</body>
</html>