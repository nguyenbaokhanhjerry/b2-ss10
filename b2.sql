-- 1. Tạo Database và Table
CREATE DATABASE HospitalDB;
USE HospitalDB;

DROP TABLE IF EXISTS Patients;

-- Tạo script giả lập: Tạo bảng Patients và viết một Procedure để chèn 500.000 dòng dữ liệu mẫu.
CREATE TABLE Patients (
    Patient_ID INT AUTO_INCREMENT PRIMARY KEY,
    Full_Name VARCHAR(100),
    Phone VARCHAR(20),
    Age INT,
    Address VARCHAR(255)
);

-- Đo lường tốc độ truy vấn: Thực hiện câu lệnh SELECT tìm kiếm theo Phone trước và sau khi đánh Index. Sử dụng EXPLAIN để phân tích cách Database vận hành.
-- 2. Procedure chèn 500.000 dữ liệu
DELIMITER //
CREATE PROCEDURE SeedPatients()
BEGIN
    DECLARE i INT DEFAULT 1;
    WHILE i <= 500000 DO
        INSERT INTO Patients (Full_Name, Phone, Age, Address)
        VALUES (
            CONCAT('Patient ', i),
            CONCAT('090', i),
            FLOOR(RAND() * 100),
            'Ho Chi Minh City'
        );
        SET i = i + 1;
    END WHILE;
END //
DELIMITER ;

-- Gọi procedure
CALL SeedPatients();

-- 3. Test SELECT (CHƯA có INDEX)
EXPLAIN SELECT * FROM Patients WHERE Phone = '0901000';

SET profiling = 1;
SELECT * FROM Patients WHERE Phone = '0901000';
SHOW PROFILES;

-- 4. Tạo INDEX
CREATE INDEX idx_phone ON Patients(Phone);

-- 5. Test SELECT (CÓ INDEX)
EXPLAIN SELECT * FROM Patients WHERE Phone = '0901000';

SET profiling = 1;
SELECT * FROM Patients WHERE Phone = '0901000';
SHOW PROFILES;

-- Đo lường tốc độ ghi: Viết script thực hiện INSERT 1.000 dòng liên tục khi bảng có Index và khi không có Index để so sánh thời gian thực thi.
-- 6. Test INSERT 1000 dòng KHÔNG INDEX
DROP INDEX idx_phone ON Patients;

DELIMITER //
CREATE PROCEDURE InsertTest_NoIndex()
BEGIN
    DECLARE i INT DEFAULT 1;
    WHILE i <= 1000 DO
        INSERT INTO Patients (Full_Name, Phone, Age, Address)
        VALUES (
            CONCAT('New Patient ', i),
            CONCAT('091', i),
            FLOOR(RAND() * 100),
            'Ha Noi'
        );
        SET i = i + 1;
    END WHILE;
END //
DELIMITER ;

SET profiling = 1;
CALL InsertTest_NoIndex();
SHOW PROFILES;

-- 7. Test INSERT 1000 dòng CÓ INDEX
CREATE INDEX idx_phone ON Patients(Phone);

DELIMITER //
CREATE PROCEDURE InsertTest_WithIndex()
BEGIN
    DECLARE i INT DEFAULT 1;
    WHILE i <= 1000 DO
        INSERT INTO Patients (Full_Name, Phone, Age, Address)
        VALUES (
            CONCAT('New Patient IDX ', i),
            CONCAT('092', i),
            FLOOR(RAND() * 100),
            'Da Nang'
        );
        SET i = i + 1;
    END WHILE;
END //
DELIMITER ;

SET profiling = 1;
CALL InsertTest_WithIndex();
SHOW PROFILES;
