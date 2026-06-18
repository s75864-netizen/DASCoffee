<%@ page import="java.sql.*, java.text.*, java.util.*" %>
<%@ page import="java.text.SimpleDateFormat, java.util.Date" %>
<!DOCTYPE html>
<html>
<head>
    <title>Today's Orders</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
<div class="container">
    <h2>Today's Orders (<%= new SimpleDateFormat("dd/MM/yyyy").format(new Date()) %>)</h2>
    <%
        if(session.getAttribute("role") == null) { response.sendRedirect("login.jsp"); return; }
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/dassystem", "root", "admin");
            String sql = "SELECT o.orderID, c.username, o.orderStatus, TIME_FORMAT(o.orderTime, '%h:%i %p') as formattedTime FROM orders o INNER JOIN customer c ON o.userID = c.userID WHERE o.orderDate = CURDATE() ORDER BY o.orderTime DESC";
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
    %>
    <table class="orders-table"><thead><tr><th>Order ID</th><th>Customer</th><th>Status</th><th>Time</th></tr></thead><tbody>
    <%
        boolean hasOrders = false;
        while(rs.next()){ hasOrders = true; %>
            <tr><td><%= rs.getInt("orderID") %></td><td><%= rs.getString("username") %></td><td><%= rs.getString("orderStatus") %></td><td><%= rs.getString("formattedTime") != null ? rs.getString("formattedTime") : "N/A" %></td></tr>
    <%  }
        if(!hasOrders) out.println("<tr><td colspan='4' style='text-align: center;'>No orders placed today</td></tr>");
    %>
    </tbody></table>
    <%
        } catch(Exception e) { out.println("<div style='color:red;'>Error: " + e.getMessage() + "</div>");
        } finally { try { if(rs != null) rs.close(); if(pstmt != null) pstmt.close(); if(conn != null) conn.close(); } catch(Exception e) {} }
    %>
    <a href="baristaDashboard.jsp" class="back-btn">Back to Dashboard</a>
</div>
</body>
</html>