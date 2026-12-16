-- ============================================================================
-- GIKI Medical and Healthcare Centre (GMHC) - Healthcare Management System
-- File: 03_plpgsql.sql
-- Description: PL/pgSQL functions, stored procedures, triggers, and exception handling
-- ============================================================================

-- 1. Trigger Function: Prevent duplicate appointments for the same doctor & time slot
CREATE OR REPLACE FUNCTION fn_prevent_duplicate_appointment()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.status = 'Scheduled' THEN
        IF EXISTS (
            SELECT 1 FROM appointments
            WHERE doctor_id = NEW.doctor_id
              AND appointment_date = NEW.appointment_date
              AND appointment_time = NEW.appointment_time
              AND status = 'Scheduled'
              AND appointment_id <> COALESCE(NEW.appointment_id, -1)
        ) THEN
            RAISE EXCEPTION 'Booking conflict: Doctor ID % already has a scheduled appointment on % at %.',
                NEW.doctor_id, NEW.appointment_date, NEW.appointment_time;
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_prevent_duplicate_appointment ON appointments;
CREATE TRIGGER trg_prevent_duplicate_appointment
BEFORE INSERT OR UPDATE ON appointments
FOR EACH ROW
EXECUTE FUNCTION fn_prevent_duplicate_appointment();

-- 2. Trigger Function: Automatically generate a Pending bill when a consultation is recorded
CREATE OR REPLACE FUNCTION fn_auto_generate_bill()
RETURNS TRIGGER AS $$
DECLARE
    v_fee NUMERIC(10, 2);
BEGIN
    SELECT consultation_fee INTO v_fee
    FROM doctors
    WHERE doctor_id = NEW.doctor_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Doctor ID % not found while generating bill.', NEW.doctor_id;
    END IF;

    INSERT INTO billing (consultation_id, patient_id, consultation_fee, medication_fee, other_charges, payment_status)
    VALUES (NEW.consultation_id, NEW.patient_id, v_fee, 0.00, 0.00, 'Pending')
    ON CONFLICT (consultation_id) DO NOTHING;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_auto_generate_bill ON consultations;
CREATE TRIGGER trg_auto_generate_bill
AFTER INSERT ON consultations
FOR EACH ROW
EXECUTE FUNCTION fn_auto_generate_bill();

-- 3. User-Defined Function: Calculate total paid/pending spend for a patient
CREATE OR REPLACE FUNCTION fn_get_patient_total_spend(p_patient_id INT)
RETURNS NUMERIC(10, 2) AS $$
DECLARE
    v_total NUMERIC(10, 2);
BEGIN
    SELECT COALESCE(SUM(total_amount), 0.00) INTO v_total
    FROM billing
    WHERE patient_id = p_patient_id;

    RETURN v_total;
END;
$$ LANGUAGE plpgsql;

-- 4. Stored Procedure: Process bill payment with exception handling
CREATE OR REPLACE PROCEDURE sp_process_payment(
    p_bill_id INT,
    p_method VARCHAR(30)
)
LANGUAGE plpgsql AS $$
DECLARE
    v_status VARCHAR(20);
BEGIN
    SELECT payment_status INTO v_status
    FROM billing
    WHERE bill_id = p_bill_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Bill ID % does not exist.', p_bill_id;
    END IF;

    IF v_status = 'Paid' THEN
        RAISE NOTICE 'Bill ID % is already marked as Paid.', p_bill_id;
        RETURN;
    END IF;

    UPDATE billing
    SET payment_status = 'Paid',
        payment_method = p_method,
        billed_at = CURRENT_TIMESTAMP
    WHERE bill_id = p_bill_id;

    RAISE NOTICE 'Bill ID % successfully paid via %.', p_bill_id, p_method;
EXCEPTION
    WHEN check_violation THEN
        RAISE EXCEPTION 'Invalid payment method: %. Allowed: Cash, Card, GIKI_Account, Insurance.', p_method;
END;
$$;

-- ============================================================================
-- Verification Queries
-- ============================================================================
-- SELECT fn_get_patient_total_spend(1);
-- CALL sp_process_payment(3, 'Card');
