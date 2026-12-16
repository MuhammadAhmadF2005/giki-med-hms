from datetime import datetime
from django.conf import settings
from pymongo import MongoClient


def get_mongo_db():
    """Return a PyMongo database instance for GMHC NoSQL data."""
    client = MongoClient(settings.MONGO_URI, serverSelectionTimeoutMS=4000)
    return client[settings.MONGO_DB_NAME]


def save_consultation_note(consultation_id, patient_id, doctor_id, symptoms_list, vitals_dict, clinical_notes, labs_list):
    """Insert a semi-structured consultation note into MongoDB and return its string ObjectId."""
    db = get_mongo_db()
    doc = {
        "consultation_id": int(consultation_id),
        "patient_id": int(patient_id),
        "doctor_id": int(doctor_id),
        "symptoms": symptoms_list,
        "vitals": vitals_dict,
        "clinical_notes": clinical_notes,
        "lab_recommendations": labs_list,
        "created_at": datetime.utcnow(),
    }
    result = db.consultation_notes.insert_one(doc)
    return str(result.inserted_id)


def get_patient_mongo_notes(patient_id):
    """Retrieve all consultation notes and medical history for a patient from MongoDB."""
    try:
        db = get_mongo_db()
        notes = list(db.consultation_notes.find({"patient_id": int(patient_id)}).sort("created_at", -1))
        history = db.patient_medical_history.find_one({"patient_id": int(patient_id)})
        return {"notes": notes, "history": history, "error": None}
    except Exception as exc:
        return {"notes": [], "history": None, "error": str(exc)}


def get_top_symptoms_aggregation():
    """Run MongoDB aggregation pipeline to get most common symptoms."""
    try:
        db = get_mongo_db()
        pipeline = [
            {"$unwind": "$symptoms"},
            {"$group": {"_id": "$symptoms", "count": {"$sum": 1}}},
            {"$sort": {"count": -1}},
            {"$limit": 5},
        ]
        return list(db.consultation_notes.aggregate(pipeline))
    except Exception:
        return []
