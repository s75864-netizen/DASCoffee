package controller;

import dao.CustomerDAO;
import utils.ValidationUtil;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.WebServlet;
import java.io.IOException;
import java.sql.*;

@WebServlet("/UpdatePasswordServlet")
public class UpdatePasswordServlet extends HttpServlet {
    
    private CustomerDAO customerDAO = new CustomerDAO();

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String userIDParam = request.getParameter("userID");
        String token = request.getParameter("token");
        String newPassword = request.getParameter("newPassword");
        String confirmPassword = request.getParameter("confirmPassword");
        
        if (!newPassword.equals(confirmPassword)) {
            response.sendRedirect("resetPassword.jsp?token=" + token + "&userID=" + userIDParam + "&error=Passwords do not match");
            return;
        }
        
        if (!ValidationUtil.isValidPassword(newPassword)) {
            response.sendRedirect("resetPassword.jsp?token=" + token + "&userID=" + userIDParam + "&error=Password must be 6-8 characters");
            return;
        }
        
        int userID = Integer.parseInt(userIDParam);
        
        if (validateToken(userID, token)) {
            try {
                customerDAO.updatePassword(userID, newPassword);
                deleteToken(userID);
                response.sendRedirect("login.jsp?success=Password reset successful! Please login.");
            } catch (SQLException e) {
                response.sendRedirect("resetPassword.jsp?token=" + token + "&userID=" + userIDParam + "&error=Database error");
            }
        } else {
            response.sendRedirect("resetPassword.jsp?token=" + token + "&userID=" + userIDParam + "&error=Invalid or expired token");
        }
    }
    
    private boolean validateToken(int userID, String token) {
        String sql = "SELECT * FROM password_resets WHERE userID = ? AND token = ? AND expiry_time > NOW()";
        try (Connection conn = dao.DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, userID);
            pstmt.setString(2, token);
            ResultSet rs = pstmt.executeQuery();
            return rs.next();
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    private void deleteToken(int userID) {
        String sql = "DELETE FROM password_resets WHERE userID = ?";
        try (Connection conn = dao.DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, userID);
            pstmt.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
}