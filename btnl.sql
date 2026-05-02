CREATE DATABASE course;
USE course;
-- Tạo bảng Giảng viên
CREATE TABLE teachers (
    id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    salary DECIMAL(15, 2) NOT NULL
);

-- Tạo bảng Khóa học
CREATE TABLE courses (
    id INT PRIMARY KEY AUTO_INCREMENT,
    course_name VARCHAR(100) NOT NULL,
    teacher_id INT, -- Có thể NULL cho khóa học chưa phân công
    credits INT NOT NULL,
    tuition_fee DECIMAL(15, 2),
    FOREIGN KEY (teacher_id) REFERENCES teachers(id) ON DELETE SET NULL
);

-- Tạo bảng Sinh viên
CREATE TABLE students (
    id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    date_of_birth DATE,
    gender VARCHAR(10)
);

-- Tạo bảng Đăng ký
CREATE TABLE enrollments (
    id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT NOT NULL,
    course_id INT NOT NULL,
    enroll_date DATE NOT NULL,
    score DECIMAL(4, 2), -- Có thể NULL cho sinh viên chưa thi
    FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE
);
-- 3 Giảng viên
INSERT INTO teachers (full_name, salary) VALUES 
('Nguyen Van A', 15000000),
('Tran Thi B', 18000000),
('Le Van C', 20000000);

-- 6 Khóa học (1 khóa có teacher_id là NULL)
INSERT INTO courses (course_name, teacher_id, credits, tuition_fee) VALUES 
('Lập trình Java IT', 1, 3, 3000000),
('Cơ sở dữ liệu IT', 1, 3, 3000000),
('Web Design', 2, 2, 2000000),
('Kỹ năng mềm', 2, 1, 1000000),
('Lập trình Python IT', 3, 3, 3500000),
('Khóa học dự phòng', NULL, 2, 1500000); -- Chưa phân công

-- 10 Sinh viên
INSERT INTO students (full_name, date_of_birth, gender) VALUES 
('Student 1', '2005-01-01', 'Male'), ('Student 2', '2005-02-02', 'Female'),
('Student 3', '2005-03-03', 'Male'), ('Student 4', '2005-04-04', 'Female'),
('Student 5', '2005-05-05', 'Male'), ('Student 6', '2005-06-06', 'Female'),
('Student 7', '2005-07-07', 'Male'), ('Student 8', '2005-08-08', 'Female'),
('Student 9', '2005-09-09', 'Male'), ('Student 10', '2005-10-10', 'Female');

-- 15 Lượt đăng ký (2 lượt điểm là NULL)
INSERT INTO enrollments (student_id, course_id, enroll_date, score) VALUES 
(1, 1, '2026-04-01', 8.5), (2, 1, '2026-04-01', 7.0), (3, 2, '2026-04-01', 9.0),
(4, 2, '2026-04-01', 6.5), (5, 3, '2026-04-01', 8.0), (6, 3, '2026-04-01', 7.5),
(7, 4, '2026-04-01', 10.0), (8, 4, '2026-04-01', 5.5), (9, 5, '2026-04-01', 8.5),
(10, 5, '2026-04-01', 9.0), (1, 2, '2026-04-01', 7.0), (2, 3, '2026-04-01', 6.0),
(3, 4, '2026-04-01', 8.0), 
(4, 1, '2026-04-01', NULL), -- Chưa có điểm
(5, 5, '2026-04-01', NULL); -- Chưa có điểm
UPDATE teachers 
SET salary = salary * 1.10
WHERE id IN (
    SELECT DISTINCT teacher_id 
    FROM courses 
    WHERE course_name LIKE '%IT%'
);

SELECT 
    c.course_name AS 'Tên Khóa Học', 
    t.full_name AS 'Tên Giảng Viên'
FROM courses c
LEFT JOIN teachers t ON c.teacher_id = t.id;

SELECT * 
FROM students 
WHERE YEAR(date_of_birth) = 2005;

SELECT 
    s.id AS 'Mã SV', 
    s.full_name AS 'Tên SV', 
    e.score AS 'Điểm thi'
FROM students s
JOIN enrollments e ON s.id = e.student_id
JOIN courses c ON e.course_id = c.id
WHERE c.course_name LIKE '%Web%'
ORDER BY e.score DESC;

SELECT 
    t.full_name AS 'Tên Giảng Viên', 
    COUNT(c.id) AS 'Số lượng khóa học'
FROM teachers t
LEFT JOIN courses c ON t.id = c.teacher_id
GROUP BY t.id, t.full_name;

SELECT 
    c.course_name AS 'Tên Khóa Học', 
    COUNT(e.id) * c.tuition_fee AS 'Tổng doanh thu'
FROM courses c
LEFT JOIN enrollments e ON c.id = e.course_id
GROUP BY c.id, c.course_name, c.tuition_fee;

SELECT 
    s.full_name AS 'Tên Sinh Viên', 
    COUNT(e.course_id) AS 'Số lượng môn học'
FROM students s
JOIN enrollments e ON s.id = e.student_id
GROUP BY s.id, s.full_name
HAVING COUNT(e.course_id) >= 3;

SELECT 
    c.course_name AS 'Tên Khóa Học', 
    ROUND(AVG(e.score), 2) AS 'Điểm trung bình'
FROM courses c
JOIN enrollments e ON c.id = e.course_id
WHERE e.score IS NOT NULL -- Chỉ tính trên những sinh viên đã có điểm
GROUP BY c.id, c.course_name
HAVING AVG(e.score) < 5.0;