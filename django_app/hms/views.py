from datetime import date
from django.contrib import messages
from django.db import IntegrityError, DatabaseError, transaction
from django.db.models import Sum
from django.shortcuts import get_object_or_404, redirect, render
from django.views.decorators.http import require_http_methods

from .models import Appointment, Billing, Consultation, Doctor, Patient, Prescription
from .mongo_client import (
    get_patient_mongo_notes,
    get_top_symptoms_aggregation,
    save_consultation_note,
)


def dashboard(request):
    context = {
        "total_patients": Patient.objects.count(),
        "total_doctors": Doctor.objects.filter(is_active=True).count(),
        "scheduled_appointments": Appointment.objects.filter(status="Scheduled").count(),
        "total_revenue": Billing.objects.filter(payment_status="Paid").aggregate(Sum("total_amount"))["total_amount__sum"] or 0,
        "recent_appointments": Appointment.objects.select_related("patient", "doctor").order_by("-appointment_date", "-appointment_time")[:5],
        "top_symptoms": get_top_symptoms_aggregation(),
    }
    return render(request, "hms/dashboard.html", context)


@require_http_methods(["GET", "POST"])
def patient_list(request):
    if request.method == "POST":
        try:
            dob = date.fromisoformat(request.POST["date_of_birth"])
            if dob >= date.today():
                messages.error(request, "Invalid Date of Birth: DOB must be in the past.")
                return redirect("patient_list")

            Patient.objects.create(
                full_name=request.POST["full_name"],
                giki_id=request.POST["giki_id"],
                patient_type=request.POST["patient_type"],
                gender=request.POST["gender"],
                date_of_birth=request.POST["date_of_birth"],
                blood_group=request.POST.get("blood_group") or None,
                phone=request.POST["phone"],
                email=request.POST.get("email") or None,
                address=request.POST.get("address", ""),
            )
            messages.success(request, "Patient registered successfully.")
        except (IntegrityError, DatabaseError) as exc:
            messages.error(request, f"Database error: {exc}")
        return redirect("patient_list")

    patients = Patient.objects.all().order_by("-patient_id")
    return render(request, "hms/patients.html", {"patients": patients})


def patient_detail(request, patient_id):
    patient = get_object_or_404(Patient, patient_id=patient_id)
    consultations = Consultation.objects.filter(patient=patient).select_related("doctor").order_by("-consultation_date")
    mongo_data = get_patient_mongo_notes(patient_id)
    return render(request, "hms/patient_detail.html", {
        "patient": patient,
        "consultations": consultations,
        "mongo_notes": mongo_data["notes"],
        "mongo_history": mongo_data["history"],
        "mongo_error": mongo_data["error"],
    })


@require_http_methods(["GET", "POST"])
def appointment_list(request):
    if request.method == "POST":
        try:
            appt_date = date.fromisoformat(request.POST["appointment_date"])
            if appt_date < date.today():
                messages.error(request, "Invalid Appointment Date: Cannot schedule an appointment in the past.")
                return redirect("appointment_list")

            Appointment.objects.create(
                patient_id=request.POST["patient_id"],
                doctor_id=request.POST["doctor_id"],
                appointment_date=request.POST["appointment_date"],
                appointment_time=request.POST["appointment_time"],
                reason=request.POST.get("reason", ""),
                status="Scheduled",
            )
            messages.success(request, "Appointment scheduled successfully.")
        except DatabaseError as exc:
            messages.error(request, f"Scheduling failed: {exc}")
        return redirect("appointment_list")

    appointments = Appointment.objects.select_related("patient", "doctor").order_by("-appointment_date", "-appointment_time")
    patients = Patient.objects.all().order_by("full_name")
    doctors = Doctor.objects.filter(is_active=True).order_by("full_name")
    return render(request, "hms/appointments.html", {
        "appointments": appointments,
        "patients": patients,
        "doctors": doctors,
    })


def update_appointment_status(request, appointment_id, new_status):
    appt = get_object_or_404(Appointment, appointment_id=appointment_id)
    if new_status in ("Scheduled", "Completed", "Cancelled"):
        appt.status = new_status
        appt.save(update_fields=["status"])
        messages.success(request, f"Appointment #{appointment_id} marked as {new_status}.")
    return redirect("appointment_list")


def consultation_list(request):
    if request.method == "POST":
        try:
            with transaction.atomic():
                appt_id = request.POST.get("appointment_id") or None
                patient_id = request.POST["patient_id"]
                doctor_id = request.POST["doctor_id"]

                consultation = Consultation.objects.create(
                    appointment_id=appt_id,
                    patient_id=patient_id,
                    doctor_id=doctor_id,
                    diagnosis=request.POST["diagnosis"],
                    treatment_plan=request.POST["treatment_plan"],
                    follow_up_date=request.POST.get("follow_up_date") or None,
                )

                if appt_id:
                    Appointment.objects.filter(appointment_id=appt_id).update(status="Completed")

                temp_f = float(request.POST.get("temperature_f", 98.6))
                hr_bpm = int(request.POST.get("heart_rate_bpm", 75))
                if not (90.0 <= temp_f <= 110.0) or not (30 <= hr_bpm <= 220):
                    messages.error(request, "Invalid Vitals: Temperature must be 90-110 F and Heart Rate 30-220 bpm.")
                    return redirect("consultation_list")

                symptoms = [s.strip() for s in request.POST.get("symptoms", "").split(",") if s.strip()]
                vitals = {
                    "temperature_f": temp_f,
                    "blood_pressure": request.POST.get("blood_pressure", "120/80"),
                    "heart_rate_bpm": hr_bpm,
                    "spo2_percent": int(request.POST.get("spo2_percent", 98)),
                }
                labs = [l.strip() for l in request.POST.get("lab_recommendations", "").split(",") if l.strip()]

                try:
                    mongo_id = save_consultation_note(
                        consultation.consultation_id,
                        patient_id,
                        doctor_id,
                        symptoms or ["General Checkup"],
                        vitals,
                        request.POST.get("clinical_notes", ""),
                        labs,
                    )
                    consultation.mongo_note_id = mongo_id
                    consultation.save(update_fields=["mongo_note_id"])
                except Exception as mongo_exc:
                    messages.warning(request, f"Saved to PostgreSQL, but MongoDB Atlas sync failed: {mongo_exc}")

            messages.success(request, "Consultation recorded (PostgreSQL + MongoDB).")
        except DatabaseError as exc:
            messages.error(request, f"Error recording consultation: {exc}")
        return redirect("consultation_list")

    consultations = Consultation.objects.select_related("patient", "doctor").order_by("-consultation_date")
    scheduled_appts = Appointment.objects.filter(status="Scheduled").select_related("patient", "doctor")
    patients = Patient.objects.all().order_by("full_name")
    doctors = Doctor.objects.filter(is_active=True).order_by("full_name")
    return render(request, "hms/consultations.html", {
        "consultations": consultations,
        "scheduled_appts": scheduled_appts,
        "patients": patients,
        "doctors": doctors,
    })


def billing_list(request):
    if request.method == "POST":
        bill_id = request.POST["bill_id"]
        method = request.POST["payment_method"]
        bill = get_object_or_404(Billing, bill_id=bill_id)
        bill.payment_status = "Paid"
        bill.payment_method = method
        bill.save(update_fields=["payment_status", "payment_method"])
        messages.success(request, f"Bill #{bill_id} marked as Paid via {method}.")
        return redirect("billing_list")

    bills = Billing.objects.select_related("patient", "consultation").order_by("-billed_at")
    return render(request, "hms/billing.html", {"bills": bills})
