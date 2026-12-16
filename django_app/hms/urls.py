from django.urls import path
from . import views

urlpatterns = [
    path("", views.dashboard, name="dashboard"),
    path("patients/", views.patient_list, name="patient_list"),
    path("patients/<int:patient_id>/", views.patient_detail, name="patient_detail"),
    path("appointments/", views.appointment_list, name="appointment_list"),
    path("appointments/<int:appointment_id>/status/<str:new_status>/", views.update_appointment_status, name="update_appointment_status"),
    path("consultations/", views.consultation_list, name="consultation_list"),
    path("billing/", views.billing_list, name="billing_list"),
]
