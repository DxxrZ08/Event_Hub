-- Create admin dashboard statistics table
CREATE TABLE IF NOT EXISTS event_statistics (
    id INT PRIMARY KEY AUTO_INCREMENT,
    event_id INT NOT NULL,
    total_registrations INT DEFAULT 0,
    early_bird_registrations INT DEFAULT 0,
    registration_rate DECIMAL(5,2) DEFAULT 0.00,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE CASCADE
);

-- Create event logs for activity tracking
CREATE TABLE IF NOT EXISTS event_logs (
    id INT PRIMARY KEY AUTO_INCREMENT,
    event_id INT,
    user_id INT,
    action_type ENUM('CREATE', 'UPDATE', 'DELETE', 'REGISTER', 'CANCEL') NOT NULL,
    action_details TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE SET NULL,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
);

-- Create admin settings table
CREATE TABLE IF NOT EXISTS admin_settings (
    id INT PRIMARY KEY AUTO_INCREMENT,
    setting_key VARCHAR(50) NOT NULL UNIQUE,
    setting_value TEXT,
    setting_type VARCHAR(20) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Insert default admin settings
INSERT INTO admin_settings (setting_key, setting_value, setting_type) VALUES
('default_early_bird_limit', '10', 'number'),
('registration_close_hours', '24', 'number'),
('enable_waitlist', 'true', 'boolean'),
('max_registrations_per_user', '5', 'number');