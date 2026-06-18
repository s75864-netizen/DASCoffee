package controller;

import dao.PaymentDAO;
import dao.OrderDAO;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.WebServlet;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.SQLException;

@WebServlet("/ConfirmPaymentServlet")
public class ConfirmPaymentServlet extends HttpServlet {
    
    private PaymentDAO paymentDAO = new PaymentDAO();
    private OrderDAO orderDAO = new OrderDAO();
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        PrintWriter out = response.getWriter();
        
        String orderID = request.getParameter("orderID");
        
        try {
            int orderIdInt = Integer.parseInt(orderID);
            
            orderDAO.updateOrderStatus(orderIdInt, "Completed");
            paymentDAO.updatePaymentStatus(orderIdInt, "Completed");
            
            out.print("{\"success\":true}");
            
        } catch (SQLException e) {
            out.print("{\"success\":false,\"message\":\"" + e.getMessage() + "\"}");
            e.printStackTrace();
        } catch (NumberFormatException e) {
            out.print("{\"success\":false,\"message\":\"Invalid order ID\"}");
        }
        
        out.flush();
    }
}