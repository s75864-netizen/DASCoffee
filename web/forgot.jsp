<!DOCTYPE html>
<html>
<head>
    <title>Forgot Password - Coffee Shop</title>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
<div class="forgot-wrapper">
    <div class="forgot-card">
        <div class="forgot-header">
            <div class="coffee-icon"></div>
            <h2>Forgot Password</h2>
            <p>Reset your account password</p>
        </div>
        <form action="ForgotServlet" method="post">
            <div class="input-group">
                <input type="text" name="username" placeholder="Enter your username" required>
            </div>
            <button type="submit" class="btn-reset">Send Reset Link</button>
        </form>
        <%
            String message = (String) request.getAttribute("message");
            String messageType = (String) request.getAttribute("messageType");
            if (message != null && !message.isEmpty()) {
        %>
            <div class="message <%= messageType %>"><%= message %></div>
        <%
            }
        %>
        <div class="back-link">
            <a href="login.jsp">Back to Login</a>
        </div>
    </div>
</div>
</body>
</html>