package controller;

import dao.OrderDAO;
import model.Order;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.WebServlet;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.SQLException;
import java.util.List;

@WebServlet("/GetBaristaOrdersServlet")
public class GetBaristaOrdersServlet extends HttpServlet {
    
    private OrderDAO orderDAO = new OrderDAO();
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        PrintWriter out = response.getWriter();
        
        String status = request.getParameter("status");
        
        try {
            List<Order> orders = orderDAO.getOrdersByStatus(status);
            
            StringBuilder json = new StringBuilder();
            json.append("[");
            
            for (int i = 0; i < orders.size(); i++) {
                Order order = orders.get(i);
                if (i > 0) json.append(",");
                
                json.append("{");
                json.append("\"orderID\":").append(order.getOrderID()).append(",");
                json.append("\"orderDate\":\"").append(escapeJson(order.getOrderDate())).append("\",");
                json.append("\"orderTime\":\"").append(escapeJson(order.getOrderTime())).append("\",");
                json.append("\"orderStatus\":\"").append(escapeJson(order.getOrderStatus())).append("\",");
                json.append("\"customerName\":\"").append(escapeJson(order.getCustomerName())).append("\",");
                json.append("\"total\":").append(order.getTotal());
                json.append("}");
            }
            
            json.append("]");
            out.print(json.toString());
            
        } catch (SQLException e) {
            out.print("[]");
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