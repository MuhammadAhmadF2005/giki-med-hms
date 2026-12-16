-- ============================================================================
-- GIKI Medical and Healthcare Centre (GMHC) - Healthcare Management System
-- File: 05_indexes_security.sql
-- Description: Indexing, EXPLAIN ANALYZE performance check, and Role-Based Security
-- ============================================================================

-- 1. Performance Analysis BEFORE Indexing
EXPLAIN ANALYZE
SELECT a.appointment_id, p.full_name, d.full_name, a.appointment_date, a.status
FROM appointments a
JOIN patients p ON a.patient_id = p.patient_id
JOIN doctors d ON a.doctor_id = d.doctor_id
WHERE a.appointment_date = '2026-12-16' AND a.status = 'Scheduled';

-- 2. Create Indexes for Frequent Queries
CREATE INDEX IF NOT EXISTS idx_appointments_date_status
    ON appointments (appointment_date, status);

CREATE INDEX IF NOT EXISTS idx_appointments_doctor_slot
    ON appointments (doctor_id, appointment_date, appointment_time);

CREATE INDEX IF NOT EXISTS idx_patients_giki_id
    ON patients (giki_id);

CREATE INDEX IF NOT EXISTS idx_billing_status
    ON billing (payment_status);

-- 3. Performance Analysis AFTER Indexing
EXPLAIN ANALYZE
SELECT a.appointment_id, p.full_name, d.full_name, a.appointment_date, a.status
FROM appointments a
JOIN patients p ON a.patient_id = p.patient_id
JOIN doctors d ON a.doctor_id = d.doctor_id
WHERE a.appointment_date = '2026-12-16' AND a.status = 'Scheduled';

-- 4. Database Security: Roles and Privileges
DO $$
BEGIN
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'gmhc_admin') THEN
        CREATE ROLE gmhc_admin WITH LOGIN PASSWORD 'Admin@GMHC2026';
    END IF;
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'gmhc_doctor') THEN
        CREATE ROLE gmhc_doctor WITH LOGIN PASSWORD 'Doctor@GMHC2026';
    END IF;
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'gmhc_receptionist') THEN
        CREATE ROLE gmhc_receptionist WITH LOGIN PASSWORD 'Recep@GMHC2026';
    END IF;
END $$;

-- Admin: Full privileges
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO gmhc_admin;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO gmhc_admin;

-- Doctor: Read patients/appointments, manage consultations & prescriptions
GRANT SELECT ON patients, doctors, appointments TO gmhc_doctor;
GRANT SELECT, INSERT, UPDATE ON consultations, prescriptions TO gmhc_doctor;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO gmhc_doctor;

-- Receptionist: Manage patients, appointments, and billing (no access to clinical prescriptions)
GRANT SELECT, INSERT, UPDATE ON patients, appointments, billing TO gmhc_receptionist;
GRANT SELECT ON doctors TO gmhc_receptionist;
REVOKE ALL ON prescriptions FROM gmhc_receptionist;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO gmhc_receptionist;
