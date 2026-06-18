package controller;

import dao.OrderDAO;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.WebServlet;
import java.io.IOException;
import java.sql.SQLException;
import java.util.*;

@WebServlet("/PlaceOrderServlet")
public class PlaceOrderServlet extends HttpServlet {
    
    private OrderDAO orderDAO = new OrderDAO();
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userID") == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        int userID = (int) session.getAttribute("userID");
        
        try {
            // Get cart from session (THIS IS THE SOURCE OF TRUTH)
            List<Map<String, Object>> cart = (List<Map<String, Object>>) session.getAttribute("cart");
            if (cart == null || cart.isEmpty()) {
                response.sendRedirect("cart.jsp?error=Cart is empty");
                return;
            }
            
            // Create order
            int orderID = orderDAO.createOrderWithStatus(userID, "Pending");
            double grandTotal = 0;
            
            // Directly loop through cart - NO totalItems parameter needed
            for (int i = 0; i < cart.size(); i++) {
                Map<String, Object> item = cart.get(i);
                int productID = (int) item.get("productID");
                int quantity = (int) item.get("quantity");
                double subtotal = (double) item.get("subtotal");
                
                System.out.println("Order #" + orderID + " - Item " + i + 
                                   ": ProductID=" + productID + 
                                   ", Qty=" + quantity + 
                                   ", Subtotal=" + subtotal);
                
                orderDAO.addOrderItem(orderID, productID, quantity, subtotal);
                grandTotal += subtotal;
            }
            
            System.out.println("Order #" + orderID + " - Grand Total: RM " + grandTotal);
            
            // Create payment record (will be updated later when customer selects method)
            orderDAO.createPendingPayment(orderID, userID, grandTotal);
            
            // Clear cart
            session.removeAttribute("cart");
            session.setAttribute("pendingOrderTotal", grandTotal);
            session.setAttribute("pendingOrderID", orderID);
            
            response.sendRedirect("payment.jsp?orderID=" + orderID);
            
        } catch (SQLException e) {
            e.printStackTrace();
            response.sendRedirect("cart.jsp?error=Order failed: " + e.getMessage());
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("cart.jsp?error=Error: " + e.getMessage());
        }
    }
}