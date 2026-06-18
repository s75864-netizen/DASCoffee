package controller;

import dao.PaymentDAO;
import dao.OrderDAO;
import model.Payment;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.WebServlet;
import java.io.IOException;

@WebServlet("/ProcessPaymentServlet")
public class ProcessPaymentServlet extends HttpServlet {
    
    private PaymentDAO paymentDAO = new PaymentDAO();
    private OrderDAO orderDAO = new OrderDAO();
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String orderID = request.getParameter("orderID");
        String totalAmount = request.getParameter("amount");
        String paymentMethod = request.getParameter("paymentMethod");
        
        System.out.println("=== PROCESS PAYMENT ===");
        System.out.println("Order ID: " + orderID);
        System.out.println("Amount: " + totalAmount);
        System.out.println("Payment Method: " + paymentMethod);
        
        HttpSession session = request.getSession(false);
        int userID = 0;
        
        if (session != null && session.getAttribute("userID") != null) {
            userID = (int) session.getAttribute("userID");
        }
        
        try {
            int orderIdInt = Integer.parseInt(orderID);
            double amount = Double.parseDouble(totalAmount);
            
            String finalPaymentMethod = (paymentMethod == null || paymentMethod.isEmpty()) ? "Cash" : paymentMethod;
            
            // CREATE PAYMENT OBJECT
            Payment payment = new Payment();
            payment.setOrderID(orderIdInt);
            payment.setUserID(userID);
            payment.setPaymentAmount(amount);
            
            // ============================================================
            // ONLINE BANKING PAYMENT
            // ============================================================
            if("Online Banking".equals(finalPaymentMethod)) {
                String bank = request.getParameter("bank");
                String bankUsername = request.getParameter("username");
                String bankPassword = request.getParameter("password");
                
                System.out.println("Bank: " + bank);
                System.out.println("Username: " + bankUsername);
                
                payment.setPaymentType("Online Banking (" + bank + ")");
                payment.setPaymentStatus("Completed");
                paymentDAO.createPayment(payment);
                orderDAO.updateOrderStatus(orderIdInt, "Pending");
                session.removeAttribute("cart");
                
                System.out.println("Redirecting to paymentSuccess.jsp for Order #" + orderID);
                response.sendRedirect("paymentSuccess.jsp?orderID=" + orderID + "&auto=1");
                return;
            }
            // ============================================================
            
            // ============================================================
            // CASH PAYMENT
            // ============================================================
            if("Cash".equals(finalPaymentMethod)) {
                payment.setPaymentType("Cash");
                payment.setPaymentStatus("Pending");
                paymentDAO.createPayment(payment);
                orderDAO.updateOrderStatus(orderIdInt, "Pending");
                session.removeAttribute("cart");
                
                System.out.println("Redirecting to paymentSuccess.jsp for Order #" + orderID);
                response.sendRedirect("paymentSuccess.jsp?orderID=" + orderID);
                return;
            }
            // ============================================================
            
        } catch (Exception e) {
            System.out.println("ERROR: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect("payment.jsp?orderID=" + orderID + "&error=" + e.getMessage());
        }
    }
}