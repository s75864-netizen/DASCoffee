package model;

import java.io.Serializable;

public class Barista implements Serializable {
    private int id;
    private String username;
    private String password;
    private String shift;
    
    public Barista() {}
    
    public Barista(int id, String username, String shift) {
        this.id = id;
        this.username = username;
        this.shift = shift;
    }
    
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    
    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }
    
    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }
    
    public String getShift() { return shift; }
    public void setShift(String shift) { this.shift = shift; }
}