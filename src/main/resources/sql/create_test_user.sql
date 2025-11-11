-- Inserts a test/admin user for local testing.
-- WARNING: Run this only on local/dev DB. Do NOT run on production.
-- This file attempts to insert users compatible with multiple possible schemas used
-- in this project (admin_users, users table with password column, and users table
-- with password_hash). It checks and inserts where possible.

-- 1) Insert into admin_users (used by earlier schema)
INSERT INTO admin_users (username, password)
SELECT 'testadmin', 'testpass'
WHERE NOT EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema=DATABASE() AND table_name='admin_users');

-- If admin_users exists, insert testadmin (skip if exists)
INSERT INTO admin_users (username, password)
SELECT 'testadmin', 'testpass'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM admin_users WHERE username = 'testadmin');

-- 2) Insert into users table if it has a plain password column
-- This will only run if the column 'password' exists in the 'users' table.
SET @has_plain_password := (SELECT COUNT(*) FROM information_schema.columns
    WHERE table_schema=DATABASE() AND table_name='users' AND column_name='password');

PREPARE stmt_plain FROM "INSERT INTO users (username, email, password, role_id) VALUES ('testadmin','testadmin@example.com','testpass',1)";
IF @has_plain_password > 0 THEN
    IF NOT EXISTS (SELECT 1 FROM users WHERE username='testadmin') THEN
        EXECUTE stmt_plain;
    END IF;
END IF;
DEALLOCATE PREPARE stmt_plain;

-- 3) Insert into users table with password_hash column (if present). We'll store plaintext for quick testing,
-- but the app may expect hashed passwords; adapt accordingly if your app uses hashing.
SET @has_hash := (SELECT COUNT(*) FROM information_schema.columns
    WHERE table_schema=DATABASE() AND table_name='users' AND column_name='password_hash');

PREPARE stmt_hash FROM "INSERT INTO users (username, email, password_hash, role_id) VALUES ('testadmin','testadmin@example.com','testpass',1)";
IF @has_hash > 0 THEN
    IF NOT EXISTS (SELECT 1 FROM users WHERE username='testadmin') THEN
        EXECUTE stmt_hash;
    END IF;
END IF;
DEALLOCATE PREPARE stmt_hash;

-- 4) Ensure role_id 1 exists in user_roles (ADMIN)
INSERT INTO user_roles (name)
SELECT 'ADMIN' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM user_roles WHERE name='ADMIN');

-- If user_roles exists ensure role_id for ADMIN is present; you can update the inserted user's role_id later if needed.

-- Note: The SQL above mixes conditional logic suitable for MySQL. If your DB lacks permission for prepared statements
-- or uses a different SQL dialect, run a simpler manual insertion instead:
-- INSERT INTO admin_users (username, password) VALUES ('testadmin', 'testpass');
-- INSERT INTO users (username, email, password) VALUES ('testadmin', 'testadmin@example.com', 'testpass');
