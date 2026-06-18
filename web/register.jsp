<!DOCTYPE html>
<html>
<head>
    <title>Register - Coffee Shop System</title>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
<div class="register-wrapper">
    <div class="register-card">
        <div class="register-header">
            <div class="coffee-icon"></div>
            <h2>Create Account</h2>
            <p>Join us for the best coffee experience</p>
        </div>
        <form action="RegisterServlet" method="post">
            <div class="input-group">
                <input type="text" name="username" placeholder="Username" required>
            </div>
            <div class="input-group">
                <input type="password" name="password" placeholder="Password" required>
            </div>
            <div class="input-group">
                <input type="email" name="email" placeholder="Email Address" required>
            </div>
            <div class="input-group">
                <input type="text" name="phoneNumber" placeholder="Phone Number" required>
            </div>
            <button type="submit" class="btn-register">Register</button>
        </form>
        <% if(request.getParameter("error") != null) { %>
            <div class="message error"><%= request.getParameter("error") %></div>
        <% } %>
        <div class="login-link">
            <a href="login.jsp">Already have an account? Login here</a>
        </div>
    </div>
</div>
</body>
</html>