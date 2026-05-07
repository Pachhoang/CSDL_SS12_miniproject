CREATE DATABASE session12_miniproject;
USE session12_miniproject;

CREATE TABLE Users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Posts (
    post_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE
);

CREATE TABLE Comments (
    comment_id INT PRIMARY KEY AUTO_INCREMENT,
    post_id INT,
    user_id INT,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (post_id) REFERENCES Posts(post_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE
);

CREATE TABLE Friends (
    user_id INT,
    friend_id INT,
    status VARCHAR(20) CHECK (status IN ('pending', 'accepted')),
    PRIMARY KEY (user_id, friend_id),
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (friend_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    CONSTRAINT chk_not_self CHECK (user_id != friend_id)
);

CREATE TABLE Likes (
    user_id INT,
    post_id INT,
    PRIMARY KEY (user_id, post_id),
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (post_id) REFERENCES Posts(post_id) ON DELETE CASCADE
);

INSERT INTO Users (username, password, email) VALUES
('nguyenvana', 'pass123', 'vana@gmail.com'),
('tranbib', 'pass456', 'bib@gmail.com'),
('lethic', 'pass789', 'thic@gmail.com');

INSERT INTO Posts (user_id, content) VALUES
(1, 'Chào cả nhà, mình là An!'),
(2, 'Có ai muốn đi cà phê với mình không?'),
(3, 'Đang học lập trình Database, khó mà hay!');

INSERT INTO Comments (post_id, user_id, content) VALUES
(1, 2, 'Chào An nhé!'),
(2, 1, 'Đi đâu đấy Bi ơi?'),
(3, 2, 'Cố lên C ơi!');

INSERT INTO Friends (user_id, friend_id, status) VALUES
(1, 2, 'accepted'), 
(1, 3, 'pending'),
(2, 3, 'accepted');

INSERT INTO Likes (user_id, post_id) VALUES
(2, 1),
(3, 1),
(1, 3);

CREATE VIEW vw_UserInfo AS (
	SELECT user_id, username, email, created_at
    FROM Users
);

CREATE VIEW vw_PostStatistics AS (
	SELECT p.post_id, p.content AS post_content, u.username AS author, COUNT(DISTINCT l.user_id) AS total_likes, 
			COUNT(DISTINCT c.comment_id) AS total_comments
	FROM Posts AS p
    JOIN Users AS u
    ON p.user_id = u.user_id
    LEFT JOIN Likes AS l
    ON p.post_id = l.post_id
    LEFT JOIN Comments AS c
    ON p.post_id = c.post_id
    GROUP BY p.post_id, p.content, u.username
);

DELIMITER //
	CREATE PROCEDURE sp_AddUser (IN p_username VARCHAR(50), IN p_password VARCHAR(255), IN p_email VARCHAR(100))
    BEGIN
		DECLARE check_available INT;
        SELECT COUNT(*) INTO check_available
        FROM Users
        WHERE email = p_email;
        
        IF check_available > 0 THEN
			SELECT 'Email đã được sử dụng' AS message;
		ELSE
			INSERT INTO Users (username, password, email)
            VALUES (p_username, p_password, p_email);
            
            SELECT 'Đăng ký thành công' AS message;
		END IF;
    END
// DELIMITER ;

DELIMITER //
	CREATE PROCEDURE sp_CreatePost (IN p_user_id INT, p_content TEXT, OUT p_post_id INT)
    BEGIN
		INSERT INTO Posts (user_id, content)
        VALUES (p_user_id, p_content);
        
        SET p_post_id = LAST_INSERT_ID();
    END
// DELIMITER ;

DELIMITER //
	CREATE PROCEDURE sp_GetFriends (IN p_user_id INT, IN p_limit INT, IN p_offset INT)
    BEGIN
		SELECT u.username, u.email
        FROM Friends AS f
        JOIN Users AS u
        ON (f.friend_id = u.user_id AND f.user_id = p_user_id) OR (f.user_id = u.user_id AND f.friend_id = p_user_id)
        WHERE f.status = 'accepted'
        ORDER BY u.username ASC
        LIMIT p_limit OFFSET p_offset;
    END
// DELIMITER ;

CREATE INDEX idx_post_created_at ON Posts (created_at DESC);