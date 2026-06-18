package controller;

import dao.OrderDAO;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.WebServlet;
import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/DirectOrderServlet")
public class DirectOrderServlet extends HttpServlet {
    
    private OrderDAO orderDAO = new OrderDAO();
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userID") == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        int userID = (int) session.getAttribute("userID");
        
        int productID = Integer.parseInt(request.getParameter("productID"));
        int quantity = Integer.parseInt(request.getParameter("quantity"));
        double totalPrice = Double.parseDouble(request.getParameter("totalPrice"));
        
        try {
            int orderID = orderDAO.createOrder(userID);
            orderDAO.addOrderItem(orderID, productID, quantity, totalPrice);
            
            session.setAttribute("pendingOrderID", orderID);
            response.sendRedirect("payment.jsp?orderID=" + orderID);
            
        } catch (SQLException e) {
            e.printStackTrace();
            response.sendRedirect("product.jsp?error=Order failed: " + e.getMessage());
        }
    }
}