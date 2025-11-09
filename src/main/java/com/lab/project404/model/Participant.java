package com.lab.project404.model;

import java.sql.Timestamp;

public class Participant {
    private int id;
    private String name;
    private String email;
    private String contact;
    private Timestamp createdAt;

    // Default constructor
    public Participant() {}

    // Constructor with fields
    public Participant(String name, String email, String contact) {
        this.name = name;
        this.email = email;
        this.contact = contact;
    }

    // Getters and Setters
    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getContact() {
        return contact;
    }

    public void setContact(String contact) {
        this.contact = contact;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }
}