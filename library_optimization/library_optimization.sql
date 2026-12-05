
CREATE DATABASE library_optimization;

USE library_optimization;

-- Create books table
CREATE TABLE books (
    book_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(100),
    author VARCHAR(100),
    total_copies INT,
    available_copies INT
);

-- Create members table
CREATE TABLE members (
    member_id INT PRIMARY KEY AUTO_INCREMENT,
    member_name VARCHAR(100),
    email VARCHAR(100)
);

-- Create loans table
CREATE TABLE loans (
    loan_id INT PRIMARY KEY AUTO_INCREMENT,
    book_id INT,
    member_id INT,
    loan_date DATE,
    due_date DATE,
    return_date DATE,
    status VARCHAR(20),
    FOREIGN KEY (book_id) REFERENCES books(book_id),
    FOREIGN KEY (member_id) REFERENCES members(member_id)
);


USE library_optimization;

INSERT INTO books
(title, author, total_copies, available_copies)
VALUES
('Wings of Fire', 'A.P.J. Abdul Kalam', 5, 3),
('The Alchemist', 'Paulo Coelho', 4, 2),
('Atomic Habits', 'James Clear', 6, 4),
('Rich Dad Poor Dad', 'Robert Kiyosaki', 5, 3),
('The Great Gatsby', 'F. Scott Fitzgerald', 3, 2);

INSERT INTO members
(member_name, email)
VALUES
('Rahul Sharma', 'rahul@gmail.com'),
('Priya Patil', 'priya@gmail.com'),
('Amit Verma', 'amit@gmail.com'),
('Sneha Joshi', 'sneha@gmail.com'),
('Rohan Mehta', 'rohan@gmail.com');

INSERT INTO loans
(book_id, member_id, loan_date, due_date, return_date, status)
VALUES
(1, 1, '2026-11-01', '2026-11-15', NULL, 'Issued'),
(2, 2, '2026-11-05', '2026-11-20', NULL, 'Issued'),
(3, 3, '2026-11-10', '2026-12-20', NULL, 'Issued'),
(4, 4, '2026-11-15', '2026-11-25', NULL, 'Issued'),
(5, 5, '2026-11-20', '2026-12-30', NULL, 'Issued'),
(1, 2, '2026-10-01', '2026-10-15', '2026-10-14', 'Returned'),
(2, 3, '2026-10-05', '2026-10-20', NULL, 'Issued'),
(3, 4, '2026-11-25', '2026-12-05', NULL, 'Issued');

SELECT * FROM books;
SELECT * FROM members;
SELECT * FROM loans;

SELECT
    l.loan_id,
    b.title,
    m.member_name,
    l.loan_date,
    l.due_date,
    DATEDIFF(CURDATE(), l.due_date) AS days_overdue
FROM loans l
JOIN books b
    ON l.book_id = b.book_id
JOIN members m
    ON l.member_id = m.member_id
WHERE l.due_date < CURDATE()
  AND l.return_date IS NULL
  AND l.status = 'Issued';
  
USE library_optimization;

SELECT BENCHMARK(
    1000,
    (
        SELECT COUNT(*)
        FROM loans l
        JOIN books b
            ON l.book_id = b.book_id
        JOIN members m
            ON l.member_id = m.member_id
        WHERE l.due_date < CURDATE()
          AND l.return_date IS NULL
          AND l.status = 'Issued'
    )
);
USE library_optimization;

SET @start_time = NOW(6);

SELECT BENCHMARK(
    1000,
    (
        SELECT COUNT(*)
        FROM loans l
        JOIN books b
            ON l.book_id = b.book_id
        JOIN members m
            ON l.member_id = m.member_id
        WHERE l.due_date < CURDATE()
          AND l.return_date IS NULL
          AND l.status = 'Issued'
    )
);

SELECT
    TIMESTAMPDIFF(
        MICROSECOND,
        @start_time,
        NOW(6)
    ) / 1000000 AS before_seconds;


USE library_optimization;

SHOW INDEX FROM loans;

SHOW INDEX FROM books;

SHOW INDEX FROM members;

SELECT
    TABLE_NAME,
    INDEX_NAME,
    COLUMN_NAME,
    NON_UNIQUE
FROM INFORMATION_SCHEMA.STATISTICS
WHERE TABLE_SCHEMA = 'library_optimization'
ORDER BY TABLE_NAME, INDEX_NAME, SEQ_IN_INDEX;

CREATE INDEX idx_loans_overdue
ON loans (status, return_date, due_date);

SHOW INDEX FROM loans;

EXPLAIN
SELECT
    l.loan_id,
    b.title,
    m.member_name,
    l.loan_date,
    l.due_date,
    DATEDIFF(CURDATE(), l.due_date) AS days_overdue
FROM loans l
JOIN books b ON l.book_id = b.book_id
JOIN members m ON l.member_id = m.member_id
WHERE l.due_date < CURDATE()
  AND l.return_date IS NULL
  AND l.status = 'Issued';
  
  SHOW INDEX FROM loans;
  CREATE INDEX idx_loans_overdue
ON loans (status, return_date, due_date);


SET @start_time = NOW(6);

SELECT BENCHMARK(
    1000,
    (
        SELECT COUNT(*)
        FROM loans l
        JOIN books b
            ON l.book_id = b.book_id
        JOIN members m
            ON l.member_id = m.member_id
        WHERE l.due_date < CURDATE()
          AND l.return_date IS NULL
          AND l.status = 'Issued'
    )
);

SELECT
    TIMESTAMPDIFF(
        MICROSECOND,
        @start_time,
        NOW(6)
    ) / 1000000 AS after_seconds;
