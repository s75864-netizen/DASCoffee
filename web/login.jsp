<!DOCTYPE html>
<html>
<head>
    <title>Login - Coffee Shop System</title>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
<div class="login-wrapper">
    <div class="login-card">
        <div class="login-header">
            <div class="coffee-icon"></div>
            <h2>Coffee Shop System</h2>
            <p>Login to your account</p>
        </div>
        
        <form action="LoginServlet" method="post">
            <div class="input-group">
                <input type="text" name="username" placeholder="Username" required>
            </div>
            
            <div class="input-group">
                <input type="password" name="password" placeholder="Password" required>
            </div>
            
            <div class="forgot-link">
                <a href="forgot.jsp">Forgot Password?</a>
            </div>
            
            <button type="submit" class="btn-login">Login</button>
        </form>
        
        <% if(request.getParameter("success") != null) { %>
            <div class="message success"><%= request.getParameter("success") %></div>
        <% } %>
        
        <% if(request.getAttribute("error") != null) { %>
            <div class="message error"><%= request.getAttribute("error") %></div>
        <% } %>
        
        <div class="register-link">
            <a href="register.jsp">New Customer? Register here</a>
        </div>
    </div>
</div>
</body>
</html>