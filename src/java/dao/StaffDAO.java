package dao;

import model.Barista;
import model.Cashier;
import model.StoreManager;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class StaffDAO {
    
    // ========== BARISTA METHODS ==========
    
    public boolean validateBarista(String username, String password) throws SQLException {
        String sql = "SELECT * FROM barista WHERE username = ? AND password = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, username);
            pstmt.setString(2, password);
            ResultSet rs = pstmt.executeQuery();
            return rs.next();
        }
    }
    
    public Barista getBaristaByUsername(String username) throws SQLException {
        String sql = "SELECT userID, username, shift FROM barista WHERE username = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, username);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                Barista barista = new Barista();
                barista.setId(rs.getInt("userID"));
                barista.setUsername(rs.getString("username"));
                barista.setShift(rs.getString("shift"));
                return barista;
            }
        }
        return null;
    }
    
    public List<Barista> getAllBaristas() throws SQLException {
        List<Barista> baristas = new ArrayList<>();
        String sql = "SELECT userID, username, shift FROM barista ORDER BY userID";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                Barista barista = new Barista();
                barista.setId(rs.getInt("userID"));
                barista.setUsername(rs.getString("username"));
                barista.setShift(rs.getString("shift"));
                baristas.add(barista);
            }
        }
        return baristas;
    }
    
    public boolean addBarista(Barista barista) throws SQLException {
        String sql = "INSERT INTO barista (username, password, shift) VALUES (?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, barista.getUsername());
            pstmt.setString(2, barista.getPassword());
            pstmt.setString(3, barista.getShift());
            return pstmt.executeUpdate() > 0;
        }
    }
    
    public boolean updateBarista(Barista barista) throws SQLException {
        String sql = "UPDATE barista SET username = ?, shift = ? WHERE userID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, barista.getUsername());
            pstmt.setString(2, barista.getShift());
            pstmt.setInt(3, barista.getId());
            return pstmt.executeUpdate() > 0;
        }
    }
    
    public boolean deleteBarista(int userID) throws SQLException {
        String sql = "DELETE FROM barista WHERE userID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, userID);
            return pstmt.executeUpdate() > 0;
        }
    }
    
    // ========== CASHIER METHODS ==========
    
    public boolean validateCashier(String username, String password) throws SQLException {
        String sql = "SELECT * FROM cashier WHERE username = ? AND password = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, username);
            pstmt.setString(2, password);
            ResultSet rs = pstmt.executeQuery();
            return rs.next();
        }
    }
    
    public Cashier getCashierByUsername(String username) throws SQLException {
        String sql = "SELECT userID, username, shift, phoneNumber FROM cashier WHERE username = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, username);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                Cashier cashier = new Cashier();
                cashier.setId(rs.getInt("userID"));
                cashier.setUsername(rs.getString("username"));
                cashier.setShift(rs.getString("shift"));
                cashier.setPhoneNumber(rs.getString("phoneNumber"));
                return cashier;
            }
        }
        return null;
    }
    
    public List<Cashier> getAllCashiers() throws SQLException {
        List<Cashier> cashiers = new ArrayList<>();
        String sql = "SELECT userID, username, shift, phoneNumber FROM cashier ORDER BY userID";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                Cashier cashier = new Cashier();
                cashier.setId(rs.getInt("userID"));
                cashier.setUsername(rs.getString("username"));
                cashier.setShift(rs.getString("shift"));
                cashier.setPhoneNumber(rs.getString("phoneNumber"));
                cashiers.add(cashier);
            }
        }
        return cashiers;
    }
    
    public boolean addCashier(Cashier cashier) throws SQLException {
        String sql = "INSERT INTO cashier (username, password, shift, phoneNumber) VALUES (?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, cashier.getUsername());
            pstmt.setString(2, cashier.getPassword());
            pstmt.setString(3, cashier.getShift());
            pstmt.setString(4, cashier.getPhoneNumber());
            return pstmt.executeUpdate() > 0;
        }
    }
    
    public boolean updateCashier(Cashier cashier) throws SQLException {
        String sql = "UPDATE cashier SET username = ?, shift = ?, phoneNumber = ? WHERE userID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, cashier.getUsername());
            pstmt.setString(2, cashier.getShift());
            pstmt.setString(3, cashier.getPhoneNumber());
            pstmt.setInt(4, cashier.getId());
            return pstmt.executeUpdate() > 0;
        }
    }
    
    public boolean deleteCashier(int userID) throws SQLException {
        String sql = "DELETE FROM cashier WHERE userID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, userID);
            return pstmt.executeUpdate() > 0;
        }
    }
    
    // ========== STORE MANAGER METHODS ==========
    
    public boolean validateStoreManager(String username, String password) throws SQLException {
        String sql = "SELECT * FROM storeManager WHERE username = ? AND password = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, username);
            pstmt.setString(2, password);
            ResultSet rs = pstmt.executeQuery();
            return rs.next();
        }
    }
    
    public StoreManager getStoreManagerByUsername(String username) throws SQLException {
        String sql = "SELECT userID, username, email, phoneNumber FROM storeManager WHERE username = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, username);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                StoreManager manager = new StoreManager();
                manager.setId(rs.getInt("userID"));
                manager.setUsername(rs.getString("username"));
                manager.setEmail(rs.getString("email"));
                manager.setPhoneNumber(rs.getString("phoneNumber"));
                return manager;
            }
        }
        return null;
    }
}