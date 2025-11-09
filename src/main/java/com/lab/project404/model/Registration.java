package com.lab.project404.model;

import java.sql.Timestamp;

public class Registration {
    private int id;
    private int eventId;
    private int participantId;
    private Timestamp registrationDate;
    private Event event;  // For storing event details
    private Participant participant;  // For storing participant details

    // Default constructor
    public Registration() {}

    // Constructor with fields
    public Registration(int eventId, int participantId) {
        this.eventId = eventId;
        this.participantId = participantId;
    }

    // Getters and Setters
    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getEventId() {
        return eventId;
    }

    public void setEventId(int eventId) {
        this.eventId = eventId;
    }

    public int getParticipantId() {
        return participantId;
    }

    public void setParticipantId(int participantId) {
        this.participantId = participantId;
    }

    public Timestamp getRegistrationDate() {
        return registrationDate;
    }

    public void setRegistrationDate(Timestamp registrationDate) {
        this.registrationDate = registrationDate;
    }

    public Event getEvent() {
        return event;
    }

    public void setEvent(Event event) {
        this.event = event;
    }

    public Participant getParticipant() {
        return participant;
    }

    public void setParticipant(Participant participant) {
        this.participant = participant;
    }
}