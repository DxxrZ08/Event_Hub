-- Add category column to events table
ALTER TABLE events ADD COLUMN category VARCHAR(50) NOT NULL DEFAULT 'Workshop';
ALTER TABLE events ADD COLUMN featured BOOLEAN DEFAULT false;
ALTER TABLE events ADD COLUMN early_bird_limit INT DEFAULT 10;
ALTER TABLE events ADD COLUMN registration_deadline DATETIME;

-- Create event categories lookup table
CREATE TABLE IF NOT EXISTS event_categories (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert default categories
INSERT INTO event_categories (name, description) VALUES
('Workshop', 'Hands-on learning sessions'),
('Seminar', 'Knowledge sharing and discussions'),
('Conference', 'Large-scale professional events'),
('Training', 'Skill development programs'),
('Webinar', 'Online virtual events');

-- Add early bird tracking to registrations
ALTER TABLE registrations ADD COLUMN is_early_bird BOOLEAN DEFAULT false;
ALTER TABLE registrations ADD COLUMN registration_number INT;

-- Create user roles and authentication tables
CREATE TABLE IF NOT EXISTS user_roles (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(20) NOT NULL UNIQUE
);

INSERT INTO user_roles (name) VALUES ('ADMIN'), ('PARTICIPANT');

CREATE TABLE IF NOT EXISTS users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role_id INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (role_id) REFERENCES user_roles(id)
);