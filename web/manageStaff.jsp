<%@ page import="java.sql.*" %>
<%
    if(session.getAttribute("username") == null || !"manager".equals(session.getAttribute("role"))) {
        response.sendRedirect("login.jsp");
        return;
    }
    String action = request.getParameter("action");
    String staffType = request.getParameter("staffType");
    String message = "";
    String messageType = "";
    if(action != null && staffType != null) {
        Connection conn = null;
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/dassystem", "root", "admin");
            if(action.equals("add")) {
                if(staffType.equals("barista")) {
                    PreparedStatement pstmt = conn.prepareStatement("INSERT INTO barista (username, password, shift) VALUES (?, ?, ?)");
                    pstmt.setString(1, request.getParameter("username"));
                    pstmt.setString(2, request.getParameter("password"));
                    pstmt.setString(3, request.getParameter("shift"));
                    pstmt.executeUpdate();
                    pstmt.close();
                } else {
                    PreparedStatement pstmt = conn.prepareStatement("INSERT INTO cashier (username, password, shift, phoneNumber) VALUES (?, ?, ?, ?)");
                    pstmt.setString(1, request.getParameter("username"));
                    pstmt.setString(2, request.getParameter("password"));
                    pstmt.setString(3, request.getParameter("shift"));
                    pstmt.setString(4, request.getParameter("phoneNumber"));
                    pstmt.executeUpdate();
                    pstmt.close();
                }
                message = staffType + " added successfully!";
                messageType = "success";
            } else if(action.equals("edit")) {
                if(staffType.equals("barista")) {
                    PreparedStatement pstmt = conn.prepareStatement("UPDATE barista SET username=?, shift=? WHERE userID=?");
                    pstmt.setString(1, request.getParameter("username"));
                    pstmt.setString(2, request.getParameter("shift"));
                    pstmt.setInt(3, Integer.parseInt(request.getParameter("userID")));
                    pstmt.executeUpdate();
                    pstmt.close();
                } else {
                    PreparedStatement pstmt = conn.prepareStatement("UPDATE cashier SET username=?, shift=?, phoneNumber=? WHERE userID=?");
                    pstmt.setString(1, request.getParameter("username"));
                    pstmt.setString(2, request.getParameter("shift"));
                    pstmt.setString(3, request.getParameter("phoneNumber"));
                    pstmt.setInt(4, Integer.parseInt(request.getParameter("userID")));
                    pstmt.executeUpdate();
                    pstmt.close();
                }
                message = staffType + " updated successfully!";
                messageType = "success";
            } else if(action.equals("delete")) {
                if(staffType.equals("barista")) {
                    PreparedStatement pstmt = conn.prepareStatement("DELETE FROM barista WHERE userID=?");
                    pstmt.setInt(1, Integer.parseInt(request.getParameter("userID")));
                    pstmt.executeUpdate();
                    pstmt.close();
                } else {
                    PreparedStatement pstmt = conn.prepareStatement("DELETE FROM cashier WHERE userID=?");
                    pstmt.setInt(1, Integer.parseInt(request.getParameter("userID")));
                    pstmt.executeUpdate();
                    pstmt.close();
                }
                message = staffType + " deleted successfully!";
                messageType = "success";
            }
            conn.close();
        } catch(Exception e) { message = "Error: " + e.getMessage(); messageType = "error"; }
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Manage Staff - Coffee Shop</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
<div class="header"><h1>Staff Management</h1><p>Manage Baristas and Cashiers</p></div>
<div class="container">
    <% if(!message.isEmpty()) { %><div class="message <%= messageType %>"><%= message %></div><% } %>
    <div class="tabs">
        <button class="tab-btn active" onclick="showTab('barista')">Baristas</button>
        <button class="tab-btn" onclick="showTab('cashier')">Cashiers</button>
        <a href="managerDashboard.jsp" style="margin-left: auto; background: #8d6e63; color: white; padding: 10px 20px; text-decoration: none; border-radius: 8px;">Back to Dashboard</a>
    </div>
    <div id="baristaTab" class="tab-content active">
        <button class="btn-add" onclick="openModal('barista', 'add')">+ Add New Barista</button>
        <table class="staff-table"><thead><tr><th>ID</th><th>Username</th><th>Shift</th><th>Actions</th></tr></thead><tbody>
        <%
            Connection conn = null;
            Statement stmt = null;
            ResultSet rs = null;
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/dassystem", "root", "admin");
                stmt = conn.createStatement();
                rs = stmt.executeQuery("SELECT userID, username, shift FROM barista ORDER BY userID");
                while(rs.next()) {
        %>
                    <tr>
                        <td><%= rs.getInt("userID") %></td>
                        <td><%= rs.getString("username") %></div></td>
                        <td><%= rs.getString("shift") %></div></td>
                        <td><button class="btn-edit" onclick='editStaff("barista", <%= rs.getInt("userID") %>, "<%= rs.getString("username") %>", "<%= rs.getString("shift") %>")'>Edit</button><button class="btn-delete" onclick='deleteStaff("barista", <%= rs.getInt("userID") %>)'>Delete</button></div>
                    </tr>
        <%
                }
            } catch(Exception e) { out.println("<tr><td colspan='4' style='color:red'>Error: " + e.getMessage() + "NonNull"); }
            finally { try { if(rs != null) rs.close(); if(stmt != null) stmt.close(); if(conn != null) conn.close(); } catch(Exception e) {} }
        %>
        </tbody></table>
    </div>
    <div id="cashierTab" class="tab-content">
        <button class="btn-add" onclick="openModal('cashier', 'add')">+ Add New Cashier</button>
        <table class="staff-table"><thead><tr><th>ID</th><th>Username</th><th>Shift</th><th>Phone Number</th><th>Actions</th></tr></thead><tbody>
        <%
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/dassystem", "root", "admin");
                stmt = conn.createStatement();
                rs = stmt.executeQuery("SELECT userID, username, shift, phoneNumber FROM cashier ORDER BY userID");
                while(rs.next()) {
        %>
                    <tr>
                        <td><%= rs.getInt("userID") %></div></td>
                        <td><%= rs.getString("username") %></div></td>
                        <td><%= rs.getString("shift") %></div></td>
                        <td><%= rs.getString("phoneNumber") != null ? rs.getString("phoneNumber") : "-" %></div></td>
                        <td><button class="btn-edit" onclick='editStaff("cashier", <%= rs.getInt("userID") %>, "<%= rs.getString("username") %>", "<%= rs.getString("shift") %>", "<%= rs.getString("phoneNumber") != null ? rs.getString("phoneNumber") : "" %>")'>Edit</button><button class="btn-delete" onclick='deleteStaff("cashier", <%= rs.getInt("userID") %>)'>Delete</button></div>
                    </tr>
        <%
                }
            } catch(Exception e) { out.println("</table><td colspan='5' style='color:red'>Error: " + e.getMessage() + "NonNull"); }
            finally { try { if(rs != null) rs.close(); if(stmt != null) stmt.close(); if(conn != null) conn.close(); } catch(Exception e) {} }
        %>
        </tbody></table>
    </div>
</div>
<div id="staffModal" class="modal">
    <div class="modal-content">
        <div class="modal-header"><h3 id="modalTitle">Add Staff</h3><span class="close" onclick="closeModal()">&times;</span></div>
        <form id="staffForm" method="post">
            <input type="hidden" id="actionType" name="action">
            <input type="hidden" id="staffType" name="staffType">
            <input type="hidden" id="userID" name="userID">
            <div class="form-group"><label>Username:</label><input type="text" id="username" name="username" required></div>
            <div class="form-group" id="passwordGroup"><label>Password:</label><input type="password" id="password" name="password"></div>
            <div class="form-group"><label>Shift:</label><select id="shift" name="shift"><option value="Morning">Morning (8AM - 4PM)</option><option value="Evening">Evening (4PM - 12AM)</option><option value="Night">Night (12AM - 8AM)</option></select></div>
            <div class="form-group" id="phoneGroup" style="display:none;"><label>Phone Number:</label><input type="text" id="phoneNumber" name="phoneNumber"></div>
            <button type="submit" class="btn-submit">Save Staff</button>
        </form>
    </div>
</div>
<script>
    let currentStaffType = '';
    function showTab(tab) {
        document.querySelectorAll('.tab-btn').forEach(btn => btn.classList.remove('active'));
        event.target.classList.add('active');
        document.getElementById('baristaTab').classList.remove('active');
        document.getElementById('cashierTab').classList.remove('active');
        if(tab === 'barista') document.getElementById('baristaTab').classList.add('active');
        else document.getElementById('cashierTab').classList.add('active');
    }
    function openModal(type, action, id = '', name = '', shift = '', phone = '') {
        currentStaffType = type;
        document.getElementById('staffType').value = type;
        document.getElementById('actionType').value = action;
        if(action === 'add') {
            document.getElementById('modalTitle').innerHTML = 'Add New ' + (type === 'barista' ? 'Barista' : 'Cashier');
            document.getElementById('username').value = '';
            document.getElementById('password').value = '';
            document.getElementById('shift').value = 'Morning';
            document.getElementById('phoneNumber').value = '';
            document.getElementById('userID').value = '';
            document.getElementById('passwordGroup').style.display = 'block';
        } else {
            document.getElementById('modalTitle').innerHTML = 'Edit ' + (type === 'barista' ? 'Barista' : 'Cashier');
            document.getElementById('username').value = name;
            document.getElementById('shift').value = shift;
            document.getElementById('userID').value = id;
            document.getElementById('password').value = '';
            document.getElementById('passwordGroup').style.display = 'block';
            if(type === 'cashier') document.getElementById('phoneNumber').value = phone;
        }
        if(type === 'cashier') document.getElementById('phoneGroup').style.display = 'block';
        else document.getElementById('phoneGroup').style.display = 'none';
        document.getElementById('staffModal').style.display = 'block';
    }
    function editStaff(type, id, name, shift, phone = '') { openModal(type, 'edit', id, name, shift, phone); }
    function deleteStaff(type, id) { if(confirm('Delete this ' + type + '?')) window.location.href = 'manageStaff.jsp?action=delete&staffType=' + type + '&userID=' + id; }
    function closeModal() { document.getElementById('staffModal').style.display = 'none'; }
    window.onclick = function(event) { if(event.target == document.getElementById('staffModal')) closeModal(); }
</script>
<div class="footer"><p>&copy; 2026 DAS Coffee System - Serving the best beverages</p></div>
</body>
</html>