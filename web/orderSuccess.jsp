<%@ page import="java.sql.*" %>
<%
    if(session.getAttribute("username") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    String orderID = request.getParameter("orderID");
%>
<!DOCTYPE html>
<html>
<head>
    <title>Order Placed - Coffee Shop</title>
    <link rel="stylesheet" href="css/style.css">
    <style>
        .success-container {
            max-width: 500px;
            margin: 50px auto;
            background: #efebe9;
            border-radius: 20px;
            padding: 35px;
            text-align: center;
        }
        .order-number {
            font-size: 48px;
            font-weight: bold;
            color: #6d4c41;
            margin: 20px 0;
        }
        .instruction {
            background: #fff3e0;
            padding: 15px;
            border-radius: 12px;
            margin: 20px 0;
            text-align: left;
        }
    </style>
</head>
<body>

<div class="header">
    <h1>Order Placed Successfully</h1>
</div>

<div class="success-container">
    <div style="font-size: 64px;">?</div>
    <h2>Your Order Has Been Received!</h2>
    <div class="order-number">#<%= orderID %></div>
    
    <div class="instruction">
        <p><strong>What happens next?</strong></p>
        <p>1. Barista will review your order</p>
        <p>2. Barista will prepare your drink</p>
        <p>3. When ready, proceed to cashier to pay</p>
    </div>
    
    <p>You will be notified when your order is ready.</p>
    
    <div style="margin-top: 25px;">
        <a href="customerDashboard.jsp" class="back-btn">Track My Order</a>
        <a href="product.jsp" class="cart-btn" style="margin-left: 10px;">Order More</a>
    </div>
</div>

<div class="footer">
    <p>&copy; 2026 DAS Coffee System - Serving the best beverages</p>
</div>

</body>
</html>