// ============================================================================
// GIKI Medical and Healthcare Centre (GMHC) - Healthcare Management System
// File: 02_sample_documents.js
// Description: Sample BSON documents logically linked to PostgreSQL records
// ============================================================================

// use gmhc_nosql;

db.consultation_notes.insertMany([
  {
    consultation_id: 1,
    patient_id: 1,
    doctor_id: 1,
    symptoms: ["High Fever", "Sore Throat", "Body Ache"],
    vitals: {
      temperature_f: 101.4,
      blood_pressure: "118/76",
      heart_rate_bpm: 88,
      spo2_percent: 98
    },
    clinical_notes: "Patient presented with 2-day history of sore throat and fever. Tonsils mildly inflamed, no exudate.",
    lab_recommendations: ["CBC", "Throat Swab Culture"],
    created_at: new Date("2026-12-10T09:45:00Z")
  },
  {
    consultation_id: 2,
    patient_id: 2,
    doctor_id: 2,
    symptoms: ["Migraine", "Photophobia", "Fatigue"],
    vitals: {
      temperature_f: 98.6,
      blood_pressure: "112/72",
      heart_rate_bpm: 74,
      spo2_percent: 99
    },
    clinical_notes: "Recurring unilateral headache aggravated by prolonged screen exposure during exam week.",
    lab_recommendations: [],
    created_at: new Date("2026-12-10T10:45:00Z")
  },
  {
    consultation_id: 3,
    patient_id: 3,
    doctor_id: 3,
    symptoms: ["Lower Back Pain", "Muscle Stiffness"],
    vitals: {
      temperature_f: 98.4,
      blood_pressure: "126/82",
      heart_rate_bpm: 76,
      spo2_percent: 98
    },
    clinical_notes: "Localized lumbar tenderness following badminton match. No radiating pain or neurological deficit.",
    lab_recommendations: ["Lumbar Spine X-Ray"],
    created_at: new Date("2026-12-11T11:20:00Z")
  }
]);

db.patient_medical_history.insertMany([
  {
    patient_id: 1,
    allergies: ["Penicillin"],
    chronic_conditions: [],
    past_surgeries: [],
    emergency_contact: { name: "Raza Ahmed", relation: "Father", phone: "0300-8889900" },
    updated_at: new Date("2026-12-10T09:00:00Z")
  },
  {
    patient_id: 2,
    allergies: ["Dust", "Pollen"],
    chronic_conditions: ["Migraine"],
    past_surgeries: [],
    emergency_contact: { name: "Imran Khan", relation: "Father", phone: "0301-7778899" },
    updated_at: new Date("2026-12-10T10:00:00Z")
  },
  {
    patient_id: 3,
    allergies: [],
    chronic_conditions: ["Mild Hypertension"],
    past_surgeries: [{ procedure: "Appendectomy", year: 2015 }],
    emergency_contact: { name: "Sadia Tariq", relation: "Spouse", phone: "0333-6667788" },
    updated_at: new Date("2026-12-11T11:00:00Z")
  }
]);
