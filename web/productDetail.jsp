<%@ page import="java.sql.*" %>
<%
    if(session.getAttribute("username") == null || !"customer".equals(session.getAttribute("role"))) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    String productID = request.getParameter("productID");
    String productName = "";
    double price = 0;
    String size = "";
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/dassystem", "root", "admin");
        PreparedStatement pstmt = conn.prepareStatement("SELECT productName, price, size FROM product WHERE productID = ?");
        pstmt.setInt(1, Integer.parseInt(productID));
        ResultSet rs = pstmt.executeQuery();
        if(rs.next()) {
            productName = rs.getString("productName");
            price = rs.getDouble("price");
            size = rs.getString("size");
        }
        rs.close();
        pstmt.close();
        conn.close();
    } catch(Exception e) {
        e.printStackTrace();
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title><%= productName %> - Coffee Shop</title>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="stylesheet" href="css/style.css">
    <style>
        .detail-container {
            max-width: 600px;
            margin: 0 auto;
            background: #efebe9;
            border-radius: 28px;
            padding: 30px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.2);
        }
        .product-title {
            text-align: center;
            color: #4e342e;
            font-size: 28px;
            margin-bottom: 10px;
        }
        .product-price {
            text-align: center;
            color: #6d4c41;
            font-size: 24px;
            font-weight: bold;
            margin-bottom: 25px;
        }
        .form-group {
            margin-bottom: 20px;
        }
        .form-group label {
            display: block;
            margin-bottom: 8px;
            font-weight: 700;
            color: #4e342e;
        }
        .form-group select, 
        .form-group input,
        .form-group textarea {
            width: 100%;
            padding: 12px;
            border: 1px solid #d7ccc8;
            border-radius: 12px;
            background: white;
        }
        .addons-group {
            background: white;
            padding: 15px;
            border-radius: 12px;
            border: 1px solid #d7ccc8;
        }
        .addons-group label {
            display: inline-block;
            margin-right: 20px;
            font-weight: normal;
        }
        .addons-group input {
            width: auto;
            margin-right: 5px;
        }
        .btn-submit {
            width: 100%;
            background: #6d4c41;
            color: white;
            border: none;
            padding: 14px;
            border-radius: 40px;
            font-size: 16px;
            font-weight: 700;
            cursor: pointer;
            margin-top: 10px;
        }
        .btn-submit:hover {
            background: #5d4037;
        }
        .back-link {
            display: inline-block;
            margin-top: 20px;
            text-align: center;
            width: 100%;
        }
        .row-2cols {
            display: flex;
            gap: 15px;
        }
        .row-2cols .form-group {
            flex: 1;
        }
        @media (max-width: 480px) {
            .row-2cols {
                flex-direction: column;
                gap: 0;
            }
        }
    </style>
</head>
<body>

<div class="header">
    <h1><%= productName %></h1>
    <div class="header-actions">
        <a href="product.jsp" class="back-btn">Back to Menu</a>
        <a href="cart.jsp" class="cart-btn">Cart</a>
    </div>
</div>

<div class="container">
    <div class="detail-container">
        <div class="product-title"> <%= productName %></div>
        <div class="product-price">RM <%= String.format("%.2f", price) %></div>
        
        <form action="AddToCartServlet" method="post">
            <input type="hidden" name="productID" value="<%= productID %>">
            <input type="hidden" name="productName" value="<%= productName %>">
            <input type="hidden" name="basePrice" value="<%= price %>">
            
            <div class="row-2cols">
                <div class="form-group">
                    <label>Size:</label>
                    <select name="size" class="form-control">
                        <option value="Regular">Regular (RM <%= String.format("%.2f", price) %>)</option>
                        <option value="Large">Large (RM <%= String.format("%.2f", price + 2) %>)</option>
                    </select>
                </div>
                
                <div class="form-group">
                    <label>Hot / Cold:</label>
                    <select name="temperature" class="form-control">
                        <option value="Hot">Hot</option>
                        <option value="Cold">Cold  (+RM1.00)</option>
                    </select>
                </div>
            </div>
            
            <div class="form-group">
                <label>Quantity:</label>
                <input type="number" name="quantity" value="1" min="1" max="10">
            </div>
            
            <div class="form-group">
                <label>Add-ons (extra charge):</label>
                <div class="addons-group">
                    <label><input type="checkbox" name="addons" value="Whipped Cream"> Whipped Cream (+RM1.50)</label>
                    <label><input type="checkbox" name="addons" value="Extra Shot"> Extra Shot (+RM2.00)</label>
                    <label><input type="checkbox" name="addons" value="Caramel Syrup"> Caramel Syrup (+RM1.50)</label>
                    <label><input type="checkbox" name="addons" value="Vanilla Syrup"> Vanilla Syrup (+RM1.50)</label>
                    <label><input type="checkbox" name="addons" value="Almond Milk"> Almond Milk (+RM2.00)</label>
                </div>
                <small style="color: #8d6e63;">Select any add-ons you want</small>
            </div>
            
            <div class="form-group">
                <label>Special Instructions:</label>
                <textarea name="instructions" rows="3" placeholder="Any special requests? (e.g., less sugar, extra hot, etc.)"></textarea>
            </div>
            
            <button type="submit" class="btn-submit">Add to Cart</button>
        </form>
        
        <div class="back-link">
            <a href="product.jsp"> Back to Menu</a>
        </div>
    </div>
</div>

<div class="footer">
    <p>&copy; 2026 DAS Coffee System - Serving the best beverages</p>
</div>

</body>
</html>