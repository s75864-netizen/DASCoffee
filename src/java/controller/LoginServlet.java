package controller;

import dao.CustomerDAO;
import dao.StaffDAO;
import model.Customer;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.WebServlet;
import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {
    
    private CustomerDAO customerDAO = new CustomerDAO();
    private StaffDAO staffDAO = new StaffDAO();

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String username = request.getParameter("username");
        String password = request.getParameter("password");

        String errorMessage = "Invalid username or password!";
        
        HttpSession session = request.getSession();
        
        try {
            // Check Store Manager first
            if (staffDAO.validateStoreManager(username, password)) {
                session.setAttribute("username", username);
                session.setAttribute("role", "manager");
                response.sendRedirect("managerDashboard.jsp");
                return;
            }
            
            // Check Cashier
            else if (staffDAO.validateCashier(username, password)) {
                session.setAttribute("username", username);
                session.setAttribute("role", "cashier");
                response.sendRedirect("cashierDashboard.jsp");
                return;
            }
            
            // Check Barista
            else if (staffDAO.validateBarista(username, password)) {
                session.setAttribute("username", username);
                session.setAttribute("role", "barista");
                response.sendRedirect("baristaDashboard.jsp");
                return;
            }
            
            // Check Customer
            else if (customerDAO.validateCustomer(username, password)) {
                Customer customer = customerDAO.getCustomerByUsername(username);
                session.setAttribute("username", username);
                session.setAttribute("role", "customer");
                session.setAttribute("userID", customer.getId());
                response.sendRedirect("product.jsp");
                return;
            }
            
            else {
                errorMessage = "Invalid username or password!";
                request.setAttribute("error", errorMessage);
                RequestDispatcher rd = request.getRequestDispatcher("login.jsp");
                rd.forward(request, response);
                return;
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
            errorMessage = "Database error: " + e.getMessage();
            request.setAttribute("error", errorMessage);
            RequestDispatcher rd = request.getRequestDispatcher("login.jsp");
            rd.forward(request, response);
        }
    }
}