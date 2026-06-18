package controller;

import dao.PaymentDAO;
import dao.OrderDAO;
import model.Order;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.WebServlet;
import java.io.IOException;
import java.sql.*;

@WebServlet("/ConfirmCashierPaymentServlet")
public class ConfirmCashierPaymentServlet extends HttpServlet {
    
    private PaymentDAO paymentDAO = new PaymentDAO();
    private OrderDAO orderDAO = new OrderDAO();
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String orderID = request.getParameter("orderID");
        String paymentMethod = request.getParameter("paymentMethod");
        
        if (orderID == null) {
            response.sendRedirect("cashierDashboard.jsp?error=Invalid order ID");
            return;
        }
        
        Connection conn = null;
        PreparedStatement pstmt = null;
        
        try {
            int orderIdInt = Integer.parseInt(orderID);
            
            // Check order status first - MUST be "Completed" (barista dah readykan)
            Order order = orderDAO.getOrderById(orderIdInt);
            
            if(order == null) {
                response.sendRedirect("cashierDashboard.jsp?error=Order #" + orderID + " not found");
                return;
            }
            
            if(!"Completed".equals(order.getOrderStatus())) {
                String errorMsg = "Order #" + orderID + " is not ready yet! Please wait for barista to complete the order before processing payment.";
                response.sendRedirect("cashierDashboard.jsp?error=" + java.net.URLEncoder.encode(errorMsg, "UTF-8"));
                return;
            }
            
            // ============================================================
            // UPDATE PAYMENT - ONLY update payment, NOT order status
            // Order status should remain "Completed"
            // ============================================================
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/dassystem", "root", "admin");
            
            // Update payment type (Cash/Card)
            if(paymentMethod != null && !paymentMethod.isEmpty()) {
                String sql1 = "UPDATE payment SET paymentType = ? WHERE orderID = ?";
                pstmt = conn.prepareStatement(sql1);
                pstmt.setString(1, paymentMethod);
                pstmt.setInt(2, orderIdInt);
                pstmt.executeUpdate();
                pstmt.close();
            }
            
            // Update payment status to "Completed"
            String sql2 = "UPDATE payment SET paymentStatus = 'Completed' WHERE orderID = ?";
            pstmt = conn.prepareStatement(sql2);
            pstmt.setInt(1, orderIdInt);
            int updated = pstmt.executeUpdate();
            
            if(updated > 0) {
                response.sendRedirect("cashierDashboard.jsp?message=Payment confirmed for Order #" + orderID);
            } else {
                response.sendRedirect("cashierDashboard.jsp?error=Failed to update payment for Order #" + orderID);
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("cashierDashboard.jsp?error=" + e.getMessage());
        } finally {
            try { if(pstmt != null) pstmt.close(); } catch(Exception e) {}
            try { if(conn != null) conn.close(); } catch(Exception e) {}
        }
    }
}