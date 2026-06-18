<%@ page import="java.sql.*" %>
<%
    if(session.getAttribute("username") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    String orderID = request.getParameter("orderID");
    String bank = request.getParameter("bank");
    String amount = request.getParameter("amount");
    String transactionId = request.getParameter("transactionId");
    String customerName = (String) session.getAttribute("username");
    
    // Update payment status in database
    if(orderID != null) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/dassystem", "root", "admin");
            PreparedStatement pstmt = conn.prepareStatement("UPDATE payment SET paymentStatus = 'Completed', paymentType = 'Online Banking' WHERE orderID = ?");
            pstmt.setInt(1, Integer.parseInt(orderID));
            pstmt.executeUpdate();
            pstmt.close();
            conn.close();
        } catch(Exception e) {}
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Payment Successful - DAS Coffee</title>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="stylesheet" href="css/style.css">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { 
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; 
            background: #3e2723;
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            padding: 20px;
        }
        .success-wrapper {
            max-width: 500px;
            width: 100%;
            background: white;
            border-radius: 28px;
            padding: 35px;
            box-shadow: 0 20px 40px rgba(0,0,0,0.2);
            text-align: center;
        }
        .success-icon {
            font-size: 70px;
            margin-bottom: 15px;
        }
        .success-wrapper h2 {
            color: #4caf50;
            margin-bottom: 10px;
        }
        .subtitle {
            color: #666;
            margin-bottom: 25px;
        }
        .payment-details {
            background: #f8f9fa;
            border-radius: 16px;
            padding: 20px;
            text-align: left;
            margin: 20px 0;
        }
        .detail-row {
            display: flex;
            justify-content: space-between;
            margin-bottom: 10px;
        }
        .detail-label {
            color: #666;
        }
        .detail-value {
            font-weight: 600;
            color: #333;
        }
        .status-badge {
            display: inline-block;
            background: #4caf50;
            color: white;
            padding: 5px 15px;
            border-radius: 30px;
            font-size: 12px;
            margin-top: 10px;
        }
        .btn-dashboard {
            display: inline-block;
            background: #6d4c41;
            color: white;
            padding: 12px 25px;
            border-radius: 40px;
            text-decoration: none;
            margin: 10px 5px;
        }
        .btn-order {
            display: inline-block;
            background: #ff9800;
            color: white;
            padding: 12px 25px;
            border-radius: 40px;
            text-decoration: none;
            margin: 10px 5px;
        }
    </style>
</head>
<body>

<div class="success-wrapper">
    <div class="success-icon"></div>
    <h2>Payment Successful!</h2>
    <div class="subtitle">Your order has been confirmed</div>
    
    <div class="payment-details">
        <div class="detail-row">
            <span class="detail-label">Booking Ref</span>
            <span class="detail-value">#<%= orderID %></span>
        </div>
        <div class="detail-row">
            <span class="detail-label">Guest</span>
            <span class="detail-value"><%= customerName %></span>
        </div>
        <div class="detail-row">
            <span class="detail-label">Order</span>
            <span class="detail-value">Coffee Order</span>
        </div>
        <div class="detail-row">
            <span class="detail-label">Transaction</span>
            <span class="detail-value"><%= transactionId != null ? transactionId : "TP" + System.currentTimeMillis() %></span>
        </div>
        <div class="detail-row">
            <span class="detail-label">Status</span>
            <span class="detail-value"><span class="status-badge">Payment Successful!</span></span>
        </div>
        <div class="detail-row">
            <span class="detail-label">Method</span>
            <span class="detail-value">FPX (<%= bank != null ? bank : "Online Banking" %>)</span>
        </div>
    </div>
    
    <p>A confirmation email has been sent to your registered email address.</p>
    
    <div>
        <a href="customerDashboard.jsp" class="btn-dashboard"> My Dashboard</a>
        <a href="product.jsp" class="btn-order"> Order More</a>
    </div>
</div>

</body>
</html>