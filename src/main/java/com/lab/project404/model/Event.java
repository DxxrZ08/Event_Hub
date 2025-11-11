package com.lab.project404.model;

import java.sql.Date;
import java.sql.Timestamp;

public class Event {
    private int id;
    private String name;
    private Date date;
    private String venue;
    private int capacity;
    private String description;
    private String category;
    private boolean featured;
    private int earlyBirdLimit;
    private Timestamp registrationDeadline;
    private Timestamp createdAt;
    private Timestamp updatedAt;
    private int registeredParticipants;  // For tracking current registrations

    // Default constructor
    public Event() {}

    // Constructor with fields
    public Event(String name, Date date, String venue, int capacity, String description, String category) {
        this.name = name;
        this.date = date;
        this.venue = venue;
        this.capacity = capacity;
        this.description = description;
        this.category = category;
        this.earlyBirdLimit = 10; // Default value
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

    public Date getDate() {
        return date;
    }

    public void setDate(Date date) {
        this.date = date;
    }

    public String getVenue() {
        return venue;
    }

    public void setVenue(String venue) {
        this.venue = venue;
    }

    public int getCapacity() {
        return capacity;
    }

    public void setCapacity(int capacity) {
        this.capacity = capacity;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }

    public Timestamp getUpdatedAt() {
        return updatedAt;
    }

    public void setUpdatedAt(Timestamp updatedAt) {
        this.updatedAt = updatedAt;
    }

    public String getCategory() {
        return category;
    }

    public void setCategory(String category) {
        this.category = category;
    }

    public boolean isFeatured() {
        return featured;
    }

    public void setFeatured(boolean featured) {
        this.featured = featured;
    }

    public int getEarlyBirdLimit() {
        return earlyBirdLimit;
    }

    public void setEarlyBirdLimit(int earlyBirdLimit) {
        this.earlyBirdLimit = earlyBirdLimit;
    }

    public Timestamp getRegistrationDeadline() {
        return registrationDeadline;
    }

    public void setRegistrationDeadline(Timestamp registrationDeadline) {
        this.registrationDeadline = registrationDeadline;
    }

    public int getRegisteredParticipants() {
        return registeredParticipants;
    }

    public void setRegisteredParticipants(int registeredParticipants) {
        this.registeredParticipants = registeredParticipants;
    }

    // Utility methods
    public boolean isFull() {
        return registeredParticipants >= capacity;
    }

    public int getRemainingSeats() {
        return capacity - registeredParticipants;
    }

    public double getCapacityPercentage() {
        return (double) registeredParticipants / capacity * 100;
    }

    public boolean isRegistrationOpen() {
        if (registrationDeadline == null) {
            return true;
        }
        return System.currentTimeMillis() <= registrationDeadline.getTime();
    }
}