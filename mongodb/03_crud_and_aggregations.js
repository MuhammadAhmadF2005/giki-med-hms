// ============================================================================
// GIKI Medical and Healthcare Centre (GMHC) - Healthcare Management System
// File: 03_crud_and_aggregations.js
// Description: CRUD operations and Aggregation Pipelines
// ============================================================================

// use gmhc_nosql;

// 1. CREATE (Insert)
db.consultation_notes.insertOne({
  consultation_id: 4,
  patient_id: 4,
  doctor_id: 4,
  symptoms: ["Skin Rash", "Itching"],
  vitals: {
    temperature_f: 98.5,
    blood_pressure: "120/78",
    heart_rate_bpm: 72,
    spo2_percent: 99
  },
  clinical_notes: "Erythematous patch on left forearm, likely contact dermatitis.",
  lab_recommendations: ["Allergy Patch Test"],
  created_at: new Date()
});

// 2. READ (Find)
db.consultation_notes.find({ patient_id: 1 }).pretty();

// 3. UPDATE
db.patient_medical_history.updateOne(
  { patient_id: 1 },
  {
    $addToSet: { allergies: "Sulfa Drugs" },
    $set: { updated_at: new Date() }
  }
);

// 4. DELETE
db.consultation_notes.deleteOne({ consultation_id: 4 });

// 5. AGGREGATION PIPELINE 1: Most Common Symptoms Across GMHC
db.consultation_notes.aggregate([
  { $unwind: "$symptoms" },
  {
    $group: {
      _id: "$symptoms",
      occurrence_count: { $sum: 1 },
      avg_temp_f: { $avg: "$vitals.temperature_f" }
    }
  },
  { $sort: { occurrence_count: -1 } }
]);

// 6. AGGREGATION PIPELINE 2: Doctor-wise Consultation Notes & Lab Recommendations
db.consultation_notes.aggregate([
  {
    $group: {
      _id: "$doctor_id",
      total_notes: { $sum: 1 },
      avg_heart_rate: { $avg: "$vitals.heart_rate_bpm" },
      all_labs_ordered: { $push: "$lab_recommendations" }
    }
  },
  { $sort: { total_notes: -1 } }
]);
