package controller;

import dao.OrderDAO;
import dao.PaymentDAO;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.WebServlet;
import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/UpdateOrderStatusServlet")
public class UpdateOrderStatusServlet extends HttpServlet {
    
    private OrderDAO orderDAO = new OrderDAO();
    private PaymentDAO paymentDAO = new PaymentDAO();
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String orderID = request.getParameter("orderID");
        String status = request.getParameter("status");
        
        try {
            int orderIdInt = Integer.parseInt(orderID);
            orderDAO.updateOrderStatus(orderIdInt, status);
            
            // If barista REJECTED, update payment status to FAILED
            if("Rejected".equals(status)) {
                paymentDAO.updatePaymentStatus(orderIdInt, "Failed");
                response.sendRedirect("baristaDashboard.jsp?message=Order #" + orderID + " has been rejected.");
            } 
            else if("Processing".equals(status)) {
                response.sendRedirect("baristaDashboard.jsp?message=Order #" + orderID + " has been accepted. Start preparing!");
            } 
            else if("Completed".equals(status)) {
                response.sendRedirect("baristaDashboard.jsp?message=Order #" + orderID + " is ready for pickup and payment!");
            }
            else {
                response.sendRedirect("baristaDashboard.jsp?message=Order #" + orderID + " updated to " + status);
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
            response.sendRedirect("baristaDashboard.jsp?error=" + e.getMessage());
        }
    }
}