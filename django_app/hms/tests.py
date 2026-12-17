from django.test import Client, SimpleTestCase
from django.urls import reverse


class HmsSmokeTests(SimpleTestCase):
    databases = {"default"}

    def setUp(self):
        self.client = Client()

    def test_dashboard_loads(self):
        res = self.client.get(reverse("dashboard"))
        self.assertEqual(res.status_code, 200)
        self.assertContains(res, "Clinical Operations Overview")

    def test_patients_page_loads(self):
        res = self.client.get(reverse("patient_list"))
        self.assertEqual(res.status_code, 200)

    def test_appointments_page_loads(self):
        res = self.client.get(reverse("appointment_list"))
        self.assertEqual(res.status_code, 200)

    def test_consultations_page_loads(self):
        res = self.client.get(reverse("consultation_list"))
        self.assertEqual(res.status_code, 200)

    def test_billing_page_loads(self):
        res = self.client.get(reverse("billing_list"))
        self.assertEqual(res.status_code, 200)
