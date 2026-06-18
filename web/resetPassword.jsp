<%@ page import="java.sql.*" %>
<%
    String token = request.getParameter("token");
    String userIDParam = request.getParameter("userID");
    String message = "";
    String messageType = "error";
    boolean isValidToken = false;
    String username = "";
    int userID = 0;
    
    if (token != null && userIDParam != null && !token.isEmpty() && !userIDParam.isEmpty()) {
        try {
            userID = Integer.parseInt(userIDParam);
            Connection conn = null;
            PreparedStatement pstmt = null;
            ResultSet rs = null;
            
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/dassystem", "root", "admin");
                
                String sql = "SELECT pr.*, c.username FROM password_resets pr " +
                            "JOIN customer c ON pr.userID = c.userID " +
                            "WHERE pr.userID = ? AND pr.token = ? AND pr.expiry_time > NOW()";
                pstmt = conn.prepareStatement(sql);
                pstmt.setInt(1, userID);
                pstmt.setString(2, token);
                rs = pstmt.executeQuery();
                
                if (rs.next()) {
                    isValidToken = true;
                    username = rs.getString("username");
                    message = "Please enter your new password below for user: " + username;
                    messageType = "success";
                } else {
                    message = "Invalid or expired reset link. Please request a new password reset.";
                    messageType = "error";
                }
                
            } catch (Exception e) {
                e.printStackTrace();
                message = "Database error occurred: " + e.getMessage();
                messageType = "error";
            } finally {
                try { if(rs != null) rs.close(); if(pstmt != null) pstmt.close(); if(conn != null) conn.close(); } catch(Exception e) {}
            }
        } catch (NumberFormatException e) {
            message = "Invalid user ID format.";
            messageType = "error";
        }
    } else {
        message = "Invalid reset link. Please request a new password reset.";
        messageType = "error";
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Reset Password - Coffee Shop</title>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="stylesheet" href="css/style.css">
    <style>
        .reset-container {
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            background: linear-gradient(135deg, #3e2723, #4e342e);
            padding: 20px;
        }
        
        .reset-card {
            background: #efebe9;
            border-radius: 28px;
            padding: 40px;
            width: 100%;
            max-width: 450px;
            box-shadow: 0 25px 45px rgba(0,0,0,0.3);
        }
        
        .reset-header {
            text-align: center;
            margin-bottom: 30px;
        }
        
        .reset-header h2 {
            color: #4e342e;
            font-size: 28px;
            margin-bottom: 8px;
        }
        
        .reset-header p {
            color: #8d6e63;
            font-size: 14px;
        }
        
        .coffee-icon {
            font-size: 48px;
            margin-bottom: 10px;
        }
        
        .form-group {
            margin-bottom: 20px;
        }
        
        .form-group label {
            display: block;
            margin-bottom: 8px;
            color: #4e342e;
            font-weight: 700;
            font-size: 14px;
        }
        
        .form-group input {
            width: 100%;
            padding: 12px 15px;
            border: 1px solid #d7ccc8;
            border-radius: 12px;
            font-size: 14px;
            background: white;
            transition: 0.3s;
        }
        
        .form-group input:focus {
            outline: none;
            border-color: #6d4c41;
            box-shadow: 0 0 0 3px rgba(109,76,65,0.2);
        }
        
        .password-requirements {
            font-size: 11px;
            color: #8d6e63;
            margin-top: 5px;
        }
        
        .btn-update {
            width: 100%;
            background: #6d4c41;
            color: white;
            border: none;
            padding: 14px;
            border-radius: 40px;
            font-size: 16px;
            font-weight: 700;
            cursor: pointer;
            transition: 0.2s;
            margin-top: 10px;
        }
        
        .btn-update:hover {
            background: #5d4037;
        }
        
        .message {
            padding: 12px;
            border-radius: 12px;
            margin-bottom: 20px;
            font-size: 14px;
        }
        
        .message.success {
            background: #d4edda;
            color: #155724;
            border-left: 4px solid #4caf50;
        }
        
        .message.error {
            background: #f8d7da;
            color: #721c24;
            border-left: 4px solid #f44336;
        }
        
        .back-link {
            text-align: center;
            margin-top: 20px;
            padding-top: 20px;
            border-top: 1px solid #d7ccc8;
        }
        
        .back-link a {
            color: #6d4c41;
            text-decoration: none;
            font-weight: 600;
        }
        
        .back-link a:hover {
            text-decoration: underline;
        }
        
        .user-info {
            background: #d7ccc8;
            padding: 12px;
            border-radius: 12px;
            text-align: center;
            margin-bottom: 20px;
        }
        
        .user-info p {
            margin: 0;
            color: #4e342e;
            font-weight: 500;
        }
    </style>
</head>
<body>

<div class="reset-container">
    <div class="reset-card">
        <div class="reset-header">
            <div class="coffee-icon"></div>
            <h2>Reset Password</h2>
            <p>Create a new password for your account</p>
        </div>
        
        <div class="message <%= messageType %>">
            <%= message %>
        </div>
        
        <% if (isValidToken) { %>
            <div class="user-info">
                <p> Resetting password for: <strong><%= username %></strong></p>
            </div>
            
            <form action="UpdatePasswordServlet" method="post" onsubmit="return validateForm()">
                <input type="hidden" name="userID" value="<%= userID %>">
                <input type="hidden" name="token" value="<%= token %>">
                
                <div class="form-group">
                    <label>New Password</label>
                    <input type="password" name="newPassword" id="newPassword" placeholder="Enter new password" required>
                    <div class="password-requirements"> Password must be 6-8 characters</div>
                </div>
                
                <div class="form-group">
                    <label>Confirm New Password</label>
                    <input type="password" name="confirmPassword" id="confirmPassword" placeholder="Confirm your new password" required>
                </div>
                
                <button type="submit" class="btn-update">Update Password</button>
            </form>
        <% } %>
        
        <div class="back-link">
            <a href="login.jsp"> Back to Login</a>
        </div>
    </div>
</div>

<script>
    function validateForm() {
        var newPass = document.getElementById('newPassword').value;
        var confirmPass = document.getElementById('confirmPassword').value;
        
        if(newPass.length < 6 || newPass.length > 8) {
            alert('Password must be between 6 to 8 characters long!');
            return false;
        }
        
        if(newPass !== confirmPass) {
            alert('New password and confirm password do not match!');
            return false;
        }
        
        return true;
    }
</script>

</body>
</html>