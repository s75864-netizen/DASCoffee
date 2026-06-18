package controller;

import dao.OrderDAO;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.WebServlet;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.SQLException;

@WebServlet("/GetOrderStatsServlet")
public class GetOrderStatsServlet extends HttpServlet {
    
    private OrderDAO orderDAO = new OrderDAO();
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        PrintWriter out = response.getWriter();
        
        String userIDParam = request.getParameter("userID");
        
        try {
            int userID = Integer.parseInt(userIDParam);
            
            int totalOrders = orderDAO.getTotalOrderCountByUser(userID);
            int pendingOrders = orderDAO.getOrderCountByUserAndStatus(userID, "Pending") + 
                               orderDAO.getOrderCountByUserAndStatus(userID, "Processing");
            int completedOrders = orderDAO.getOrderCountByUserAndStatus(userID, "Completed");
            
            out.print("{");
            out.print("\"totalOrders\":" + totalOrders + ",");
            out.print("\"pendingOrders\":" + pendingOrders + ",");
            out.print("\"completedOrders\":" + completedOrders);
            out.print("}");
            
        } catch (Exception e) {
            out.print("{\"totalOrders\":0,\"pendingOrders\":0,\"completedOrders\":0}");
            e.printStackTrace();
        }
        
        out.flush();
    }
}