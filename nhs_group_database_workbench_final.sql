-- CPU4-103 Introduction to Database - NHS Relational Database Project
-- Student: Farah Arslan | Module: CPU4:103 | RDBMS: MySQL 8 / MySQL Workbench
-- Run this whole file in MySQL Workbench. It creates schema, tables, data, queries, procedure, trigger, security roles and transaction examples.

DROP DATABASE IF EXISTS nhs_group_db;
CREATE DATABASE nhs_group_db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE nhs_group_db;

-- =========================================================
-- PART B1: PHYSICAL DATABASE IMPLEMENTATION - DDL
-- =========================================================
CREATE TABLE clinic (
    clinic_id INT AUTO_INCREMENT PRIMARY KEY,
    clinic_name VARCHAR(100) NOT NULL UNIQUE,
    clinic_address VARCHAR(255) NOT NULL,
    clinic_phone VARCHAR(30),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE speciality (
    speciality_id INT AUTO_INCREMENT PRIMARY KEY,
    speciality_name VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(255)
) ENGINE=InnoDB;

CREATE TABLE doctor (
    doctor_id INT AUTO_INCREMENT PRIMARY KEY,
    doctor_name VARCHAR(100) NOT NULL,
    speciality_id INT NOT NULL,
    clinic_id INT NOT NULL,
    gmc_number VARCHAR(20) NOT NULL UNIQUE,
    email VARCHAR(120) UNIQUE,
    active_status BOOLEAN DEFAULT TRUE,
    CONSTRAINT fk_doctor_speciality FOREIGN KEY (speciality_id) REFERENCES speciality(speciality_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_doctor_clinic FOREIGN KEY (clinic_id) REFERENCES clinic(clinic_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE patient (
    patient_id VARCHAR(10) PRIMARY KEY,
    first_name VARCHAR(60) NOT NULL,
    last_name VARCHAR(60) NOT NULL,
    date_of_birth DATE NOT NULL,
    address VARCHAR(255) NOT NULL,
    phone VARCHAR(30),
    email VARCHAR(120) UNIQUE,
    password_hash CHAR(64) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_patient_dob CHECK (date_of_birth < CURRENT_DATE)
) ENGINE=InnoDB;

CREATE TABLE medication (
    medication_id INT AUTO_INCREMENT PRIMARY KEY,
    medication_name VARCHAR(100) NOT NULL UNIQUE,
    medication_type VARCHAR(80),
    standard_dosage VARCHAR(80)
) ENGINE=InnoDB;

CREATE TABLE appointment (
    appointment_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id VARCHAR(10) NOT NULL,
    doctor_id INT NOT NULL,
    clinic_id INT NOT NULL,
    appointment_date DATE NOT NULL,
    appointment_time TIME NOT NULL,
    status ENUM('Booked','Completed','Cancelled','DNA') DEFAULT 'Booked',
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_appt_patient FOREIGN KEY (patient_id) REFERENCES patient(patient_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_appt_doctor FOREIGN KEY (doctor_id) REFERENCES doctor(doctor_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_appt_clinic FOREIGN KEY (clinic_id) REFERENCES clinic(clinic_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT uq_doctor_slot UNIQUE (doctor_id, appointment_date, appointment_time)
) ENGINE=InnoDB;

CREATE TABLE appointment_medication (
    appointment_id INT NOT NULL,
    medication_id INT NOT NULL,
    dosage VARCHAR(80),
    instructions VARCHAR(255),
    PRIMARY KEY (appointment_id, medication_id),
    CONSTRAINT fk_am_appt FOREIGN KEY (appointment_id) REFERENCES appointment(appointment_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_am_med FOREIGN KEY (medication_id) REFERENCES medication(medication_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE audit_log (
    audit_id INT AUTO_INCREMENT PRIMARY KEY,
    table_name VARCHAR(80) NOT NULL,
    record_id VARCHAR(50) NOT NULL,
    action_taken VARCHAR(30) NOT NULL,
    old_value VARCHAR(255),
    new_value VARCHAR(255),
    changed_by VARCHAR(100) DEFAULT CURRENT_USER(),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE INDEX idx_patient_name ON patient(last_name, first_name);
CREATE INDEX idx_appt_date ON appointment(appointment_date);
CREATE INDEX idx_doctor_clinic ON doctor(clinic_id);

-- Examples requested by brief: ALTER, TRUNCATE and DROP where applicable
ALTER TABLE clinic ADD COLUMN postcode VARCHAR(12) NULL;
CREATE TABLE temp_import_check (row_id INT PRIMARY KEY, import_note VARCHAR(100));
TRUNCATE TABLE temp_import_check;
DROP TABLE temp_import_check;

-- =========================================================
-- PART B1: SAMPLE DATA - DML (10+ rows in main tables)
-- =========================================================
INSERT INTO clinic (clinic_name, clinic_address, clinic_phone, postcode) VALUES
('Clinic A','10 Main St, London','02070000001','E1 1AA'),
('Clinic B','22 River Rd, London','02070000002','E2 2BB'),
('Clinic C','5 Hill Lane, London','02070000003','E3 3CC'),
('Clinic D','41 Park Ave, London','02070000004','E4 4DD'),
('Clinic E','88 Green Rd, London','02070000005','E5 5EE'),
('Clinic F','17 Station Rd, London','02070000006','E6 6FF'),
('Clinic G','9 King St, London','02070000007','E7 7GG'),
('Clinic H','14 Queen Rd, London','02070000008','E8 8HH'),
('Clinic I','66 Bridge St, London','02070000009','E9 9II'),
('Clinic J','31 Church Lane, London','02070000010','E10 0JJ');

INSERT INTO speciality (speciality_name, description) VALUES
('Cardiology','Heart and blood vessel care'),
('General Practice','Primary medical care'),
('Dermatology','Skin conditions'),
('Paediatrics','Child health'),
('Neurology','Brain and nervous system'),
('Orthopaedics','Bones and joints'),
('Respiratory Medicine','Lungs and breathing'),
('Endocrinology','Hormones and diabetes'),
('Gastroenterology','Digestive system'),
('Mental Health','Psychological support');

INSERT INTO doctor (doctor_name, speciality_id, clinic_id, gmc_number, email) VALUES
('Dr. Adams',1,1,'GMC100001','adams@nhs.example'),
('Dr. Brown',2,2,'GMC100002','brown@nhs.example'),
('Dr. Chen',3,3,'GMC100003','chen@nhs.example'),
('Dr. Davis',4,4,'GMC100004','davis@nhs.example'),
('Dr. Evans',5,5,'GMC100005','evans@nhs.example'),
('Dr. Ford',6,6,'GMC100006','ford@nhs.example'),
('Dr. Green',7,7,'GMC100007','green@nhs.example'),
('Dr. Hussain',8,8,'GMC100008','hussain@nhs.example'),
('Dr. Iqbal',9,9,'GMC100009','iqbal@nhs.example'),
('Dr. Jones',10,10,'GMC100010','jones@nhs.example');

INSERT INTO patient (patient_id, first_name, last_name, date_of_birth, address, phone, email, password_hash) VALUES
('P001','John','Smith','1978-04-12','123 Hill Rd','07111111111','john.smith@example.com',SHA2('TempPass001!',256)),
('P002','Mary','Jones','1985-09-22','456 Lake Ave','07111111112','mary.jones@example.com',SHA2('TempPass002!',256)),
('P003','Ahmed','Khan','1992-01-30','7 Oak Street','07111111113','ahmed.khan@example.com',SHA2('TempPass003!',256)),
('P004','Sarah','Patel','2001-07-19','19 Cedar Close','07111111114','sarah.patel@example.com',SHA2('TempPass004!',256)),
('P005','David','Wilson','1969-12-02','33 Maple Way','07111111115','david.wilson@example.com',SHA2('TempPass005!',256)),
('P006','Fatima','Ali','1998-05-11','82 Pine Road','07111111116','fatima.ali@example.com',SHA2('TempPass006!',256)),
('P007','Emma','Taylor','2010-03-09','4 Birch Grove','07111111117','emma.taylor@example.com',SHA2('TempPass007!',256)),
('P008','James','Martin','1959-08-28','55 Ash Lane','07111111118','james.martin@example.com',SHA2('TempPass008!',256)),
('P009','Olivia','Clark','1994-10-16','12 Brook Road','07111111119','olivia.clark@example.com',SHA2('TempPass009!',256)),
('P010','Noah','Lewis','1989-06-07','90 Field End','07111111120','noah.lewis@example.com',SHA2('TempPass010!',256));

INSERT INTO medication (medication_name, medication_type, standard_dosage) VALUES
('Aspirin','Antiplatelet','75mg daily'),
('Beta Blocker','Cardiac medicine','As prescribed'),
('Paracetamol','Analgesic','500mg as required'),
('Amoxicillin','Antibiotic','500mg three times daily'),
('Salbutamol','Inhaler','Two puffs as required'),
('Metformin','Diabetes medicine','500mg twice daily'),
('Loratadine','Antihistamine','10mg daily'),
('Omeprazole','Proton pump inhibitor','20mg daily'),
('Ibuprofen','NSAID','200mg as required'),
('Atorvastatin','Statin','20mg nightly');

INSERT INTO appointment (patient_id, doctor_id, clinic_id, appointment_date, appointment_time, status, notes) VALUES
('P001',1,1,'2024-05-01','10:00:00','Completed','Follow-up in 2 weeks'),
('P002',2,2,'2024-05-03','09:00:00','Completed','First visit'),
('P001',1,1,'2024-05-10','11:30:00','Completed','Blood pressure check'),
('P003',3,3,'2024-05-11','14:00:00','Booked','Skin review'),
('P004',4,4,'2024-05-12','10:30:00','Booked','Child health assessment'),
('P005',5,5,'2024-05-13','12:00:00','Cancelled','Neurology consultation'),
('P006',6,6,'2024-05-14','15:30:00','Booked','Knee pain'),
('P007',7,7,'2024-05-15','09:30:00','Booked','Asthma review'),
('P008',8,8,'2024-05-16','16:00:00','Booked','Diabetes review'),
('P009',9,9,'2024-05-17','13:30:00','Completed','Digestive issue'),
('P010',10,10,'2024-05-18','11:00:00','DNA','Did not attend');

INSERT INTO appointment_medication (appointment_id, medication_id, dosage, instructions) VALUES
(1,1,'75mg','Take once daily'),
(1,2,'As prescribed','Monitor pulse'),
(2,3,'500mg','Take when needed'),
(3,1,'75mg','Continue daily'),
(4,7,'10mg','Take once daily'),
(5,3,'500mg','For headache as needed'),
(6,9,'200mg','Take with food'),
(7,5,'2 puffs','Use if breathless'),
(8,6,'500mg','Take with meals'),
(9,8,'20mg','Take before food');

-- UPDATE and DELETE examples
UPDATE patient SET phone='07999999999' WHERE patient_id='P001';
INSERT INTO medication (medication_name, medication_type, standard_dosage) VALUES ('Temporary Test Medicine','Test','N/A');
DELETE FROM medication WHERE medication_name='Temporary Test Medicine';

-- =========================================================
-- PART C: INDIVIDUAL ADVANCED QUERIES
-- =========================================================
-- Query 1: Aggregate function - appointments per clinic
SELECT c.clinic_name, COUNT(a.appointment_id) AS total_appointments
FROM clinic c
LEFT JOIN appointment a ON c.clinic_id = a.clinic_id
GROUP BY c.clinic_name
ORDER BY total_appointments DESC;

-- Query 2: INNER JOIN - full appointment list with patient, doctor and speciality
SELECT a.appointment_id,
       CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
       d.doctor_name,
       s.speciality_name,
       c.clinic_name,
       a.appointment_date,
       a.appointment_time,
       a.status
FROM appointment a
INNER JOIN patient p ON a.patient_id = p.patient_id
INNER JOIN doctor d ON a.doctor_id = d.doctor_id
INNER JOIN speciality s ON d.speciality_id = s.speciality_id
INNER JOIN clinic c ON a.clinic_id = c.clinic_id
ORDER BY a.appointment_date, a.appointment_time;

-- Query 3: LEFT JOIN - patients and their medication history, including patients with no medication
SELECT p.patient_id, CONCAT(p.first_name,' ',p.last_name) AS patient_name,
       m.medication_name, am.dosage, a.appointment_date
FROM patient p
LEFT JOIN appointment a ON p.patient_id = a.patient_id
LEFT JOIN appointment_medication am ON a.appointment_id = am.appointment_id
LEFT JOIN medication m ON am.medication_id = m.medication_id
ORDER BY p.patient_id, a.appointment_date;

-- Query 4: RIGHT JOIN - doctors and appointments, including doctors even when no future appointment exists
SELECT d.doctor_name, c.clinic_name, a.appointment_id, a.appointment_date, a.status
FROM appointment a
RIGHT JOIN doctor d ON a.doctor_id = d.doctor_id
LEFT JOIN clinic c ON d.clinic_id = c.clinic_id
ORDER BY d.doctor_name;

-- Query 5: FULL OUTER JOIN equivalent in MySQL using UNION
SELECT p.patient_id, CONCAT(p.first_name,' ',p.last_name) AS patient_name, a.appointment_id, a.status
FROM patient p
LEFT JOIN appointment a ON p.patient_id = a.patient_id
UNION
SELECT p.patient_id, CONCAT(p.first_name,' ',p.last_name) AS patient_name, a.appointment_id, a.status
FROM patient p
RIGHT JOIN appointment a ON p.patient_id = a.patient_id;

-- Query 6: Aggregate AVG/COUNT - doctor workload by speciality
SELECT s.speciality_name, COUNT(a.appointment_id) AS appointments_count,
       ROUND(COUNT(a.appointment_id) / COUNT(DISTINCT d.doctor_id), 2) AS avg_appointments_per_doctor
FROM speciality s
JOIN doctor d ON s.speciality_id = d.speciality_id
LEFT JOIN appointment a ON d.doctor_id = a.doctor_id
GROUP BY s.speciality_name
ORDER BY appointments_count DESC;

-- Stored procedure: patient appointment and medicine history
DELIMITER //
DROP PROCEDURE IF EXISTS GetPatientHistory//
CREATE PROCEDURE GetPatientHistory(IN in_patient_id VARCHAR(10))
BEGIN
    SELECT p.patient_id, CONCAT(p.first_name,' ',p.last_name) AS patient_name,
           a.appointment_date, a.appointment_time, d.doctor_name, c.clinic_name,
           a.status, m.medication_name, am.dosage, a.notes
    FROM patient p
    LEFT JOIN appointment a ON p.patient_id = a.patient_id
    LEFT JOIN doctor d ON a.doctor_id = d.doctor_id
    LEFT JOIN clinic c ON a.clinic_id = c.clinic_id
    LEFT JOIN appointment_medication am ON a.appointment_id = am.appointment_id
    LEFT JOIN medication m ON am.medication_id = m.medication_id
    WHERE p.patient_id = in_patient_id
    ORDER BY a.appointment_date DESC;
END//
DELIMITER ;
CALL GetPatientHistory('P001');

-- Trigger: audit appointment status changes
DELIMITER //
DROP TRIGGER IF EXISTS trg_appointment_status_update//
CREATE TRIGGER trg_appointment_status_update
AFTER UPDATE ON appointment
FOR EACH ROW
BEGIN
    IF OLD.status <> NEW.status THEN
        INSERT INTO audit_log(table_name, record_id, action_taken, old_value, new_value)
        VALUES('appointment', OLD.appointment_id, 'STATUS UPDATE', OLD.status, NEW.status);
    END IF;
END//
DELIMITER ;
UPDATE appointment SET status='Completed' WHERE appointment_id=4;
SELECT * FROM audit_log ORDER BY changed_at DESC;

-- Transaction management example: safely book an appointment and prescribe medication
START TRANSACTION;
INSERT INTO appointment(patient_id, doctor_id, clinic_id, appointment_date, appointment_time, status, notes)
VALUES('P002', 2, 2, '2024-06-20', '10:45:00', 'Booked', 'Routine review');
SET @new_appointment_id = LAST_INSERT_ID();
INSERT INTO appointment_medication(appointment_id, medication_id, dosage, instructions)
VALUES(@new_appointment_id, 3, '500mg', 'Take only if required');
COMMIT;

-- =========================================================
-- PART D: DATABASE SECURITY, PROTECTION AND PRIVILEGES
-- =========================================================
-- User roles: Administrator, Doctor, Receptionist and Patient
CREATE ROLE IF NOT EXISTS 'nhs_admin', 'nhs_doctor', 'nhs_receptionist', 'nhs_patient';

GRANT ALL PRIVILEGES ON nhs_group_db.* TO 'nhs_admin';
GRANT SELECT, INSERT, UPDATE ON nhs_group_db.appointment TO 'nhs_doctor';
GRANT SELECT ON nhs_group_db.patient TO 'nhs_doctor';
GRANT SELECT ON nhs_group_db.medication TO 'nhs_doctor';
GRANT SELECT, INSERT, UPDATE ON nhs_group_db.appointment TO 'nhs_receptionist';
GRANT SELECT ON nhs_group_db.doctor TO 'nhs_receptionist';
GRANT SELECT ON nhs_group_db.clinic TO 'nhs_receptionist';
GRANT SELECT (patient_id, first_name, last_name, email, phone) ON nhs_group_db.patient TO 'nhs_patient';

-- Optional user creation examples. Change passwords before use in a real environment.
CREATE USER IF NOT EXISTS 'admin_user'@'localhost' IDENTIFIED BY 'AdminDemo#2026';
CREATE USER IF NOT EXISTS 'doctor_user'@'localhost' IDENTIFIED BY 'DoctorDemo#2026';
CREATE USER IF NOT EXISTS 'reception_user'@'localhost' IDENTIFIED BY 'ReceptionDemo#2026';
CREATE USER IF NOT EXISTS 'patient_user'@'localhost' IDENTIFIED BY 'PatientDemo#2026';
GRANT 'nhs_admin' TO 'admin_user'@'localhost';
GRANT 'nhs_doctor' TO 'doctor_user'@'localhost';
GRANT 'nhs_receptionist' TO 'reception_user'@'localhost';
GRANT 'nhs_patient' TO 'patient_user'@'localhost';
SET DEFAULT ROLE 'nhs_admin' TO 'admin_user'@'localhost';
SET DEFAULT ROLE 'nhs_doctor' TO 'doctor_user'@'localhost';
SET DEFAULT ROLE 'nhs_receptionist' TO 'reception_user'@'localhost';
SET DEFAULT ROLE 'nhs_patient' TO 'patient_user'@'localhost';
FLUSH PRIVILEGES;

-- Hashing demonstration. The patient table stores password_hash rather than plain text.
SELECT patient_id, email, password_hash FROM patient LIMIT 5;

-- Safe query example for applications: use prepared statements/parameters rather than string concatenation.
PREPARE safe_patient_lookup FROM 'SELECT patient_id, first_name, last_name, email FROM patient WHERE patient_id = ?';
SET @pid = 'P001';
EXECUTE safe_patient_lookup USING @pid;
DEALLOCATE PREPARE safe_patient_lookup;
