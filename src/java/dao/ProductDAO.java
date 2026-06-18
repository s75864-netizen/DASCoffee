package dao;

import model.Product;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ProductDAO {
    
    public List<Product> getAllProducts() throws SQLException {
        List<Product> products = new ArrayList<>();
        String sql = "SELECT productID, productName, price, size, availability_status FROM product ORDER BY productName";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                Product product = new Product();
                product.setProductID(rs.getInt("productID"));
                product.setProductName(rs.getString("productName"));
                product.setPrice(rs.getDouble("price"));
                product.setSize(rs.getString("size"));
                product.setAvailabilityStatus(rs.getString("availability_status"));
                products.add(product);
            }
        }
        return products;
    }
    
    public List<Product> getAvailableProducts() throws SQLException {
        List<Product> products = new ArrayList<>();
        String sql = "SELECT productID, productName, price, size, availability_status FROM product WHERE availability_status = 'Available' ORDER BY productName";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                Product product = new Product();
                product.setProductID(rs.getInt("productID"));
                product.setProductName(rs.getString("productName"));
                product.setPrice(rs.getDouble("price"));
                product.setSize(rs.getString("size"));
                product.setAvailabilityStatus(rs.getString("availability_status"));
                products.add(product);
            }
        }
        return products;
    }
    
    public Product getProductById(int productID) throws SQLException {
        String sql = "SELECT productID, productName, price, size, availability_status FROM product WHERE productID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, productID);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                Product product = new Product();
                product.setProductID(rs.getInt("productID"));
                product.setProductName(rs.getString("productName"));
                product.setPrice(rs.getDouble("price"));
                product.setSize(rs.getString("size"));
                product.setAvailabilityStatus(rs.getString("availability_status"));
                return product;
            }
        }
        return null;
    }
    
    public boolean addProduct(Product product) throws SQLException {
        String sql = "INSERT INTO product (productName, price, size, availability_status) VALUES (?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, product.getProductName());
            pstmt.setDouble(2, product.getPrice());
            pstmt.setString(3, product.getSize());
            pstmt.setString(4, product.getAvailabilityStatus());
            return pstmt.executeUpdate() > 0;
        }
    }
    
    public boolean updateProduct(Product product) throws SQLException {
        String sql = "UPDATE product SET productName = ?, price = ?, size = ?, availability_status = ? WHERE productID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, product.getProductName());
            pstmt.setDouble(2, product.getPrice());
            pstmt.setString(3, product.getSize());
            pstmt.setString(4, product.getAvailabilityStatus());
            pstmt.setInt(5, product.getProductID());
            return pstmt.executeUpdate() > 0;
        }
    }
    
    public boolean deleteProduct(int productID) throws SQLException {
        String sql = "DELETE FROM product WHERE productID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, productID);
            return pstmt.executeUpdate() > 0;
        }
    }
}