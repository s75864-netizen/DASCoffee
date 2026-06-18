<%@ page import="java.sql.*, java.text.SimpleDateFormat" %>
<!DOCTYPE html>
<html>
<head>
    <title>Cashier Dashboard - Coffee Shop</title>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="stylesheet" href="css/style.css">
    <style>
        .alert-warning { background: #fff3e0; border-left: 4px solid #ff9800; padding: 12px 15px; border-radius: 8px; margin: 10px 0; color: #e65100; }
        .orders-table { width: 100%; border-collapse: collapse; background: white; border-radius: 16px; overflow: hidden; }
        .orders-table th { background: #d7ccc8; color: #4e342e; padding: 12px; text-align: left; font-weight: 700; }
        .orders-table td { padding: 12px; border-bottom: 1px solid #e0d6ce; color: #4e342e; }
        .btn-confirm { background: #4caf50; color: white; border: none; padding: 8px 20px; border-radius: 25px; cursor: pointer; }
        .logout-btn { background: #8d6e63; color: white; padding: 10px 22px; text-decoration: none; border-radius: 40px; display: inline-block; }
        .tab-btn { background: #efebe9; border: none; padding: 12px 28px; border-radius: 40px; cursor: pointer; font-weight: 600; color: #4e342e; }
        .tab-btn.active { background: #6d4c41; color: white; }
        .tab-content { display: none; background: #efebe9; border-radius: 20px; padding: 25px; overflow-x: auto; }
        .tab-content.active { display: block; }
        .tabs { display: flex; gap: 12px; margin-bottom: 25px; flex-wrap: wrap; align-items: center; }
        .header { background: #4e342e; color: white; padding: 25px 20px; text-align: center; }
        .container { max-width: 1400px; margin: 30px auto; padding: 0 25px; }
        .welcome { background: linear-gradient(135deg, #6d4c41, #4e342e); color: white; padding: 30px; border-radius: 20px; margin-bottom: 30px; text-align: center; }
        .message { padding: 12px; border-radius: 12px; margin-bottom: 20px; }
        .message.success { background: #d4edda; color: #155724; border-left: 4px solid #4caf50; }
        .footer { background: #4e342e; color: #d7ccc8; text-align: center; padding: 25px; margin-top: 50px; }
    </style>
</head>
<body>

<div class="header">
    <h1>Cashier Dashboard</h1>
    <p>Manage payments for completed orders</p>
</div>

<div class="container">
    <%
        if(session.getAttribute("username") == null || !"cashier".equals(session.getAttribute("role"))) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        String cashierName = (String) session.getAttribute("username");
        String message = request.getParameter("message");
        String error = request.getParameter("error");
        SimpleDateFormat sdf = new SimpleDateFormat("dd-MM-yyyy");
    %>
    
    <div class="welcome">
        <h2>Welcome, <%= cashierName %></h2>
        <p>Orders that are ready for pickup and payment</p>
    </div>
    
    <% if(message != null) { %>
        <div class="message success"><%= message %></div>
    <% } %>
    <% if(error != null) { %>
        <div class="alert-warning">?? <%= error %></div>
    <% } %>
    
    <div class="tabs">
        <button class="tab-btn active" onclick="showTab('ready')">Ready for Payment</button>
        <button class="tab-btn" onclick="showTab('all')">All Orders</button>
        <a href="logout.jsp" class="logout-btn" style="margin-left: auto;">Logout</a>
    </div>
    
    <!-- READY FOR PAYMENT TAB -->
    <div id="readyTab" class="tab-content active">
        <h3>Orders Ready for Pickup &amp; Payment (Cash Only)</h3>
        <table class="orders-table">
            <thead><tr><th>Order ID</th><th>Customer</th><th>Date</th><th>Total (RM)</th><th>Payment Method</th><th>Action</th></tr></thead>
            <tbody>
            <%
                Connection conn = null;
                PreparedStatement pstmt = null;
                ResultSet rs = null;
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/dassystem", "root", "admin");
                    
                    String sql = "SELECT o.orderID, o.orderDate, c.username as customerName, " +
                                "COALESCE((SELECT SUM(subtotal) FROM orderItem WHERE orderID = o.orderID), 0) as total, " +
                                "p.paymentType " +
                                "FROM orders o " +
                                "JOIN customer c ON o.userID = c.userID " +
                                "LEFT JOIN payment p ON o.orderID = p.orderID " +
                                "WHERE o.orderStatus = 'Completed' " +
                                "AND p.paymentStatus = 'Pending' " +
                                "AND p.paymentType = 'Cash' " +
                                "ORDER BY o.orderID DESC";
                    
                    pstmt = conn.prepareStatement(sql);
                    rs = pstmt.executeQuery();
                    boolean hasRows = false;
                    while(rs.next()) {
                        hasRows = true;
                        java.sql.Date orderDateSql = rs.getDate("orderDate");
                        String formattedDate = (orderDateSql != null) ? sdf.format(orderDateSql) : "-";
            %>
                        <tr>
                            <td><%= rs.getInt("orderID") %></td>
                            <td><%= rs.getString("customerName") %></td>
                            <td><%= formattedDate %></td>
                            <td>RM <%= String.format("%.2f", rs.getDouble("total")) %></td>
                            <td>Cash</a></td>
                            <td><button class="btn-confirm" onclick="confirmPayment(<%= rs.getInt("orderID") %>, '<%= rs.getString("customerName") %>', <%= rs.getDouble("total") %>, 'Cash')">Confirm Payment</button></a></td>
                        </tr>
            <%
                    }
                    if(!hasRows) out.println("<tr><td colspan='6' style='text-align:center; padding:30px;'>No cash payments pending.</a></td>");
                } catch(Exception e) { out.println("<tr><td colspan='6' style='color:red;'>Error: " + e.getMessage() + "</a></tr>");
                } finally { try { if(rs != null) rs.close(); if(pstmt != null) pstmt.close(); if(conn != null) conn.close(); } catch(Exception e) {} }
            %>
            </tbody>
        </table>
    </div>
    
    <!-- ALL ORDERS TAB -->
    <div id="allTab" class="tab-content">
        <h3>All Orders</h3>
        <table class="orders-table">
            <thead><tr><th>Order ID</th><th>Customer</th><th>Date</th><th>Total (RM)</th><th>Order Status</th><th>Payment Method</th><th>Payment Status</th></tr></thead>
            <tbody>
            <%
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/dassystem", "root", "admin");
                    
                    // FIXED QUERY - menggunakan subquery untuk total (tak guna JOIN orderItem)
                    String sql = "SELECT o.orderID, o.orderDate, o.orderStatus, c.username as customerName, " +
                                "COALESCE((SELECT SUM(subtotal) FROM orderItem WHERE orderID = o.orderID), 0) as total, " +
                                "p.paymentType, p.paymentStatus " +
                                "FROM orders o " +
                                "JOIN customer c ON o.userID = c.userID " +
                                "LEFT JOIN payment p ON o.orderID = p.orderID " +
                                "ORDER BY o.orderID DESC LIMIT 50";
                    
                    pstmt = conn.prepareStatement(sql);
                    rs = pstmt.executeQuery();
                    boolean hasRows = false;
                    while(rs.next()) {
                        hasRows = true;
                        String payStatus = rs.getString("paymentStatus");
                        String paymentType = rs.getString("paymentType");
                        if(payStatus == null) payStatus = "Pending";
                        if(paymentType == null) paymentType = "-";
                        java.sql.Date orderDateSql = rs.getDate("orderDate");
                        String formattedDate = (orderDateSql != null) ? sdf.format(orderDateSql) : "-";
            %>
                        <tr>
                            <td><%= rs.getInt("orderID") %></td>
                            <td><%= rs.getString("customerName") %></td>
                            <td><%= formattedDate %></td>
                            <td>RM <%= String.format("%.2f", rs.getDouble("total")) %></td>
                            <td><%= rs.getString("orderStatus") %></td>
                            <td><%= paymentType %></td>
                            <td><%= payStatus %></td>
                        </tr>
            <%
                    }
                    if(!hasRows) out.println("<tr><td colspan='7' style='text-align:center; padding:30px;'>No orders found.</a></tr>");
                } catch(Exception e) { out.println("<tr><td colspan='7' style='color:red; text-align:center;'>Error: " + e.getMessage() + "</a></tr>");
                } finally { try { if(rs != null) rs.close(); if(pstmt != null) pstmt.close(); if(conn != null) conn.close(); } catch(Exception e) {} }
            %>
            </tbody>
        </table>
    </div>
</div>

<script>
    function showTab(tab) {
        document.querySelectorAll('.tab-btn').forEach(btn => btn.classList.remove('active'));
        event.target.classList.add('active');
        document.getElementById('readyTab').classList.remove('active');
        document.getElementById('allTab').classList.remove('active');
        if(tab === 'ready') document.getElementById('readyTab').classList.add('active');
        else if(tab === 'all') document.getElementById('allTab').classList.add('active');
    }
    
    function confirmPayment(orderID, customerName, total, paymentType) {
        if(confirm('Confirm payment for Order #' + orderID + ' from ' + customerName + '?\nAmount: RM ' + total.toFixed(2) + '\nPayment Method: ' + paymentType)) {
            window.location.href = 'ConfirmCashierPaymentServlet?orderID=' + orderID + '&paymentMethod=' + encodeURIComponent(paymentType);
        }
    }
</script>

<div class="footer">
    <p>&copy; 2026 DAS Coffee System - Serving the best beverages</p>
</div>

</body>
</html>