<%@ page import="java.sql.*, java.text.*, java.util.*" %>
<!DOCTYPE html>
<html>
<head>
    <title>Sales Reports - Coffee Shop</title>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <link rel="stylesheet" href="css/style.css">
    <style>
        .report-container {
            background: #efebe9;
            border-radius: 20px;
            padding: 25px;
            margin-bottom: 25px;
        }
        
        .filter-bar {
            background: #efebe9;
            padding: 20px;
            border-radius: 16px;
            margin-bottom: 30px;
        }
        
        .filter-form {
            display: flex;
            gap: 15px;
            align-items: flex-end;
            flex-wrap: wrap;
        }
        
        .filter-group {
            flex: 1;
            min-width: 150px;
        }
        
        .filter-group label {
            display: block;
            margin-bottom: 5px;
            color: #4e342e;
            font-weight: 700;
        }
        
        .filter-group input {
            width: 100%;
            padding: 10px;
            border: 1px solid #d7ccc8;
            border-radius: 10px;
        }
        
        .btn-filter {
            background: #6d4c41;
            color: white;
            border: none;
            padding: 10px 25px;
            border-radius: 30px;
            cursor: pointer;
            font-weight: 600;
        }
        
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }
        
        .stat-card {
            background: white;
            padding: 20px;
            border-radius: 16px;
            text-align: center;
            box-shadow: 0 2px 8px rgba(0,0,0,0.1);
        }
        
        .stat-value {
            font-size: 28px;
            font-weight: 800;
            color: #4e342e;
        }
        
        .stat-label {
            color: #8d6e63;
            margin-top: 5px;
            font-size: 13px;
        }
        
        .charts-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(450px, 1fr));
            gap: 25px;
            margin-bottom: 30px;
        }
        
        .chart-card {
            background: white;
            border-radius: 16px;
            padding: 20px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.1);
        }
        
        .chart-card h3 {
            color: #4e342e;
            margin-bottom: 15px;
            text-align: center;
            font-size: 18px;
        }
        
        .chart-card canvas {
            max-height: 250px;
            width: 100%;
        }
        
        .no-data-message {
            text-align: center;
            padding: 40px;
            color: #8d6e63;
        }
        
        .date-range-display {
            background: #d7ccc8;
            padding: 10px 15px;
            border-radius: 12px;
            margin-bottom: 15px;
            text-align: center;
            font-weight: bold;
            color: #4e342e;
        }
        
        @media (max-width: 768px) {
            .charts-grid {
                grid-template-columns: 1fr;
            }
            .stats-grid {
                grid-template-columns: repeat(2, 1fr);
            }
        }
    </style>
</head>
<body>

<div class="header">
    <h1>Sales Reports Dashboard</h1>
    <p>Visual Analytics for Store Manager</p>
</div>

<div class="container">
    <%
        if(session.getAttribute("username") == null || !"manager".equals(session.getAttribute("role"))) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        // Date formatter for display (dd-MM-yyyy)
        SimpleDateFormat sdfDisplay = new SimpleDateFormat("dd-MM-yyyy");
        SimpleDateFormat sdfChart = new SimpleDateFormat("dd/MM");
        
        // Get date range from request or default to last 30 days
        String startDateParam = request.getParameter("startDate");
        String endDateParam = request.getParameter("endDate");
        
        java.sql.Date startDateSql = null;
        java.sql.Date endDateSql = null;
        String startDateDisplay = "";
        String endDateDisplay = "";
        
        if(startDateParam == null || startDateParam.isEmpty()) {
            Calendar cal = Calendar.getInstance();
            cal.add(Calendar.DATE, -30);
            startDateSql = new java.sql.Date(cal.getTimeInMillis());
            endDateSql = new java.sql.Date(System.currentTimeMillis());
        } else {
            startDateSql = java.sql.Date.valueOf(startDateParam);
            endDateSql = java.sql.Date.valueOf(endDateParam);
        }
        
        // Format for display
        startDateDisplay = sdfDisplay.format(startDateSql);
        endDateDisplay = sdfDisplay.format(endDateSql);
        
        // Use SQL dates for query
        String startDateForQuery = startDateSql.toString();
        String endDateForQuery = endDateSql.toString();
        
        // Variables for data
        double totalSales = 0;
        int totalOrders = 0;
        double cashPayment = 0;
        double cardPayment = 0;
        double totalProfit = 0;
        
        // Daily sales data for line chart
        List<String> dailyDates = new ArrayList<>();
        List<Double> dailySales = new ArrayList<>();
        
        // Top products data for bar chart
        List<String> topProducts = new ArrayList<>();
        List<Integer> topProductQuantities = new ArrayList<>();
        
        // Order status distribution
        int pendingOrders = 0;
        int processingOrders = 0;
        int completedOrders = 0;
        int rejectedOrders = 0;
        
        Connection conn = null;
        
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/dassystem", "root", "admin");
            
            // ========== 1. TOTAL SALES & ORDERS ==========
            String sql = "SELECT COUNT(DISTINCT o.orderID) as totalOrders, " +
                        "COALESCE(SUM(p.paymentAmount), 0) as totalSales " +
                        "FROM orders o " +
                        "LEFT JOIN payment p ON o.orderID = p.orderID " +
                        "WHERE o.orderDate BETWEEN ? AND ?";
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, startDateForQuery);
            pstmt.setString(2, endDateForQuery);
            ResultSet rs = pstmt.executeQuery();
            if(rs.next()) {
                totalOrders = rs.getInt("totalOrders");
                totalSales = rs.getDouble("totalSales");
            }
            rs.close();
            pstmt.close();
            
            // ========== 2. PAYMENT BY TYPE (Cash vs Card) ==========
            sql = "SELECT " +
                  "COALESCE(SUM(CASE WHEN paymentType = 'Cash' THEN paymentAmount ELSE 0 END), 0) as cashTotal, " +
                  "COALESCE(SUM(CASE WHEN paymentType IN ('Debit/Credit Card', 'Credit Card') THEN paymentAmount ELSE 0 END), 0) as cardTotal " +
                  "FROM payment " +
                  "WHERE paymentDate BETWEEN ? AND ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, startDateForQuery);
            pstmt.setString(2, endDateForQuery);
            rs = pstmt.executeQuery();
            if(rs.next()) {
                cashPayment = rs.getDouble("cashTotal");
                cardPayment = rs.getDouble("cardTotal");
            }
            rs.close();
            pstmt.close();
            
            // ========== 3. DAILY SALES (Last 7 days) ==========
            // Get last 7 days in dd/MM format for chart
            Calendar cal = Calendar.getInstance();
            for(int i = 6; i >= 0; i--) {
                cal.setTime(new java.util.Date());
                cal.add(Calendar.DATE, -i);
                String dateStr = sdfChart.format(cal.getTime());
                dailyDates.add(dateStr);
                dailySales.add(0.0);
            }
            
            // Get actual sales data for last 7 days
            sql = "SELECT o.orderDate, COALESCE(SUM(p.paymentAmount), 0) as dailyTotal " +
                  "FROM orders o " +
                  "LEFT JOIN payment p ON o.orderID = p.orderID " +
                  "WHERE o.orderDate BETWEEN DATE_SUB(CURDATE(), INTERVAL 6 DAY) AND CURDATE() " +
                  "GROUP BY o.orderDate";
            Statement stmt = conn.createStatement();
            rs = stmt.executeQuery(sql);
            while(rs.next()) {
                java.sql.Date orderDateSql = rs.getDate("orderDate");
                if(orderDateSql != null) {
                    String dateStr = sdfChart.format(orderDateSql);
                    double dailyTotal = rs.getDouble("dailyTotal");
                    for(int i = 0; i < dailyDates.size(); i++) {
                        if(dailyDates.get(i).equals(dateStr)) {
                            dailySales.set(i, dailyTotal);
                            break;
                        }
                    }
                }
            }
            rs.close();
            stmt.close();
            
            // ========== 4. TOP 5 PRODUCTS ==========
            sql = "SELECT p.productName, COALESCE(SUM(oi.quantity), 0) as totalQuantity " +
                  "FROM product p " +
                  "LEFT JOIN orderItem oi ON p.productID = oi.productID " +
                  "LEFT JOIN orders o ON oi.orderID = o.orderID " +
                  "WHERE o.orderDate BETWEEN ? AND ? OR o.orderDate IS NULL " +
                  "GROUP BY p.productID " +
                  "ORDER BY totalQuantity DESC LIMIT 5";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, startDateForQuery);
            pstmt.setString(2, endDateForQuery);
            rs = pstmt.executeQuery();
            while(rs.next()) {
                String productName = rs.getString("productName");
                int qty = rs.getInt("totalQuantity");
                if(qty > 0 || topProducts.size() < 5) {
                    topProducts.add(productName);
                    topProductQuantities.add(qty);
                }
            }
            rs.close();
            pstmt.close();
            
            // If no products sold, add placeholder
            if(topProducts.isEmpty()) {
                topProducts.add("No Data");
                topProductQuantities.add(0);
            }
            
            // ========== 5. ORDER STATUS DISTRIBUTION ==========
            sql = "SELECT orderStatus, COUNT(*) as count FROM orders " +
                  "WHERE orderDate BETWEEN ? AND ? " +
                  "GROUP BY orderStatus";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, startDateForQuery);
            pstmt.setString(2, endDateForQuery);
            rs = pstmt.executeQuery();
            while(rs.next()) {
                String status = rs.getString("orderStatus");
                int count = rs.getInt("count");
                if("Pending".equalsIgnoreCase(status)) pendingOrders = count;
                else if("Processing".equalsIgnoreCase(status)) processingOrders = count;
                else if("Completed".equalsIgnoreCase(status)) completedOrders = count;
                else if("Rejected".equalsIgnoreCase(status)) rejectedOrders = count;
            }
            rs.close();
            pstmt.close();
            
            // Calculate profit (assume 30% margin)
            totalProfit = totalSales * 0.3;
            
        } catch(Exception e) {
            e.printStackTrace();
            out.println("<div class='message error'>Database Error: " + e.getMessage() + "</div>");
        } finally {
            try { if(conn != null) conn.close(); } catch(Exception e) {}
        }
    %>
    
    <!-- Filter Section -->
    <div class="filter-bar">
        <form class="filter-form" method="get">
            <div class="filter-group">
                <label>Start Date:</label>
                <input type="date" name="startDate" value="<%= startDateForQuery %>">
            </div>
            <div class="filter-group">
                <label>End Date:</label>
                <input type="date" name="endDate" value="<%= endDateForQuery %>">
            </div>
            <button type="submit" class="btn-filter">Apply Filter</button>
        </form>
        
        <!-- Display date range in dd-mm-yyyy format -->
        <div class="date-range-display">
             Date Range: <%= startDateDisplay %> to <%= endDateDisplay %>
        </div>
    </div>
    
    <!-- Stats Cards -->
    <div class="stats-grid">
        <div class="stat-card">
            <div class="stat-value">RM <%= String.format("%,.2f", totalSales) %></div>
            <div class="stat-label">Total Sales</div>
        </div>
        <div class="stat-card">
            <div class="stat-value"><%= totalOrders %></div>
            <div class="stat-label">Total Orders</div>
        </div>
        <div class="stat-card">
            <div class="stat-value">RM <%= String.format("%.2f", totalProfit) %></div>
            <div class="stat-label">Estimated Profit (30%)</div>
        </div>
        <div class="stat-card">
            <div class="stat-value">RM <%= String.format("%.2f", cashPayment) %></div>
            <div class="stat-label">Cash Payment</div>
        </div>
        <div class="stat-card">
            <div class="stat-value">RM <%= String.format("%.2f", cardPayment) %></div>
            <div class="stat-label">Card Payment</div>
        </div>
    </div>
    
    <% if(totalSales == 0 && totalOrders == 0) { %>
        <div class="no-data-message">
            <h3>No Data Available</h3>
            <p>There are no orders or payments in the selected date range.</p>
            <p>Try changing the date filter or make some test orders.</p>
        </div>
    <% } %>
    
    <!-- 4 CHARTS GRID -->
    <div class="charts-grid">
        <!-- Chart 1: Payment Methods Distribution (Doughnut) -->
        <div class="chart-card">
            <h3>Payment Methods Distribution</h3>
            <canvas id="paymentChart"></canvas>
        </div>
        
        <!-- Chart 2: Daily Sales Trend (Line Chart) -->
        <div class="chart-card">
            <h3>Daily Sales Trend (Last 7 Days)</h3>
            <canvas id="dailySalesChart"></canvas>
        </div>
        
        <!-- Chart 3: Top 5 Products (Bar Chart) -->
        <div class="chart-card">
            <h3>Top 5 Selling Products</h3>
            <canvas id="topProductsChart"></canvas>
        </div>
        
        <!-- Chart 4: Order Status Distribution (Doughnut) -->
        <div class="chart-card">
            <h3>Order Status Distribution</h3>
            <canvas id="orderStatusChart"></canvas>
        </div>
    </div>
    
    <div style="text-align: center; margin-top: 20px;">
        <a href="managerDashboard.jsp" class="back-btn">Back to Dashboard</a>
    </div>
</div>

<script>
    // Chart 1: Payment Methods
    var cashAmount = <%= cashPayment %>;
    var cardAmount = <%= cardPayment %>;
    
    if(cashAmount === 0 && cardAmount === 0) {
        cashAmount = 1;
        cardAmount = 1;
    }
    
    new Chart(document.getElementById('paymentChart'), {
        type: 'doughnut',
        data: {
            labels: ['Cash (RM <%= String.format("%.2f", cashPayment) %>)', 'Card (RM <%= String.format("%.2f", cardPayment) %>)'],
            datasets: [{
                data: [cashAmount, cardAmount],
                backgroundColor: ['#4caf50', '#2196f3'],
                borderWidth: 0
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: true,
            plugins: {
                legend: { position: 'bottom' }
            }
        }
    });
    
    // Chart 2: Daily Sales Trend
    var dailyLabels = [<% for(String date : dailyDates) { out.print("'" + date + "',"); } %>];
    var dailyData = [<% for(Double sale : dailySales) { out.print(sale + ","); } %>];
    
    new Chart(document.getElementById('dailySalesChart'), {
        type: 'line',
        data: {
            labels: dailyLabels,
            datasets: [{
                label: 'Daily Sales (RM)',
                data: dailyData,
                borderColor: '#ff9800',
                backgroundColor: 'rgba(255,152,0,0.1)',
                tension: 0.3,
                fill: true
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: true,
            plugins: {
                legend: { position: 'top' }
            },
            scales: {
                y: { beginAtZero: true, title: { display: true, text: 'Amount (RM)' } },
                x: { title: { display: true, text: 'Date (dd/mm)' } }
            }
        }
    });
    
    // Chart 3: Top 5 Products
    var productLabels = [<% for(String product : topProducts) { out.print("'" + product.replace("'", "\\'") + "',"); } %>];
    var productData = [<% for(Integer qty : topProductQuantities) { out.print(qty + ","); } %>];
    
    new Chart(document.getElementById('topProductsChart'), {
        type: 'bar',
        data: {
            labels: productLabels,
            datasets: [{
                label: 'Quantity Sold',
                data: productData,
                backgroundColor: '#6d4c41',
                borderRadius: 8
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: true,
            plugins: {
                legend: { position: 'top' }
            },
            scales: {
                y: { beginAtZero: true, title: { display: true, text: 'Quantity' } }
            }
        }
    });
    
    // Chart 4: Order Status Distribution
    var pendingCount = <%= pendingOrders %>;
    var processingCount = <%= processingOrders %>;
    var completedCount = <%= completedOrders %>;
    var rejectedCount = <%= rejectedOrders %>;
    
    if(pendingCount === 0 && processingCount === 0 && completedCount === 0 && rejectedCount === 0) {
        pendingCount = 1;
    }
    
    new Chart(document.getElementById('orderStatusChart'), {
        type: 'doughnut',
        data: {
            labels: ['Pending (' + pendingCount + ')', 'Processing (' + processingCount + ')', 'Completed (' + completedCount + ')', 'Rejected (' + rejectedCount + ')'],
            datasets: [{
                data: [pendingCount, processingCount, completedCount, rejectedCount],
                backgroundColor: ['#ff9800', '#2196f3', '#4caf50', '#f44336'],
                borderWidth: 0
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: true,
            plugins: {
                legend: { position: 'bottom' }
            }
        }
    });
</script>

<div class="footer">
    <p>&copy; 2026 DAS Coffee System - Serving the best beverages</p>
</div>

</body>
</html>