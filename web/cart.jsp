<%@ page import="java.util.*" %>
<%
    if(session.getAttribute("username") == null || !"customer".equals(session.getAttribute("role"))) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    String removeIndex = request.getParameter("remove");
    if(removeIndex != null) {
        List<Map<String, Object>> cart = (List<Map<String, Object>>) session.getAttribute("cart");
        if(cart != null) {
            try {
                int index = Integer.parseInt(removeIndex);
                if(index >= 0 && index < cart.size()) {
                    cart.remove(index);
                    session.setAttribute("cart", cart);
                }
            } catch(NumberFormatException e) {}
        }
        response.sendRedirect("cart.jsp");
        return;
    }
    
    String updateIndex = request.getParameter("update");
    if(updateIndex != null) {
        List<Map<String, Object>> cart = (List<Map<String, Object>>) session.getAttribute("cart");
        if(cart != null) {
            try {
                int index = Integer.parseInt(updateIndex);
                if(index >= 0 && index < cart.size()) {
                    Map<String, Object> item = cart.get(index);
                    
                    int newQuantity = Integer.parseInt(request.getParameter("edit_quantity"));
                    String newSize = request.getParameter("edit_size");
                    String newTemperature = request.getParameter("edit_temperature");
                    String[] newAddons = request.getParameterValues("edit_addons");
                    
                    double currentPrice = (double) item.get("price");
                    double basePrice = currentPrice;
                    
                    if("Large".equals(item.get("size"))) basePrice -= 2.00;
                    if("Cold".equals(item.get("temperature"))) basePrice -= 1.00;
                    
                    double newPrice = basePrice;
                    if ("Large".equals(newSize)) newPrice += 2.00;
                    if ("Cold".equals(newTemperature)) newPrice += 1.00;
                    
                    StringBuilder addonsText = new StringBuilder();
                    if (newAddons != null) {
                        for (String addon : newAddons) {
                            if (addonsText.length() > 0) addonsText.append(", ");
                            addonsText.append(addon);
                            switch(addon) {
                                case "Whipped Cream": newPrice += 1.50; break;
                                case "Extra Shot": newPrice += 2.00; break;
                                case "Caramel Syrup": newPrice += 1.50; break;
                                case "Vanilla Syrup": newPrice += 1.50; break;
                                case "Almond Milk": newPrice += 2.00; break;
                            }
                        }
                    }
                    
                    double newSubtotal = newPrice * newQuantity;
                    
                    item.put("size", newSize);
                    item.put("temperature", newTemperature);
                    item.put("quantity", newQuantity);
                    item.put("price", newPrice);
                    item.put("subtotal", newSubtotal);
                    item.put("addons", addonsText.toString());
                    
                    session.setAttribute("cart", cart);
                }
            } catch(Exception e) {
                e.printStackTrace();
            }
        }
        response.sendRedirect("cart.jsp");
        return;
    }
    
    List<Map<String, Object>> cart = (List<Map<String, Object>>) session.getAttribute("cart");
    if(cart == null) cart = new ArrayList<>();
    
    double grandTotal = 0;
    for(Map<String, Object> item : cart) {
        grandTotal += (double) item.get("subtotal");
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>My Cart - Coffee Shop</title>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="stylesheet" href="css/style.css">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; background: #3e2723; min-height: 100vh; }
        .header { background: #4e342e; color: white; padding: 25px 20px; text-align: center; }
        .header h1 { font-size: 28px; }
        .header p { font-size: 14px; opacity: 0.85; margin-top: 8px; }
        .header-actions { margin-top: 15px; display: flex; justify-content: center; gap: 15px; flex-wrap: wrap; }
        .back-btn, .cart-btn { background: #8d6e63; color: white; padding: 8px 20px; text-decoration: none; border-radius: 30px; display: inline-block; transition: 0.3s; }
        .back-btn:hover, .cart-btn:hover { background: #6d4c41; }
        .container { max-width: 1400px; margin: 30px auto; padding: 0 25px; }
        .cart-container { background: #efebe9; border-radius: 24px; padding: 25px; overflow-x: auto; box-shadow: 0 4px 15px rgba(0,0,0,0.1); }
        .cart-table { width: 100%; border-collapse: collapse; background: white; border-radius: 16px; overflow: hidden; margin-bottom: 25px; }
        .cart-table th { background: #d7ccc8; color: #4e342e; padding: 15px 12px; text-align: left; font-weight: 700; font-size: 14px; }
        .cart-table td { padding: 15px 12px; border-bottom: 1px solid #f0e0d0; vertical-align: middle; color: #4e342e; font-size: 14px; }
        .cart-table tr:last-child td { border-bottom: none; }
        .cart-table tr:hover { background: #fef7e8; }
        .grand-total { text-align: right; font-size: 18px; font-weight: bold; padding: 15px 20px; background: #d7ccc8; border-radius: 12px; margin: 20px 0; }
        .grand-total span { color: #6d4c41; font-size: 20px; }
        .cart-actions { display: flex; justify-content: center; gap: 20px; margin-top: 25px; flex-wrap: wrap; }
        .btn-add-more { background: #8d6e63; color: white; padding: 12px 28px; border-radius: 40px; text-decoration: none; font-weight: 600; transition: 0.3s; display: inline-block; }
        .btn-add-more:hover { background: #6d4c41; transform: scale(1.02); }
        .btn-checkout { background: #4caf50; color: white; padding: 12px 28px; border-radius: 40px; border: none; cursor: pointer; font-weight: 600; transition: 0.3s; }
        .btn-checkout:hover { background: #45a049; transform: scale(1.02); }
        
        /* Button sama saiz */
        .btn-edit, .btn-remove {
            padding: 8px 20px;
            border-radius: 25px;
            border: none;
            cursor: pointer;
            font-size: 12px;
            font-weight: 600;
            transition: 0.3s;
            text-decoration: none;
            display: inline-block;
            text-align: center;
            min-width: 80px;
        }
        .btn-edit {
            background: #ff9800;
            color: white;
        }
        .btn-edit:hover {
            background: #f57c00;
        }
        .btn-remove {
            background: #f44336;
            color: white;
            margin-left: 8px;
        }
        .btn-remove:hover {
            background: #d32f2f;
        }
        
        .empty-cart { text-align: center; padding: 60px 20px; background: #efebe9; border-radius: 20px; }
        .empty-cart h3 { color: #4e342e; margin-bottom: 15px; }
        .addons-text { font-size: 12px; color: #8d6e63; max-width: 180px; line-height: 1.4; }
        .footer { background: #4e342e; color: #d7ccc8; text-align: center; padding: 25px; margin-top: 50px; }
        
        /* Modal Styles */
        .modal { display: none; position: fixed; z-index: 1000; left: 0; top: 0; width: 100%; height: 100%; background-color: rgba(0,0,0,0.6); }
        .modal-content { background-color: #efebe9; margin: 8% auto; padding: 30px; border-radius: 24px; width: 90%; max-width: 500px; max-height: 85%; overflow-y: auto; }
        .modal-header { display: flex; justify-content: space-between; align-items: center; border-bottom: 2px solid #d7ccc8; padding-bottom: 12px; margin-bottom: 20px; }
        .modal-header h3 { color: #4e342e; font-size: 22px; }
        .close { font-size: 32px; cursor: pointer; color: #6d4c41; }
        .close:hover { color: #3e2723; }
        .form-group { margin-bottom: 18px; }
        .form-group label { display: block; margin-bottom: 8px; font-weight: 700; color: #4e342e; font-size: 14px; }
        .form-group select, .form-group input { width: 100%; padding: 12px; border: 1px solid #d7ccc8; border-radius: 12px; background: white; font-size: 14px; }
        .checkbox-group { background: white; padding: 12px; border-radius: 12px; border: 1px solid #d7ccc8; display: flex; flex-wrap: wrap; gap: 12px; }
        .checkbox-group label { display: inline-flex; align-items: center; gap: 5px; font-weight: normal; font-size: 12px; margin: 0; }
        .checkbox-group input { width: 16px; height: 16px; margin: 0; }
        .btn-save { background: #4caf50; color: white; border: none; padding: 14px; border-radius: 40px; cursor: pointer; width: 100%; font-weight: bold; font-size: 16px; margin-top: 10px; transition: 0.3s; }
        .btn-save:hover { background: #45a049; }
        
        @media (max-width: 768px) {
            .container { padding: 0 15px; }
            .cart-table th, .cart-table td { padding: 10px 8px; font-size: 12px; }
            .btn-edit, .btn-remove { padding: 6px 12px; min-width: 65px; font-size: 11px; }
            .addons-text { max-width: 120px; font-size: 10px; }
        }
        @media (max-width: 480px) {
            .cart-table th, .cart-table td { padding: 8px 5px; font-size: 10px; }
            .btn-edit, .btn-remove { padding: 5px 8px; min-width: 55px; font-size: 10px; }
            .grand-total { font-size: 14px; }
        }
        /* Button action bawah - sama saiz */
.btn-add-more, .btn-checkout {
    background: #8d6e63;
    color: white;
    padding: 12px 28px;
    border-radius: 40px;
    text-decoration: none;
    font-weight: 600;
    transition: 0.3s;
    display: inline-block;
    text-align: center;
    border: none;
    cursor: pointer;
    font-size: 14px;
    min-width: 180px;
}

.btn-add-more:hover, .btn-checkout:hover {
    transform: scale(1.02);
}

.btn-add-more {
    background: #8d6e63;
}

.btn-add-more:hover {
    background: #6d4c41;
}

.btn-checkout {
    background: #4caf50;
}

.btn-checkout:hover {
    background: #45a049;
}
    </style>
</head>
<body>

<div class="header">
    <h1>My Cart</h1>
    <p>Review your order before checkout</p>
    <div class="header-actions">
        <a href="product.jsp" class="back-btn"> Continue Shopping</a>
        <a href="customerDashboard.jsp" class="cart-btn"> Dashboard</a>
    </div>
</div>

<div class="container">
    <% if(cart.isEmpty()) { %>
        <div class="empty-cart">
            <div style="font-size: 64px;"></div>
            <h3>Your cart is empty</h3>
            <p>Go add some delicious coffee!</p>
            <a href="product.jsp" class="btn-add-more">Browse Menu</a>
        </div>
    <% } else { %>
        <div class="cart-container">
            <table class="cart-table">
                <thead>
                    <tr>
                        <th>Product</th>
                        <th>Size</th>
                        <th>Temp</th>
                        <th>Add-ons</th>
                        <th>Price (RM)</th>
                        <th>Qty</th>
                        <th>Subtotal (RM)</th>
                        <th>Action</th>
                    </tr>
                </thead>
                <tbody>
                    <% for(int i = 0; i < cart.size(); i++) { 
                        Map<String, Object> item = cart.get(i);
                        double subtotal = (double) item.get("subtotal");
                        double price = (double) item.get("price");
                        int quantity = (int) item.get("quantity");
                        String addons = item.get("addons") != null ? item.get("addons").toString() : "-";
                        if(addons == null || addons.isEmpty()) addons = "-";
                        String temperature = item.get("temperature") != null ? item.get("temperature").toString() : "Hot";
                        String size = item.get("size") != null ? item.get("size").toString() : "Regular";
                        String productName = (String) item.get("name");
                    %>
                        <tr>
                            <td style="font-weight: 600;"><%= productName %></td>
                            <td><%= size %></td>
                            <td><%= temperature %> <!-- Temperature biasa, tanpa badge --></td>
                            <td class="addons-text"><%= addons %></td>
                            <td>RM <%= String.format("%.2f", price) %></td>
                            <td><%= quantity %></td>
                            <td>RM <%= String.format("%.2f", subtotal) %></td>
                            <td>
                                <button class="btn-edit" onclick="openEditModal(<%= i %>, '<%= productName %>', '<%= size %>', '<%= temperature %>', <%= quantity %>, '<%= addons %>')">Edit</button>
                                <a href="cart.jsp?remove=<%= i %>" class="btn-remove" onclick="return confirm('Remove this item from cart?')">Remove</a>
                            </td>
                        </tr>
                    <% } %>
                </tbody>
            </table>
            
            <div class="grand-total">
                Grand Total: <span>RM <%= String.format("%.2f", grandTotal) %></span>
            </div>
            
            <div class="cart-actions">
                <a href="product.jsp" class="btn-add-more"> Add More Items</a>
                <form action="PlaceOrderServlet" method="post" style="display:inline;">
                    <% for(int i = 0; i < cart.size(); i++) { 
                        Map<String, Object> item = cart.get(i);
                    %>
                        <input type="hidden" name="productID_<%= i %>" value="<%= item.get("productID") %>">
                        <input type="hidden" name="quantity_<%= i %>" value="<%= item.get("quantity") %>">
                        <input type="hidden" name="subtotal_<%= i %>" value="<%= item.get("subtotal") %>">
                    <% } %>
                    <input type="hidden" name="totalItems" value="<%= cart.size() %>">
                    <button type="submit" class="btn-checkout"> Proceed to Checkout</button>
                </form>
            </div>
        </div>
    <% } %>
</div>

<!-- Modal for Edit -->
<div id="editModal" class="modal">
    <div class="modal-content">
        <div class="modal-header">
            <h3> Edit Item</h3>
            <span class="close" onclick="closeModal()">&times;</span>
        </div>
        <form method="post" action="cart.jsp">
            <input type="hidden" name="update" id="editIndex">
            
            <div class="form-group">
                <label>Product Name</label>
                <input type="text" id="editProductName" readonly style="background:#e0d6ce; font-weight:600;">
            </div>
            
            <div class="form-group">
                <label>Size:</label>
                <select id="editSize" name="edit_size">
                    <option value="Regular">Regular</option>
                    <option value="Large">Large (+RM2.00)</option>
                </select>
            </div>
            
            <div class="form-group">
                <label>Temperature:</label>
                <select id="editTemperature" name="edit_temperature">
                    <option value="Hot">Hot </option>
                    <option value="Cold">Cold  (+RM1.00)</option>
                </select>
            </div>
            
            <div class="form-group">
                <label>Quantity:</label>
                <input type="number" id="editQuantity" name="edit_quantity" min="1" max="10">
            </div>
            
            <div class="form-group">
                <label>Add-ons (extra charge):</label>
                <div class="checkbox-group" id="editAddons">
                    <label><input type="checkbox" name="edit_addons" value="Whipped Cream">  Whipped Cream (+RM1.50)</label>
                    <label><input type="checkbox" name="edit_addons" value="Extra Shot">  Extra Shot (+RM2.00)</label>
                    <label><input type="checkbox" name="edit_addons" value="Caramel Syrup">  Caramel Syrup (+RM1.50)</label>
                    <label><input type="checkbox" name="edit_addons" value="Vanilla Syrup">  Vanilla Syrup (+RM1.50)</label>
                    <label><input type="checkbox" name="edit_addons" value="Almond Milk">  Almond Milk (+RM2.00)</label>
                </div>
            </div>
            
            <button type="submit" class="btn-save"> Save Changes</button>
        </form>
    </div>
</div>

<script>
    function openEditModal(index, name, size, temperature, quantity, addons) {
        document.getElementById('editIndex').value = index;
        document.getElementById('editProductName').value = name;
        document.getElementById('editSize').value = size;
        document.getElementById('editTemperature').value = temperature;
        document.getElementById('editQuantity').value = quantity;
        
        var checkboxes = document.querySelectorAll('#editAddons input');
        checkboxes.forEach(function(cb) { cb.checked = false; });
        
        if(addons && addons !== '-') {
            var addonList = addons.split(', ');
            checkboxes.forEach(function(cb) {
                if(addonList.includes(cb.value)) {
                    cb.checked = true;
                }
            });
        }
        
        document.getElementById('editModal').style.display = 'block';
    }
    
    function closeModal() {
        document.getElementById('editModal').style.display = 'none';
    }
    
    window.onclick = function(event) {
        if(event.target == document.getElementById('editModal')) {
            closeModal();
        }
    }
</script>

<div class="footer">
    <p>&copy; 2026 DAS Coffee System - Serving the best beverages</p>
</div>

</body>
</html>