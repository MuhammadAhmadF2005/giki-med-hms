from django.db import models


class Patient(models.Model):
    patient_id = models.AutoField(primary_key=True)
    full_name = models.CharField(max_length=100)
    giki_id = models.CharField(max_length=30, unique=True)
    patient_type = models.CharField(max_length=20)
    gender = models.CharField(max_length=15)
    date_of_birth = models.DateField()
    blood_group = models.CharField(max_length=5, null=True, blank=True)
    phone = models.CharField(max_length=20)
    email = models.EmailField(max_length=100, unique=True, null=True, blank=True)
    address = models.TextField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        managed = False
        db_table = "patients"

    def __str__(self):
        return f"{self.full_name} ({self.giki_id})"


class Doctor(models.Model):
    doctor_id = models.AutoField(primary_key=True)
    full_name = models.CharField(max_length=100)
    specialization = models.CharField(max_length=80)
    qualification = models.CharField(max_length=100)
    phone = models.CharField(max_length=20)
    email = models.EmailField(max_length=100, unique=True)
    available_days = models.CharField(max_length=100)
    consultation_fee = models.DecimalField(max_digits=10, decimal_places=2)
    is_active = models.BooleanField(default=True)

    class Meta:
        managed = False
        db_table = "doctors"

    def __str__(self):
        return f"{self.full_name} - {self.specialization}"


class Appointment(models.Model):
    appointment_id = models.AutoField(primary_key=True)
    patient = models.ForeignKey(Patient, on_delete=models.CASCADE, db_column="patient_id")
    doctor = models.ForeignKey(Doctor, on_delete=models.RESTRICT, db_column="doctor_id")
    appointment_date = models.DateField()
    appointment_time = models.TimeField()
    status = models.CharField(max_length=20, default="Scheduled")
    reason = models.TextField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        managed = False
        db_table = "appointments"


class Consultation(models.Model):
    consultation_id = models.AutoField(primary_key=True)
    appointment = models.OneToOneField(Appointment, on_delete=models.SET_NULL, null=True, db_column="appointment_id")
    patient = models.ForeignKey(Patient, on_delete=models.CASCADE, db_column="patient_id")
    doctor = models.ForeignKey(Doctor, on_delete=models.RESTRICT, db_column="doctor_id")
    consultation_date = models.DateTimeField(auto_now_add=True)
    diagnosis = models.CharField(max_length=255)
    treatment_plan = models.TextField()
    mongo_note_id = models.CharField(max_length=50, null=True, blank=True)
    follow_up_date = models.DateField(null=True, blank=True)

    class Meta:
        managed = False
        db_table = "consultations"


class Prescription(models.Model):
    prescription_id = models.AutoField(primary_key=True)
    consultation = models.ForeignKey(Consultation, on_delete=models.CASCADE, db_column="consultation_id")
    patient = models.ForeignKey(Patient, on_delete=models.CASCADE, db_column="patient_id")
    medicine_name = models.CharField(max_length=120)
    dosage = models.CharField(max_length=60)
    frequency = models.CharField(max_length=60)
    duration_days = models.IntegerField()
    instructions = models.TextField(null=True, blank=True)
    issued_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        managed = False
        db_table = "prescriptions"


class Billing(models.Model):
    bill_id = models.AutoField(primary_key=True)
    consultation = models.OneToOneField(Consultation, on_delete=models.CASCADE, db_column="consultation_id")
    patient = models.ForeignKey(Patient, on_delete=models.CASCADE, db_column="patient_id")
    consultation_fee = models.DecimalField(max_digits=10, decimal_places=2, default=0)
    medication_fee = models.DecimalField(max_digits=10, decimal_places=2, default=0)
    other_charges = models.DecimalField(max_digits=10, decimal_places=2, default=0)
    total_amount = models.DecimalField(max_digits=10, decimal_places=2)
    payment_status = models.CharField(max_length=20, default="Pending")
    payment_method = models.CharField(max_length=30, null=True, blank=True)
    billed_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        managed = False
        db_table = "billing"
