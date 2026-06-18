package dao;

import model.Order;
import model.OrderItem;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class OrderDAO {
    
    public int createOrder(int userID) throws SQLException {
        String sql = "INSERT INTO orders (userID, orderDate, orderStatus, orderTime) VALUES (?, CURDATE(), 'Pending', CURTIME())";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            pstmt.setInt(1, userID);
            pstmt.executeUpdate();
            ResultSet rs = pstmt.getGeneratedKeys();
            if (rs.next()) {
                return rs.getInt(1);
            }
        }
        return 0;
    }
    
    public boolean addOrderItem(int orderID, int productID, int quantity, double subtotal) throws SQLException {
    String sql = "INSERT INTO orderItem (orderID, productID, quantity, subtotal) VALUES (?, ?, ?, ?)";
    try (Connection conn = DBConnection.getConnection();
         PreparedStatement pstmt = conn.prepareStatement(sql)) {
        pstmt.setInt(1, orderID);
        pstmt.setInt(2, productID);
        pstmt.setInt(3, quantity);
        pstmt.setDouble(4, subtotal);
        System.out.println("Insert orderItem - OrderID: " + orderID + ", ProductID: " + productID + ", Qty: " + quantity + ", Subtotal: " + subtotal);
        return pstmt.executeUpdate() > 0;
    }
}
    
    public boolean updateOrderStatus(int orderID, String status) throws SQLException {
        String sql = "UPDATE orders SET orderStatus = ? WHERE orderID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, status);
            pstmt.setInt(2, orderID);
            return pstmt.executeUpdate() > 0;
        }
    }
    
    public Order getOrderById(int orderID) throws SQLException {
    String sql = "SELECT o.orderID, o.orderDate, o.orderTime, o.orderStatus, o.userID, " +
                "c.username as customerName, " +
                "COALESCE((SELECT SUM(subtotal) FROM orderItem WHERE orderID = o.orderID), 0) as total " +
                "FROM orders o " +
                "JOIN customer c ON o.userID = c.userID " +
                "WHERE o.orderID = ?";
    try (Connection conn = DBConnection.getConnection();
         PreparedStatement pstmt = conn.prepareStatement(sql)) {
        pstmt.setInt(1, orderID);
        ResultSet rs = pstmt.executeQuery();
        if (rs.next()) {
            Order order = new Order();
            order.setOrderID(rs.getInt("orderID"));
            order.setUserID(rs.getInt("userID"));
            order.setOrderDate(rs.getString("orderDate"));
            order.setOrderTime(rs.getString("orderTime"));
            order.setOrderStatus(rs.getString("orderStatus"));
            order.setCustomerName(rs.getString("customerName"));
            order.setTotal(rs.getDouble("total"));
            return order;
        }
    }
    return null;
}
    
    public List<OrderItem> getOrderItems(int orderID) throws SQLException {
        List<OrderItem> items = new ArrayList<>();
        String sql = "SELECT oi.orderItemID, oi.orderID, oi.productID, oi.quantity, oi.subtotal, " +
                    "p.productName, p.price " +
                    "FROM orderItem oi JOIN product p ON oi.productID = p.productID " +
                    "WHERE oi.orderID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, orderID);
            ResultSet rs = pstmt.executeQuery();
            while (rs.next()) {
                OrderItem item = new OrderItem();
                item.setOrderItemID(rs.getInt("orderItemID"));
                item.setOrderID(rs.getInt("orderID"));
                item.setProductID(rs.getInt("productID"));
                item.setQuantity(rs.getInt("quantity"));
                item.setSubtotal(rs.getDouble("subtotal"));
                item.setProductName(rs.getString("productName"));
                item.setProductPrice(rs.getDouble("price"));
                items.add(item);
            }
        }
        return items;
    }
    
    public List<Order> getOrdersByUserID(int userID) throws SQLException {
        List<Order> orders = new ArrayList<>();
        String sql = "SELECT o.orderID, o.orderDate, o.orderTime, o.orderStatus, " +
                    "COALESCE(SUM(oi.subtotal), 0) as total " +
                    "FROM orders o " +
                    "LEFT JOIN orderItem oi ON o.orderID = oi.orderID " +
                    "WHERE o.userID = ? " +
                    "GROUP BY o.orderID ORDER BY o.orderID DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, userID);
            ResultSet rs = pstmt.executeQuery();
            while (rs.next()) {
                Order order = new Order();
                order.setOrderID(rs.getInt("orderID"));
                order.setOrderDate(rs.getString("orderDate"));
                order.setOrderTime(rs.getString("orderTime"));
                order.setOrderStatus(rs.getString("orderStatus"));
                order.setTotal(rs.getDouble("total"));
                orders.add(order);
            }
        }
        return orders;
    }
    
    public List<Order> getOrdersByStatus(String status) throws SQLException {
        List<Order> orders = new ArrayList<>();
        String sql = "SELECT o.orderID, o.orderDate, o.orderTime, o.orderStatus, o.userID, " +
                    "c.username as customerName, COALESCE(SUM(oi.subtotal), 0) as total " +
                    "FROM orders o " +
                    "JOIN customer c ON o.userID = c.userID " +
                    "LEFT JOIN orderItem oi ON o.orderID = oi.orderID " +
                    "WHERE o.orderStatus = ? " +
                    "GROUP BY o.orderID ORDER BY o.orderID DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, status);
            ResultSet rs = pstmt.executeQuery();
            while (rs.next()) {
                Order order = new Order();
                order.setOrderID(rs.getInt("orderID"));
                order.setOrderDate(rs.getString("orderDate"));
                order.setOrderTime(rs.getString("orderTime"));
                order.setOrderStatus(rs.getString("orderStatus"));
                order.setCustomerName(rs.getString("customerName"));
                order.setTotal(rs.getDouble("total"));
                orders.add(order);
            }
        }
        return orders;
    }
    
    public int getOrderCountByUserAndStatus(int userID, String status) throws SQLException {
        String sql = "SELECT COUNT(*) as count FROM orders WHERE userID = ? AND orderStatus = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, userID);
            pstmt.setString(2, status);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt("count");
            }
        }
        return 0;
    }
    
    public int getTotalOrderCountByUser(int userID) throws SQLException {
        String sql = "SELECT COUNT(*) as count FROM orders WHERE userID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, userID);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt("count");
            }
        }
        return 0;
    }
    
    // Add this method to OrderDAO.java

public double getOrderTotal(int orderID) throws SQLException {
    String sql = "SELECT COALESCE(SUM(subtotal), 0) as total FROM orderItem WHERE orderID = ?";
    try (Connection conn = DBConnection.getConnection();
         PreparedStatement pstmt = conn.prepareStatement(sql)) {
        pstmt.setInt(1, orderID);
        ResultSet rs = pstmt.executeQuery();
        if (rs.next()) {
            return rs.getDouble("total");
        }
    }
    return 0;
}
// Add these methods to OrderDAO.java

public int createOrderWithStatus(int userID, String status) throws SQLException {
    String sql = "INSERT INTO orders (userID, orderDate, orderStatus, orderTime) VALUES (?, CURDATE(), ?, CURTIME())";
    try (Connection conn = DBConnection.getConnection();
         PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
        pstmt.setInt(1, userID);
        pstmt.setString(2, status);
        pstmt.executeUpdate();
        ResultSet rs = pstmt.getGeneratedKeys();
        if (rs.next()) {
            return rs.getInt(1);
        }
    }
    return 0;
}

public boolean createPendingPayment(int orderID, int userID, double amount) throws SQLException {
    String sql = "INSERT INTO payment (orderID, userID, paymentType, paymentStatus, paymentDate, paymentAmount) " +
                "VALUES (?, ?, NULL, 'Pending', CURDATE(), ?)";
    try (Connection conn = DBConnection.getConnection();
         PreparedStatement pstmt = conn.prepareStatement(sql)) {
        pstmt.setInt(1, orderID);
        pstmt.setInt(2, userID);
        pstmt.setDouble(3, amount);
        return pstmt.executeUpdate() > 0;
    }
}

public boolean updatePaymentType(int orderID, String paymentType) throws SQLException {
    String sql = "UPDATE payment SET paymentType = ? WHERE orderID = ?";
    try (Connection conn = DBConnection.getConnection();
         PreparedStatement pstmt = conn.prepareStatement(sql)) {
        pstmt.setString(1, paymentType);
        pstmt.setInt(2, orderID);
        return pstmt.executeUpdate() > 0;
    }
}
}