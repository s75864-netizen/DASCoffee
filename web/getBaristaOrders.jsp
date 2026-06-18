<%@ page import="java.sql.*" %>
<%
    String status = request.getParameter("status");
    if(status == null) status = "Pending";
    
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/dassystem", "root", "admin");
        
        String sql = "SELECT o.orderID, o.orderDate, o.orderTime, o.orderStatus, " +
                    "c.username as customerName, " +
                    "COALESCE(SUM(oi.subtotal), 0) as total, " +
                    "GROUP_CONCAT(CONCAT(p.productName, ' (', oi.quantity, ')') SEPARATOR ', ') as items " +
                    "FROM orders o " +
                    "JOIN customer c ON o.userID = c.userID " +
                    "LEFT JOIN orderItem oi ON o.orderID = oi.orderID " +
                    "LEFT JOIN product p ON oi.productID = p.productID " +
                    "WHERE o.orderStatus = ? " +
                    "GROUP BY o.orderID " +
                    "ORDER BY o.orderID DESC";
        
        pstmt = conn.prepareStatement(sql);
        pstmt.setString(1, status);
        rs = pstmt.executeQuery();
        
        boolean hasOrders = false;
        while(rs.next()) {
            hasOrders = true;
%>
            <div class="order-item">
                <div class="order-details">
                    <strong>Order #<%= rs.getInt("orderID") %></strong><br>
                    Customer: <%= rs.getString("customerName") %><br>
                    Time: <%= rs.getString("orderDate") %> <%= rs.getString("orderTime") %><br>
                    Total: RM <%= String.format("%.2f", rs.getDouble("total")) %><br>
                    <div class="order-items"><strong>Items:</strong> <%= rs.getString("items") != null ? rs.getString("items") : "-" %></div>
                </div>
                <div class="order-actions">
                    <% if("Pending".equals(status)) { %>
                        <form action="UpdateOrderStatusServlet" method="post" style="display:inline;">
                            <input type="hidden" name="orderID" value="<%= rs.getInt("orderID") %>">
                            <input type="hidden" name="status" value="Processing">
                            <button type="submit" class="accept-btn">Accept Order</button>
                        </form>
                        <form action="UpdateOrderStatusServlet" method="post" style="display:inline;">
                            <input type="hidden" name="orderID" value="<%= rs.getInt("orderID") %>">
                            <input type="hidden" name="status" value="Rejected">
                            <button type="submit" class="reject-btn">Reject Order</button>
                        </form>
                    <% } else if("Processing".equals(status)) { %>
                        <form action="UpdateOrderStatusServlet" method="post" style="display:inline;">
                            <input type="hidden" name="orderID" value="<%= rs.getInt("orderID") %>">
                            <input type="hidden" name="status" value="Completed">
                            <button type="submit" class="complete-btn">Order Ready for Pickup</button>
                        </form>
                    <% } %>
                </div>
            </div>
<%
        }
        if(!hasOrders) {
%>
            <p style="padding:20px; text-align:center;">No <%= status %> orders found.</p>
<%
        }
    } catch(Exception e) {
%>
        <p style="color:red;">Error: <%= e.getMessage() %></p>
<%
    } finally {
        try { if(rs != null) rs.close(); } catch(Exception e) {}
        try { if(pstmt != null) pstmt.close(); } catch(Exception e) {}
        try { if(conn != null) conn.close(); } catch(Exception e) {}
    }
%>