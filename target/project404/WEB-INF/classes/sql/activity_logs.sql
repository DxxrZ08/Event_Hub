-- Activity Logs Table
CREATE TABLE IF NOT EXISTS activity_logs (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(100) NOT NULL,
    action VARCHAR(50) NOT NULL,
    event_name VARCHAR(255),
    details TEXT,
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create indexes for better query performance (if they don't exist)
DROP INDEX IF EXISTS idx_activity_logs_timestamp ON activity_logs;
DROP INDEX IF EXISTS idx_activity_logs_username ON activity_logs;
DROP INDEX IF EXISTS idx_activity_logs_action ON activity_logs;

CREATE INDEX idx_activity_logs_timestamp ON activity_logs(timestamp);
CREATE INDEX idx_activity_logs_username ON activity_logs(username);
CREATE INDEX idx_activity_logs_action ON activity_logs(action);

-- Sample data for testing
INSERT INTO activity_logs (username, action, event_name, details) VALUES
('admin', 'CREATE', 'Summer Festival', 'Created new event: Summer Festival'),
('john.doe', 'REGISTER', 'Summer Festival', 'Registered for event'),
('admin', 'UPDATE', 'Summer Festival', 'Updated event capacity from 100 to 150'),
('jane.smith', 'CANCEL', 'Summer Festival', 'Cancelled registration'),
('admin', 'DELETE', 'Winter Workshop', 'Deleted event: Winter Workshop');