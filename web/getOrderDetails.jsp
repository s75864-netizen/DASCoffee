<%@ page import="java.sql.*" %>
<%
    String orderID = request.getParameter("orderID");
    if(orderID == null) { out.print("<p>No order ID provided</p>"); return; }
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/dassystem", "root", "admin");
        String orderSql = "SELECT o.orderID, o.orderDate, o.orderTime, o.orderStatus, c.username as customerName, c.phoneNumber FROM orders o JOIN customer c ON o.userID = c.userID WHERE o.orderID = ?";
        pstmt = conn.prepareStatement(orderSql);
        pstmt.setInt(1, Integer.parseInt(orderID));
        rs = pstmt.executeQuery();
        if(rs.next()) {
%>
            <div class="order-info"><p><strong>Order ID:</strong> #<%= rs.getInt("orderID") %></p><p><strong>Customer:</strong> <%= rs.getString("customerName") %></p><p><strong>Phone:</strong> <%= rs.getString("phoneNumber") != null ? rs.getString("phoneNumber") : "-" %></p><p><strong>Date:</strong> <%= rs.getString("orderDate") %></p><p><strong>Time:</strong> <%= rs.getString("orderTime") %></p><p><strong>Status:</strong> <%= rs.getString("orderStatus") %></p></div>
<%
        }
        rs.close(); pstmt.close();
        String itemsSql = "SELECT p.productName, oi.quantity, oi.subtotal, p.price FROM orderItem oi JOIN product p ON oi.productID = p.productID WHERE oi.orderID = ?";
        pstmt = conn.prepareStatement(itemsSql);
        pstmt.setInt(1, Integer.parseInt(orderID));
        rs = pstmt.executeQuery();
        double total = 0;
%>
        <h4>Order Items:</h4>
        <table class="items-table"><thead><tr><th>Product</th><th>Quantity</th><th>Price (RM)</th><th>Subtotal (RM)</th></tr></thead><tbody>
<%
        while(rs.next()) {
            total += rs.getDouble("subtotal");
%>
            <tr><td><%= rs.getString("productName") %></td><td><%= rs.getInt("quantity") %></td><td>RM <%= String.format("%.2f", rs.getDouble("price")) %></td><td>RM <%= String.format("%.2f", rs.getDouble("subtotal")) %></td></tr>
<%
        }
%>
        </tbody><tfoot><tr style="font-weight: bold;"><td colspan="3" style="text-align: right;">Grand Total:</td><td>RM <%= String.format("%.2f", total) %></td></tr></tfoot></table>
<%
    } catch(Exception e) { out.print("<p class='error'>Error: " + e.getMessage() + "</p>"); }
    finally { try { if(rs != null) rs.close(); if(pstmt != null) pstmt.close(); if(conn != null) conn.close(); } catch(Exception e) {} }
%>