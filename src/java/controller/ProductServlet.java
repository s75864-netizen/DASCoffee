package controller;

import dao.ProductDAO;
import model.Product;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.WebServlet;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.SQLException;
import java.util.List;

@WebServlet("/ProductServlet")
public class ProductServlet extends HttpServlet {
    
    private ProductDAO productDAO = new ProductDAO();
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("text/html");
        PrintWriter out = response.getWriter();
        
        try {
            List<Product> products = productDAO.getAvailableProducts();
            
            for (Product product : products) {
                String name = product.getProductName();
                double price = product.getPrice();
                String size = product.getSize();
                
                // Determine icon
                String icon = "☕";
                if (name.toLowerCase().contains("tea")) icon = "🍵";
                if (name.toLowerCase().contains("chocolate")) icon = "🍫";
                if (name.toLowerCase().contains("matcha")) icon = "🍵";
                
                out.println("<div class='card' onclick=\"openCustomizeModal(" + product.getProductID() + ", '" + name + "', " + price + ", '" + size + "')\">");
                out.println("<div class='card-icon'>" + icon + "</div>");
                out.println("<div class='card-info'>");
                out.println("<div class='card-name'>" + name + "</div>");
                out.println("<div class='card-price'>RM " + String.format("%.2f", price) + "</div>");
                out.println("<div class='card-size'>" + size + "</div>");
                out.println("</div></div>");
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
            out.println("<p>Error loading products: " + e.getMessage() + "</p>");
        }
        
        out.flush();
    }
}