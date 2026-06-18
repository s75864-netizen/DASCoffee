<%@ page import="java.sql.*" %>
<%
    String orderID = request.getParameter("orderID");
    if(orderID != null && !orderID.trim().isEmpty()) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/dassystem", "root", "admin");
            String sql = "UPDATE orders SET orderStatus='Completed' WHERE orderID=? AND orderStatus='Pending'";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, orderID);
            int updated = pstmt.executeUpdate();
            if(updated > 0) response.sendRedirect("viewPendingOrders.jsp?success=Order #" + orderID + " has been completed!");
            else response.sendRedirect("viewPendingOrders.jsp?error=Order #" + orderID + " not found or already completed");
        } catch(Exception e) { response.sendRedirect("viewPendingOrders.jsp?error=" + e.getMessage().replace(" ", "+"));
        } finally { try { if(pstmt != null) pstmt.close(); if(conn != null) conn.close(); } catch(Exception e) {} }
    } else { response.sendRedirect("viewPendingOrders.jsp?error=Invalid order ID"); }
%>