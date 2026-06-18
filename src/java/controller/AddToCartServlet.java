package controller;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.WebServlet;
import java.io.IOException;
import java.util.*;

@WebServlet("/AddToCartServlet")
public class AddToCartServlet extends HttpServlet {
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        System.out.println("=== ADD TO CART SERVLET STARTED ===");
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("username") == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        try {
            int productID = Integer.parseInt(request.getParameter("productID"));
            String productName = request.getParameter("productName");
            double basePrice = Double.parseDouble(request.getParameter("basePrice"));
            String size = request.getParameter("size");
            String temperature = request.getParameter("temperature");
            int quantity = Integer.parseInt(request.getParameter("quantity"));
            String instructions = request.getParameter("instructions");
            
            System.out.println("Product: " + productName + ", Temp: " + temperature + ", Qty: " + quantity);
            
            double price = basePrice;
            
            if ("Large".equals(size)) price += 2.00;
            if ("Cold".equals(temperature)) price += 1.00;
            
            String[] addons = request.getParameterValues("addons");
            StringBuilder addonsText = new StringBuilder();
            if (addons != null) {
                for (String addon : addons) {
                    if (addonsText.length() > 0) addonsText.append(", ");
                    addonsText.append(addon);
                    switch(addon) {
                        case "Whipped Cream": price += 1.50; break;
                        case "Extra Shot": price += 2.00; break;
                        case "Caramel Syrup": price += 1.50; break;
                        case "Vanilla Syrup": price += 1.50; break;
                        case "Almond Milk": price += 2.00; break;
                    }
                }
            }
            
            double subtotal = price * quantity;
            
            Map<String, Object> cartItem = new HashMap<>();
            cartItem.put("productID", productID);
            cartItem.put("name", productName);
            cartItem.put("price", price);
            cartItem.put("quantity", quantity);
            cartItem.put("subtotal", subtotal);
            cartItem.put("size", size);
            cartItem.put("temperature", temperature);
            cartItem.put("instructions", instructions != null ? instructions : "");
            cartItem.put("addons", addonsText.toString());
            
            List<Map<String, Object>> cart = (List<Map<String, Object>>) session.getAttribute("cart");
            if (cart == null) {
                cart = new ArrayList<>();
                session.setAttribute("cart", cart);
            }
            
            cart.add(cartItem);
            System.out.println("Added to cart. Cart size: " + cart.size());
            
            response.sendRedirect("cart.jsp");
            
        } catch (Exception e) {
            System.out.println("ERROR: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect("product.jsp?error=" + e.getMessage());
        }
    }
}