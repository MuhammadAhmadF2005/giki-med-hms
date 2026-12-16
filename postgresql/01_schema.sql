-- ============================================================================
-- GIKI Medical and Healthcare Centre (GMHC) - Healthcare Management System
-- File: 01_schema.sql
-- Description: Database creation, tables, primary/foreign keys, constraints
-- ============================================================================

-- Run this first if creating the database from scratch:
-- CREATE DATABASE gmhc_hms;
-- \c gmhc_hms;

DROP TABLE IF EXISTS billing CASCADE;
DROP TABLE IF EXISTS prescriptions CASCADE;
DROP TABLE IF EXISTS consultations CASCADE;
DROP TABLE IF EXISTS appointments CASCADE;
DROP TABLE IF EXISTS doctors CASCADE;
DROP TABLE IF EXISTS patients CASCADE;

-- 1. Patients Table
CREATE TABLE patients (
    patient_id      SERIAL PRIMARY KEY,
    full_name       VARCHAR(100) NOT NULL,
    giki_id         VARCHAR(30) UNIQUE NOT NULL,
    patient_type    VARCHAR(20) NOT NULL CHECK (patient_type IN ('Student', 'Faculty', 'Staff')),
    gender          VARCHAR(15) NOT NULL CHECK (gender IN ('Male', 'Female', 'Other')),
    date_of_birth   DATE NOT NULL CHECK (date_of_birth < CURRENT_DATE),
    blood_group     VARCHAR(5) CHECK (blood_group IN ('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-')),
    phone           VARCHAR(20) NOT NULL,
    email           VARCHAR(100) UNIQUE,
    address         TEXT,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Doctors Table
CREATE TABLE doctors (
    doctor_id        SERIAL PRIMARY KEY,
    full_name        VARCHAR(100) NOT NULL,
    specialization   VARCHAR(80) NOT NULL,
    qualification    VARCHAR(100) NOT NULL,
    phone            VARCHAR(20) NOT NULL,
    email            VARCHAR(100) UNIQUE NOT NULL,
    available_days   VARCHAR(100) NOT NULL,
    consultation_fee NUMERIC(10, 2) NOT NULL CHECK (consultation_fee >= 0),
    is_active        BOOLEAN DEFAULT TRUE
);

-- 3. Appointments Table
CREATE TABLE appointments (
    appointment_id   SERIAL PRIMARY KEY,
    patient_id       INT NOT NULL REFERENCES patients(patient_id) ON DELETE CASCADE,
    doctor_id        INT NOT NULL REFERENCES doctors(doctor_id) ON DELETE RESTRICT,
    appointment_date DATE NOT NULL,
    appointment_time TIME NOT NULL,
    status           VARCHAR(20) NOT NULL DEFAULT 'Scheduled'
                     CHECK (status IN ('Scheduled', 'Completed', 'Cancelled')),
    reason           TEXT,
    created_at       TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 4. Consultations Table (Links to MongoDB via mongo_note_id)
CREATE TABLE consultations (
    consultation_id   SERIAL PRIMARY KEY,
    appointment_id    INT UNIQUE REFERENCES appointments(appointment_id) ON DELETE SET NULL,
    patient_id        INT NOT NULL REFERENCES patients(patient_id) ON DELETE CASCADE,
    doctor_id         INT NOT NULL REFERENCES doctors(doctor_id) ON DELETE RESTRICT,
    consultation_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    diagnosis         VARCHAR(255) NOT NULL,
    treatment_plan    TEXT NOT NULL,
    mongo_note_id     VARCHAR(50),
    follow_up_date    DATE
);

-- 5. Prescriptions Table
CREATE TABLE prescriptions (
    prescription_id  SERIAL PRIMARY KEY,
    consultation_id  INT NOT NULL REFERENCES consultations(consultation_id) ON DELETE CASCADE,
    patient_id       INT NOT NULL REFERENCES patients(patient_id) ON DELETE CASCADE,
    medicine_name    VARCHAR(120) NOT NULL,
    dosage           VARCHAR(60) NOT NULL,
    frequency        VARCHAR(60) NOT NULL,
    duration_days    INT NOT NULL CHECK (duration_days > 0),
    instructions     TEXT,
    issued_at        TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 6. Billing Table
CREATE TABLE billing (
    bill_id           SERIAL PRIMARY KEY,
    consultation_id   INT UNIQUE NOT NULL REFERENCES consultations(consultation_id) ON DELETE CASCADE,
    patient_id        INT NOT NULL REFERENCES patients(patient_id) ON DELETE CASCADE,
    consultation_fee  NUMERIC(10, 2) NOT NULL DEFAULT 0 CHECK (consultation_fee >= 0),
    medication_fee    NUMERIC(10, 2) NOT NULL DEFAULT 0 CHECK (medication_fee >= 0),
    other_charges     NUMERIC(10, 2) NOT NULL DEFAULT 0 CHECK (other_charges >= 0),
    total_amount      NUMERIC(10, 2) GENERATED ALWAYS AS (consultation_fee + medication_fee + other_charges) STORED,
    payment_status    VARCHAR(20) NOT NULL DEFAULT 'Pending'
                      CHECK (payment_status IN ('Pending', 'Paid', 'Waived')),
    payment_method    VARCHAR(30) CHECK (payment_method IN ('Cash', 'Card', 'GIKI_Account', 'Insurance')),
    billed_at         TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
