<%@ page import="java.sql.*" %>
<%
    if(session.getAttribute("username") == null || !"customer".equals(session.getAttribute("role"))) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    String orderID = request.getParameter("orderID");
    Double totalAmount = (Double) session.getAttribute("pendingOrderTotal");
    
    if(orderID == null && totalAmount == null) {
        response.sendRedirect("cart.jsp");
        return;
    }
    
    // Get total from database if not in session
    if(totalAmount == null && orderID != null) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/dassystem", "root", "admin");
            PreparedStatement pstmt = conn.prepareStatement("SELECT COALESCE(SUM(subtotal), 0) as total FROM orderItem WHERE orderID = ?");
            pstmt.setInt(1, Integer.parseInt(orderID));
            ResultSet rs = pstmt.executeQuery();
            if(rs.next()) {
                totalAmount = rs.getDouble("total");
            }
            rs.close();
            pstmt.close();
            conn.close();
        } catch(Exception e) {}
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Payment - Coffee Shop</title>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="stylesheet" href="css/style.css">
    <style>
        .payment-container {
            max-width: 550px;
            margin: 40px auto;
            background: #efebe9;
            border-radius: 28px;
            padding: 30px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.2);
        }
        .payment-header {
            text-align: center;
            margin-bottom: 25px;
        }
        .payment-header h2 {
            color: #4e342e;
            font-size: 28px;
        }
        .order-info {
            background: #d7ccc8;
            padding: 15px;
            border-radius: 16px;
            margin-bottom: 25px;
        }
        .order-info p {
            margin: 8px 0;
            color: #4e342e;
        }
        .payment-option {
            background: white;
            border: 2px solid #d7ccc8;
            border-radius: 20px;
            padding: 18px;
            margin-bottom: 15px;
            cursor: pointer;
            display: flex;
            align-items: center;
            gap: 15px;
            transition: all 0.2s;
        }
        .payment-option:hover {
            border-color: #6d4c41;
            transform: translateX(5px);
        }
        .payment-option.selected {
            border-color: #4caf50;
            background: #e8f5e9;
        }
        .payment-option input {
            width: 20px;
            height: 20px;
            margin: 0;
            cursor: pointer;
        }
        .payment-icon {
            font-size: 36px;
        }
        .payment-details {
            flex: 1;
        }
        .payment-details h4 {
            color: #4e342e;
            margin-bottom: 4px;
            font-size: 16px;
        }
        .payment-details p {
            color: #8d6e63;
            font-size: 12px;
        }
        
        /* Online Banking Form */
        .bank-form {
            display: none;
            background: white;
            padding: 20px;
            border-radius: 20px;
            margin-top: 20px;
        }
        .form-group {
            margin-bottom: 18px;
        }
        .form-group label {
            display: block;
            margin-bottom: 8px;
            font-weight: bold;
            color: #4e342e;
        }
        .form-group select, .form-group input {
            width: 100%;
            padding: 12px;
            border: 1px solid #d7ccc8;
            border-radius: 12px;
            font-size: 14px;
        }
        .btn-pay {
            width: 100%;
            background: #4caf50;
            color: white;
            border: none;
            padding: 14px;
            border-radius: 40px;
            font-size: 16px;
            font-weight: bold;
            cursor: pointer;
            margin-top: 15px;
        }
        .btn-pay:hover {
            background: #45a049;
        }
        .info-note {
            font-size: 12px;
            color: #8d6e63;
            text-align: center;
            margin-top: 15px;
        }
        .back-link {
            text-align: center;
            margin-top: 15px;
        }
        .back-link a {
            color: #6d4c41;
            text-decoration: none;
        }
        .bank-logos {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
            margin-bottom: 15px;
        }
        .bank-logos span {
            background: #efebe9;
            padding: 5px 12px;
            border-radius: 20px;
            font-size: 12px;
        }
        @media (max-width: 480px) {
            .payment-container {
                padding: 20px;
                margin: 20px;
            }
        }
    </style>
</head>
<body>

<div class="header">
    <h1>Complete Payment</h1>
    <p>Select your payment method</p>
</div>

<div class="payment-container">
    <div class="payment-header">
        <div style="font-size: 48px;"></div>
        <h2>Payment Details</h2>
    </div>
    
    <div class="order-info">
        <p><strong>Order ID:</strong> #<%= orderID %></p>
        <p><strong>Total Amount:</strong> RM <%= String.format("%.2f", totalAmount) %></p>
    </div>
    
    <!-- Payment Options Selection -->
    <div id="methodSelection">
        <!-- Option 1: Cash -->
        <div class="payment-option" onclick="selectPayment('cash')">
            <input type="radio" name="paymentMethod" id="cashRadio">
            <div class="payment-icon"></div>
            <div class="payment-details">
                <h4>Cash</h4>
                <p>Pay with cash at the counter when order is ready</p>
            </div>
        </div>
        
        <!-- Option 2: Online Banking (FPX) -->
        <div class="payment-option" onclick="selectPayment('online')">
            <input type="radio" name="paymentMethod" id="onlineRadio">
            <div class="payment-icon"></div>
            <div class="payment-details">
                <h4>Online Banking (FPX)</h4>
                <p>Pay using Maybank, CIMB, RHB, or other banks</p>
            </div>
        </div>
    </div>
    
    <!-- Online Banking Form -->
    <div id="onlineForm" class="bank-form">
        <h4 style="margin-bottom: 15px; color: #4e342e;">Online Banking Login</h4>
        
        
        
        <form method="post" action="ProcessPaymentServlet" id="onlinePaymentForm">
            <input type="hidden" name="orderID" value="<%= orderID %>">
            <input type="hidden" name="amount" value="<%= totalAmount %>">
            <input type="hidden" name="paymentMethod" value="Online Banking">
            
            <div class="form-group">
                <label>Select Bank:</label>
                <select name="bank" required>
                    <option value="">-- Select Bank --</option>
                    <option value="Maybank">Maybank</option>
                    <option value="CIMB Bank">CIMB Bank</option>
                    <option value="RHB Bank">RHB Bank</option>
                    <option value="Public Bank">Public Bank</option>
                    <option value="Hong Leong Bank">Hong Leong Bank</option>
                    <option value="Bank Islam">Bank Islam</option>
                    <option value="Bank Rakyat">Bank Rakyat</option>
                    <option value="BSN">BSN</option>
                    <option value="AmBank">AmBank</option>
                </select>
            </div>
            
            <div class="form-group">
                <label>Username / ID:</label>
                <input type="text" name="username" placeholder="Enter your online banking username" required>
            </div>
            
            <div class="form-group">
                <label>Password:</label>
                <input type="password" name="password" placeholder="Enter your online banking password" required>
            </div>
            
            <button type="submit" class="btn-pay">Confirm Payment</button>
        </form>
        
        <div class="info-note">
             This is a simulation. No actual transaction will be processed.
        </div>
        
        <div class="back-link">
            <button onclick="backToSelection()" style="background:none; border:none; color:#6d4c41; cursor:pointer;"> Back</button>
        </div>
    </div>
    
    <div id="cashNote" style="display:none; background:#d7ccc8; padding:15px; border-radius:16px; margin-top:20px;">
        <p>Your order has been placed. Please proceed to the cashier counter to pay.</p>
        <div style="margin-top:15px;">
            <form method="post" action="ProcessPaymentServlet">
                <input type="hidden" name="orderID" value="<%= orderID %>">
                <input type="hidden" name="amount" value="<%= totalAmount %>">
                <input type="hidden" name="paymentMethod" value="Cash">
                <button type="submit" class="btn-pay">Confirm Order</button>
            </form>
        </div>
        <div class="back-link">
            <button onclick="backToSelection()" style="background:none; border:none; color:#6d4c41; cursor:pointer;">? Back</button>
        </div>
    </div>
    
    <div class="back-link" style="margin-top:20px;">
        <a href="cart.jsp"> Back to Cart</a>
    </div>
</div>

<script>
    function selectPayment(type) {
        document.querySelectorAll('.payment-option').forEach(opt => opt.classList.remove('selected'));
        
        if(type === 'cash') {
            document.getElementById('cashRadio').checked = true;
            document.getElementById('cashRadio').closest('.payment-option').classList.add('selected');
            document.getElementById('onlineForm').style.display = 'none';
            document.getElementById('cashNote').style.display = 'block';
            document.getElementById('methodSelection').style.display = 'none';
        } else if(type === 'online') {
            document.getElementById('onlineRadio').checked = true;
            document.getElementById('onlineRadio').closest('.payment-option').classList.add('selected');
            document.getElementById('onlineForm').style.display = 'block';
            document.getElementById('cashNote').style.display = 'none';
            document.getElementById('methodSelection').style.display = 'none';
        }
    }
    
    function backToSelection() {
        document.getElementById('methodSelection').style.display = 'block';
        document.getElementById('onlineForm').style.display = 'none';
        document.getElementById('cashNote').style.display = 'none';
        document.getElementById('cashRadio').checked = false;
        document.getElementById('onlineRadio').checked = false;
        document.querySelectorAll('.payment-option').forEach(opt => opt.classList.remove('selected'));
    }
</script>

<div class="footer">
    <p>&copy; 2026 DAS Coffee System - Serving the best beverages</p>
</div>

</body>
</html>