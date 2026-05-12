CREATE DATABASE StudentManagement;
USE StudentManagement;

CREATE TABLE students(
	student_id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(50) NOT NULL,
    total_debt DECIMAL(10,2) DEFAULT 0
);

CREATE TABLE subjects(
	subject_id VARCHAR(5) PRIMARY KEY,
    subject_name VARCHAR(50) NOT NULL,
    credits INT CHECK (credits > 0)
);

CREATE TABLE grades(
	student_id VARCHAR(5),
    subject_id VARCHAR(5),
    score DECIMAL(4,2) CHECK (score BETWEEN 0 AND 10),
    PRIMARY KEY(subject_id, student_id),
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id)
);

CREATE TABLE grade_log(
	log_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id VARCHAR(5),
    old_score DECIMAL(4,2),
    new_score DECIMAL(4,2),
    change_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES students(student_id)
);


INSERT INTO students
VALUES
('S01','Nguyễn Văn A',8000000),
('S02','Lê Văn B',6000000),
('S03','Trịnh Thị C',12000000);

INSERT INTO subjects
VALUES
('SB01','Giải tích 1', 2000000),
('SB02','Lập trình C', 1800000),
('SB03','Kinh tế vĩ mô', 1200000);

INSERT INTO grades
VALUES
('S01', 'SB01', 8.5),
('S02', 'SB01', 9.5),
('S01', 'SB02', 8),
('S02', 'SB03', 8.5),
('S03', 'SB02', 7.5);

-- Phần A
-- Câu 1
DELIMITER //
	CREATE TRIGGER tg_check_score 
	BEFORE INSERT ON grades
	FOR EACH ROW
		BEGIN
			IF NEW.score < 0 THEN
				SET NEW.score = 0;
			END IF;
            IF NEW.score > 10 THEN
				SET NEW.score = 10;
			END IF;
		END;
// DELIMITER ;

INSERT INTO grades
VALUES
('S02','SB02', -1),
('S03','SB01', 11);

-- Câu 2

DELIMITER //
	START TRANSACTION;
		INSERT INTO students (student_id, full_name)
        VALUES('SV02', 'Ha Bich Ngoc');
        UPDATE students
        SET total_debt = 5000000
        WHERE student_id = 'SV02';
	COMMIT;
// DELIMITER ;


-- Phần B
DELIMITER // 
	CREATE TRIGGER tg_log_grade_update
    AFTER UPDATE ON grades
    FOR EACH ROW
    
    BEGIN
		INSERT INTO grade_log (student_id, old_score, new_score, change_date)
        VALUES(OLD.student_id, OLD.score, NEW.score, NOW());
    END;
// DELIMITER ;

UPDATE grades
SET score = 10
WHERE student_id = 'S01';

-- Câu 4
DROP PROCEDURE sp_pay_tuition;
DELIMITER //
	CREATE PROCEDURE sp_pay_tuition (IN p_student_id VARCHAR(5))
	BEGIN
		START TRANSACTION;
        DECLARE total DECIMAL(10,2);
        SELECT total_debt INTO total FROM students;
		UPDATE students
        SET total = total - 2000000
        WHERE student_id = p_student_id;
        IF total_debt < 0 THEN
			ROLLBACK;
        ELSE
			COMMIT;
		END IF;
	END;
// DELIMITER ;

CALL sp_pay_tuition('S01');

-- Câu 5

DELIMITER //
	CREATE TRIGGER tg_prevent_pass_update
    BEFORE UPDATE ON grades
    FOR EACH ROW
    
    
// DELIMITER ;