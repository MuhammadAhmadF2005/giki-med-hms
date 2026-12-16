// ============================================================================
// GIKI Medical and Healthcare Centre (GMHC) - Healthcare Management System
// File: 01_schema_validation.js
// Description: MongoDB database & collections with $jsonSchema validation
// ============================================================================

// use gmhc_nosql;

db.createCollection("consultation_notes", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["consultation_id", "patient_id", "doctor_id", "symptoms", "vitals", "clinical_notes", "created_at"],
      properties: {
        consultation_id: {
          bsonType: "int",
          description: "Logical FK referencing PostgreSQL consultations.consultation_id"
        },
        patient_id: {
          bsonType: "int",
          description: "Logical FK referencing PostgreSQL patients.patient_id"
        },
        doctor_id: {
          bsonType: "int",
          description: "Logical FK referencing PostgreSQL doctors.doctor_id"
        },
        symptoms: {
          bsonType: "array",
          minItems: 1,
          items: { bsonType: "string" }
        },
        vitals: {
          bsonType: "object",
          required: ["temperature_f", "blood_pressure", "heart_rate_bpm"],
          properties: {
            temperature_f: { bsonType: ["double", "int"] },
            blood_pressure: { bsonType: "string" },
            heart_rate_bpm: { bsonType: "int" },
            spo2_percent: { bsonType: "int" }
          }
        },
        clinical_notes: { bsonType: "string" },
        lab_recommendations: {
          bsonType: "array",
          items: { bsonType: "string" }
        },
        created_at: { bsonType: "date" }
      }
    }
  },
  validationLevel: "strict",
  validationAction: "error"
});

db.createCollection("patient_medical_history", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["patient_id", "allergies", "chronic_conditions", "updated_at"],
      properties: {
        patient_id: {
          bsonType: "int",
          description: "Logical FK referencing PostgreSQL patients.patient_id"
        },
        allergies: {
          bsonType: "array",
          items: { bsonType: "string" }
        },
        chronic_conditions: {
          bsonType: "array",
          items: { bsonType: "string" }
        },
        past_surgeries: {
          bsonType: "array",
          items: {
            bsonType: "object",
            required: ["procedure", "year"],
            properties: {
              procedure: { bsonType: "string" },
              year: { bsonType: "int" }
            }
          }
        },
        emergency_contact: {
          bsonType: "object",
          properties: {
            name: { bsonType: "string" },
            relation: { bsonType: "string" },
            phone: { bsonType: "string" }
          }
        },
        updated_at: { bsonType: "date" }
      }
    }
  },
  validationLevel: "strict",
  validationAction: "error"
});
