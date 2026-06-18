package dao;

import model.Payment;
import java.sql.*;

public class PaymentDAO {
    
    public boolean createPayment(Payment payment) throws SQLException {
        String sql = "INSERT INTO payment (orderID, userID, paymentType, paymentStatus, paymentDate, paymentAmount) " +
                    "VALUES (?, ?, ?, ?, CURDATE(), ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, payment.getOrderID());
            pstmt.setInt(2, payment.getUserID());
            pstmt.setString(3, payment.getPaymentType());
            pstmt.setString(4, payment.getPaymentStatus());
            pstmt.setDouble(5, payment.getPaymentAmount());
            int result = pstmt.executeUpdate();
            System.out.println("Payment created - OrderID: " + payment.getOrderID() + 
                               ", Type: " + payment.getPaymentType() + 
                               ", Status: " + payment.getPaymentStatus() +
                               ", Rows affected: " + result);
            return result > 0;
        }
    }
    
    public boolean updatePaymentStatus(int orderID, String status) throws SQLException {
        String sql = "UPDATE payment SET paymentStatus = ? WHERE orderID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, status);
            pstmt.setInt(2, orderID);
            int updated = pstmt.executeUpdate();
            System.out.println("Payment status updated - OrderID: " + orderID + ", Status: " + status + ", Rows: " + updated);
            return updated > 0;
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
    
    public Payment getPaymentByOrderID(int orderID) throws SQLException {
        String sql = "SELECT * FROM payment WHERE orderID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, orderID);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                Payment payment = new Payment();
                payment.setPaymentID(rs.getInt("paymentID"));
                payment.setOrderID(rs.getInt("orderID"));
                payment.setUserID(rs.getInt("userID"));
                payment.setPaymentType(rs.getString("paymentType"));
                payment.setPaymentStatus(rs.getString("paymentStatus"));
                payment.setPaymentDate(rs.getString("paymentDate"));
                payment.setPaymentAmount(rs.getDouble("paymentAmount"));
                return payment;
            }
        }
        return null;
    }
}