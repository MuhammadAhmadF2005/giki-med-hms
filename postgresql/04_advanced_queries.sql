-- ============================================================================
-- GIKI Medical and Healthcare Centre (GMHC) - Healthcare Management System
-- File: 04_advanced_queries.sql
-- Description: Joins, Subqueries, Aggregations, CTEs, and Transactions
-- ============================================================================

-- 1. Multi-table JOIN: Complete patient consultation & billing report
SELECT
    p.giki_id,
    p.full_name AS patient_name,
    p.patient_type,
    d.full_name AS doctor_name,
    d.specialization,
    c.consultation_date,
    c.diagnosis,
    b.total_amount,
    b.payment_status
FROM consultations c
JOIN patients p ON c.patient_id = p.patient_id
JOIN doctors d ON c.doctor_id = d.doctor_id
LEFT JOIN billing b ON c.consultation_id = b.consultation_id
ORDER BY c.consultation_date DESC;

-- 2. Subquery: Patients whose total billing exceeds the average bill amount
SELECT
    p.patient_id,
    p.full_name,
    p.patient_type,
    b.total_amount
FROM patients p
JOIN billing b ON p.patient_id = b.patient_id
WHERE b.total_amount > (
    SELECT AVG(total_amount) FROM billing
);

-- 3. Aggregation: Doctor-wise consultation count and total revenue
SELECT
    d.doctor_id,
    d.full_name AS doctor_name,
    d.specialization,
    COUNT(c.consultation_id) AS total_consultations,
    COALESCE(SUM(b.total_amount), 0.00) AS total_revenue
FROM doctors d
LEFT JOIN consultations c ON d.doctor_id = c.doctor_id
LEFT JOIN billing b ON c.consultation_id = b.consultation_id
GROUP BY d.doctor_id, d.full_name, d.specialization
HAVING COUNT(c.consultation_id) >= 0
ORDER BY total_revenue DESC;

-- 4. CTE (Common Table Expression): Patient visit summary by patient_type
WITH PatientVisitSummary AS (
    SELECT
        p.patient_type,
        COUNT(DISTINCT a.appointment_id) AS total_appointments,
        COUNT(DISTINCT c.consultation_id) AS completed_consultations,
        COALESCE(SUM(b.total_amount), 0.00) AS total_billed
    FROM patients p
    LEFT JOIN appointments a ON p.patient_id = a.patient_id
    LEFT JOIN consultations c ON p.patient_id = c.patient_id
    LEFT JOIN billing b ON c.consultation_id = b.consultation_id
    GROUP BY p.patient_type
)
SELECT
    patient_type,
    total_appointments,
    completed_consultations,
    total_billed,
    ROUND(total_billed / NULLIF(completed_consultations, 0), 2) AS avg_bill_per_visit
FROM PatientVisitSummary
ORDER BY total_billed DESC;

-- 5. Transaction Management: Atomic consultation creation + appointment completion
BEGIN;
    UPDATE appointments
    SET status = 'Completed'
    WHERE appointment_id = 4 AND status = 'Scheduled';

    INSERT INTO consultations (appointment_id, patient_id, doctor_id, diagnosis, treatment_plan, mongo_note_id)
    VALUES (4, 4, 4, 'Contact Dermatitis', 'Topical corticosteroid cream for 7 days', '675f1a2b3c4d5e6f7a8b9c04');
COMMIT;
