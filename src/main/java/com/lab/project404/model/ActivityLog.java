package com.lab.project404.model;

import java.util.Date;

public class ActivityLog {
    private Long id;
    private String username;
    private String action;
    private String eventName;
    private String details;
    private Date timestamp;

    // Constructors
    public ActivityLog() {}

    public ActivityLog(Long id, String username, String action, String eventName, 
                      String details, Date timestamp) {
        this.id = id;
        this.username = username;
        this.action = action;
        this.eventName = eventName;
        this.details = details;
        this.timestamp = timestamp;
    }

    // Getters and Setters
    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getAction() {
        return action;
    }

    public void setAction(String action) {
        this.action = action;
    }

    public String getEventName() {
        return eventName;
    }

    public void setEventName(String eventName) {
        this.eventName = eventName;
    }

    public String getDetails() {
        return details;
    }

    public void setDetails(String details) {
        this.details = details;
    }

    public Date getTimestamp() {
        return timestamp;
    }

    public void setTimestamp(Date timestamp) {
        this.timestamp = timestamp;
    }
}
