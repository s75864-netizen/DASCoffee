package controller;

import dao.CustomerDAO;
import model.Customer;
import utils.ValidationUtil;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.WebServlet;
import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/RegisterServlet")
public class RegisterServlet extends HttpServlet {
    
    private CustomerDAO customerDAO = new CustomerDAO();

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String email = request.getParameter("email");
        String phoneNumber = request.getParameter("phoneNumber");
        
        // Validation
        if (!ValidationUtil.isValidUsername(username)) {
            response.sendRedirect("register.jsp?error=Username must be 3-15 characters");
            return;
        }
        
        if (!ValidationUtil.isValidPassword(password)) {
            response.sendRedirect("register.jsp?error=Password must be 6-8 characters");
            return;
        }
        
        if (!ValidationUtil.isValidEmail(email)) {
            response.sendRedirect("register.jsp?error=Invalid email format");
            return;
        }
        
        if (!ValidationUtil.isValidPhoneNumber(phoneNumber)) {
            response.sendRedirect("register.jsp?error=Phone number must be 10-12 digits");
            return;
        }
        
        Customer customer = new Customer();
        customer.setUsername(username);
        customer.setPassword(password);
        customer.setEmail(email);
        customer.setPhoneNumber(phoneNumber);
        
        try {
            if (customerDAO.registerCustomer(customer)) {
                response.sendRedirect("login.jsp?success=Registration successful! Please login.");
            } else {
                response.sendRedirect("register.jsp?error=Registration failed. Please try again.");
            }
        } catch (SQLException e) {
            if (e.getMessage().contains("Duplicate entry")) {
                response.sendRedirect("register.jsp?error=Username already exists!");
            } else {
                response.sendRedirect("register.jsp?error=Database error: " + e.getMessage());
            }
        }
    }
}