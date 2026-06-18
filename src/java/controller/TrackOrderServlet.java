package controller;

import dao.OrderDAO;
import model.Order;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.WebServlet;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.SQLException;

@WebServlet("/TrackOrderServlet")
public class TrackOrderServlet extends HttpServlet {
    
    private OrderDAO orderDAO = new OrderDAO();
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        PrintWriter out = response.getWriter();
        
        String orderIDParam = request.getParameter("orderID");
        String userIDParam = request.getParameter("userID");
        
        try {
            int orderID = Integer.parseInt(orderIDParam);
            int userID = Integer.parseInt(userIDParam);
            
            Order order = orderDAO.getOrderById(orderID);
            
            if (order != null && order.getUserID() == userID) {
                // Get total from order items
                double total = orderDAO.getOrderTotal(orderID);
                
                out.print("{");
                out.print("\"found\":true,");
                out.print("\"orderID\":" + order.getOrderID() + ",");
                out.print("\"orderDate\":\"" + escapeJson(order.getOrderDate()) + "\",");
                out.print("\"orderStatus\":\"" + escapeJson(order.getOrderStatus()) + "\",");
                out.print("\"orderTime\":\"" + escapeJson(order.getOrderTime()) + "\",");
                out.print("\"total\":" + total);
                out.print("}");
            } else {
                out.print("{\"found\":false}");
            }
            
        } catch (Exception e) {
            out.print("{\"found\":false,\"error\":\"" + e.getMessage() + "\"}");
            e.printStackTrace();
        }
        
        out.flush();
    }
    
    private String escapeJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", "\\n")
                .replace("\r", "\\r");
    }
}