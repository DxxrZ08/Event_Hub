-- Create database
CREATE DATABASE IF NOT EXISTS event_registration;
USE event_registration;

-- Create events table
CREATE TABLE IF NOT EXISTS events (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(255) NOT NULL,
    date DATE NOT NULL,
    venue VARCHAR(255) NOT NULL,
    capacity INT NOT NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Create participants table
CREATE TABLE IF NOT EXISTS participants (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL,
    contact VARCHAR(20) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create registrations table (junction table for many-to-many relationship)
CREATE TABLE IF NOT EXISTS registrations (
    id INT PRIMARY KEY AUTO_INCREMENT,
    event_id INT NOT NULL,
    participant_id INT NOT NULL,
    registration_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE CASCADE,
    FOREIGN KEY (participant_id) REFERENCES participants(id) ON DELETE CASCADE,
    UNIQUE KEY unique_registration (event_id, participant_id)
);

-- Sample data for events
INSERT INTO events (name, date, venue, capacity, description) VALUES
('Java Conference 2025', '2025-12-01', 'Tech Hub Conference Center', 200, 'Annual Java developers conference featuring the latest in Java technology'),
('Web Development Workshop', '2025-12-15', 'Innovation Center', 50, 'Hands-on workshop covering modern web development techniques'),
('Tech Career Fair', '2025-12-30', 'City Convention Center', 500, 'Connect with leading tech companies and explore career opportunities');

-- Create admin user table (for optional admin login feature)
CREATE TABLE IF NOT EXISTS admin_users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert default admin user (username: admin, password: admin123)
-- Note: In production, use proper password hashing
INSERT INTO admin_users (username, password) VALUES ('admin', 'admin123');