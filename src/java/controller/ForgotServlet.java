package controller;

import dao.CustomerDAO;
import model.Customer;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.WebServlet;
import java.io.IOException;
import java.sql.*;
import java.util.UUID;

@WebServlet("/ForgotServlet")
public class ForgotServlet extends HttpServlet {
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String username = request.getParameter("username");
        String message = "";
        String messageType = "error";
        
        if (username == null || username.trim().isEmpty()) {
            message = "Please enter your username!";
            request.setAttribute("message", message);
            request.setAttribute("messageType", messageType);
            RequestDispatcher rd = request.getRequestDispatcher("forgot.jsp");
            rd.forward(request, response);
            return;
        }
        
        CustomerDAO customerDAO = new CustomerDAO();
        
        try {
            Customer customer = customerDAO.getCustomerByUsername(username);
            
            if (customer != null) {
                String resetToken = UUID.randomUUID().toString();
                saveResetToken(customer.getId(), resetToken);
                
                String resetLink = "resetPassword.jsp?token=" + resetToken + "&userID=" + customer.getId();
                message = "Password reset link: <a href='" + resetLink + "'>Click here to reset password</a>";
                messageType = "success";
            } else {
                message = "Username not found!";
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
            message = "Database error: " + e.getMessage();
        }
        
        request.setAttribute("message", message);
        request.setAttribute("messageType", messageType);
        RequestDispatcher rd = request.getRequestDispatcher("forgot.jsp");
        rd.forward(request, response);
    }
    
    private void saveResetToken(int userID, String token) throws SQLException {
        String deleteSql = "DELETE FROM password_resets WHERE userID = ?";
        String insertSql = "INSERT INTO password_resets (userID, token, expiry_time) VALUES (?, ?, DATE_ADD(NOW(), INTERVAL 1 HOUR))";
        
        try (Connection conn = dao.DBConnection.getConnection();
             PreparedStatement deleteStmt = conn.prepareStatement(deleteSql);
             PreparedStatement insertStmt = conn.prepareStatement(insertSql)) {
            
            deleteStmt.setInt(1, userID);
            deleteStmt.executeUpdate();
            
            insertStmt.setInt(1, userID);
            insertStmt.setString(2, token);
            insertStmt.executeUpdate();
        }
    }
}