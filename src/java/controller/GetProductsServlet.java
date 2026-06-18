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

@WebServlet("/GetProductsServlet")
public class GetProductsServlet extends HttpServlet {
    
    private ProductDAO productDAO = new ProductDAO();
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        PrintWriter out = response.getWriter();
        
        try {
            List<Product> products = productDAO.getAvailableProducts();
            
            StringBuilder json = new StringBuilder();
            json.append("[");
            
            for (int i = 0; i < products.size(); i++) {
                Product p = products.get(i);
                if (i > 0) json.append(",");
                
                json.append("{");
                json.append("\"productID\":").append(p.getProductID()).append(",");
                json.append("\"productName\":\"").append(escapeJson(p.getProductName())).append("\",");
                json.append("\"price\":").append(p.getPrice()).append(",");
                json.append("\"size\":\"").append(escapeJson(p.getSize())).append("\",");
                json.append("\"status\":\"").append(escapeJson(p.getAvailabilityStatus())).append("\"");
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