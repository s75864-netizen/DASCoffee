<%@ page import="java.sql.*" %>
<%
    if(session.getAttribute("username") == null || !"customer".equals(session.getAttribute("role"))) {
        response.sendRedirect("login.jsp");
        return;
    }
    String username = (String) session.getAttribute("username");
%>
<!DOCTYPE html>
<html>
<head>
    <title>Our Menu - Coffee Shop</title>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="stylesheet" href="css/style.css">
    <style>
        .menu-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            gap: 25px;
            margin-bottom: 40px;
        }
        .product-card {
            background: white;
            border-radius: 20px;
            overflow: hidden;
            cursor: pointer;
            transition: transform 0.3s, box-shadow 0.3s;
            box-shadow: 0 4px 12px rgba(0,0,0,0.1);
        }
        .product-card:hover {
            transform: translateY(-8px);
            box-shadow: 0 8px 25px rgba(0,0,0,0.15);
        }
        .product-image {
            height: 200px;
            overflow: hidden;
            background: #f5f0e6;
        }
        .product-image img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.3s;
        }
        .product-card:hover .product-image img {
            transform: scale(1.05);
        }
        .product-info {
            padding: 18px;
            text-align: center;
        }
        .product-name {
            font-size: 18px;
            font-weight: 700;
            color: #4e342e;
            margin-bottom: 8px;
        }
        .product-price {
            font-size: 22px;
            color: #6d4c41;
            font-weight: 800;
        }
        .product-size {
            font-size: 13px;
            color: #8d6e63;
            margin-top: 5px;
        }
    </style>
</head>
<body>

<div class="header">
    <h1>Coffee Shop</h1>
    <p>Premium Beverages</p>
    <div class="header-actions">
        <a href="customerDashboard.jsp" class="back-btn">Dashboard</a>
        <a href="cart.jsp" class="cart-btn">Cart</a>
    </div>
</div>

<div class="container">
    <div class="welcome">
        <h2>Welcome back, <%= username %>!</h2>
        <p>Tap on any drink to customize your order</p>
    </div>
    
    <div class="menu-grid">
        <%
            Connection conn = null;
            Statement stmt = null;
            ResultSet rs = null;
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/dassystem", "root", "admin");
                String sql = "SELECT productID, productName, price, size, image_url FROM product WHERE availability_status = 'Available' ORDER BY productName";
                stmt = conn.createStatement();
                rs = stmt.executeQuery(sql);
                while(rs.next()) {
                    int productID = rs.getInt("productID");
                    String productName = rs.getString("productName");
                    double price = rs.getDouble("price");
                    String size = rs.getString("size");
                    String imageUrl = rs.getString("image_url");
                    
                    if(imageUrl == null || imageUrl.isEmpty()) {
                        imageUrl = "https://cdn-icons-png.flaticon.com/512/1047/1047503.png";
                    }
        %>
                    <div class="product-card" onclick="window.location.href='productDetail.jsp?productID=<%= productID %>'">
                        <div class="product-image">
                            <img src="<%= imageUrl %>" alt="<%= productName %>" onerror="this.src='https://cdn-icons-png.flaticon.com/512/1047/1047503.png'">
                        </div>
                        <div class="product-info">
                            <div class="product-name"><%= productName %></div>
                            <div class="product-price">RM <%= String.format("%.2f", price) %></div>
                            <div class="product-size"><%= size %></div>
                        </div>
                    </div>
        <%
                }
            } catch(Exception e) {
                out.println("<p>Error loading products: " + e.getMessage() + "</p>");
            } finally {
                try { if(rs != null) rs.close(); if(stmt != null) stmt.close(); if(conn != null) conn.close(); } catch(Exception e) {}
            }
        %>
    </div>
</div>

<div class="footer">
    <p>&copy; 2026 DAS Coffee System - Serving the best beverages</p>
</div>

</body>
</html>