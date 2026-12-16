-- ============================================================================
-- GIKI Medical and Healthcare Centre (GMHC) - Healthcare Management System
-- File: 02_sample_data.sql
-- Description: Synthetic sample records for all tables
-- ============================================================================

INSERT INTO patients (full_name, giki_id, patient_type, gender, date_of_birth, blood_group, phone, email, address) VALUES
('Ali Raza', '2024101', 'Student', 'Male', '2004-03-15', 'B+', '0300-1112233', 'u2024101@giki.edu.pk', 'Hostel 4, Room 212, GIKI'),
('Sara Khan', '2023215', 'Student', 'Female', '2003-07-22', 'O+', '0301-2223344', 'u2023215@giki.edu.pk', 'Girls Hostel, Room 105, GIKI'),
('Dr. Tariq Mahmood', 'FAC-042', 'Faculty', 'Male', '1978-11-05', 'A+', '0333-3334455', 'tariq.m@giki.edu.pk', 'Faculty Colony, House 14, GIKI'),
('Ayesha Siddiqui', 'STF-118', 'Staff', 'Female', '1989-01-19', 'AB+', '0321-4445566', 'ayesha.s@giki.edu.pk', 'Staff Quarters, Block B, GIKI'),
('Bilal Ahmed', '2024339', 'Student', 'Male', '2005-05-30', 'O-', '0345-5556677', 'u2024339@giki.edu.pk', 'Hostel 9, Room 304, GIKI'),
('Zainab Fatima', '2022088', 'Student', 'Female', '2002-09-12', 'A-', '0312-6667788', 'u2022088@giki.edu.pk', 'Girls Hostel, Room 208, GIKI');

INSERT INTO doctors (full_name, specialization, qualification, phone, email, available_days, consultation_fee, is_active) VALUES
('Dr. Kamran Qureshi', 'General Physician', 'MBBS, FCPS (Medicine)', '0300-9001122', 'dr.kamran@gmhc.giki.edu.pk', 'Mon-Fri', 500.00, TRUE),
('Dr. Nadia Hussain', 'Internal Medicine', 'MBBS, MRCP', '0300-9002233', 'dr.nadia@gmhc.giki.edu.pk', 'Mon, Wed, Fri', 800.00, TRUE),
('Dr. Usman Farooq', 'Orthopedics', 'MBBS, MS (Ortho)', '0300-9003344', 'dr.usman@gmhc.giki.edu.pk', 'Tue, Thu', 1000.00, TRUE),
('Dr. Hina Malik', 'Dermatology', 'MBBS, FCPS (Derm)', '0300-9004455', 'dr.hina@gmhc.giki.edu.pk', 'Mon, Thu', 900.00, TRUE);

INSERT INTO appointments (patient_id, doctor_id, appointment_date, appointment_time, status, reason) VALUES
(1, 1, '2026-12-10', '09:30:00', 'Completed', 'High fever and sore throat'),
(2, 2, '2026-12-10', '10:30:00', 'Completed', 'Persistent migraine and fatigue'),
(3, 3, '2026-12-11', '11:00:00', 'Completed', 'Lower back pain after sports'),
(4, 4, '2026-12-12', '14:00:00', 'Scheduled', 'Skin rash on forearm'),
(5, 1, '2026-12-16', '10:00:00', 'Scheduled', 'Seasonal flu symptoms'),
(6, 2, '2026-12-16', '11:30:00', 'Cancelled', 'Follow-up checkup');

INSERT INTO consultations (appointment_id, patient_id, doctor_id, consultation_date, diagnosis, treatment_plan, mongo_note_id, follow_up_date) VALUES
(1, 1, 1, '2026-12-10 09:45:00', 'Acute Pharyngitis', 'Rest, warm saline gargles, and prescribed antibiotics', '675f1a2b3c4d5e6f7a8b9c01', '2026-12-17'),
(2, 2, 2, '2026-12-10 10:45:00', 'Tension Migraine', 'Hydration, screen-time reduction, and analgesic therapy', '675f1a2b3c4d5e6f7a8b9c02', '2026-12-24'),
(3, 3, 3, '2026-12-11 11:20:00', 'Lumbar Muscle Strain', 'Physiotherapy exercises and topical anti-inflammatory gel', '675f1a2b3c4d5e6f7a8b9c03', '2026-12-25');

INSERT INTO prescriptions (consultation_id, patient_id, medicine_name, dosage, frequency, duration_days, instructions) VALUES
(1, 1, 'Amoxicillin', '500mg', 'Twice daily', 5, 'Take after meals'),
(1, 1, 'Paracetamol', '500mg', 'Every 6 hours', 3, 'Take if fever exceeds 100F'),
(2, 2, 'Ibuprofen', '400mg', 'Twice daily', 5, 'Take with food'),
(3, 3, 'Diclofenac Gel', 'Topical', 'Three times daily', 7, 'Apply gently on lower back');

INSERT INTO billing (consultation_id, patient_id, consultation_fee, medication_fee, other_charges, payment_status, payment_method) VALUES
(1, 1, 500.00, 350.00, 0.00, 'Paid', 'GIKI_Account'),
(2, 2, 800.00, 200.00, 150.00, 'Paid', 'Cash'),
(3, 3, 1000.00, 450.00, 500.00, 'Pending', 'GIKI_Account');
