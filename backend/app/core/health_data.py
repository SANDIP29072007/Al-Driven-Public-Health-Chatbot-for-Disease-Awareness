from typing import Dict, Any, List
from datetime import datetime

class HealthData:
    """
    ABDM (Ayushman Bharat Digital Mission) Health Record Integration Controller.
    Simulates clinical record lockers, patient cards, and local diagnostic history profiles.
    """

    # Simulated global database state for high-fidelity offline representation
    _PROFILE = {
        "abdm_id": "91-5678-1234-9012",
        "phr_address": "rajeshpatel@abdm",
        "patient_name": "Rajesh Patel",
        "dob": "2020-03-12",
        "gender": "Male",
        "weight_kg": 16.4,
        "height_cm": 104,
        "allergies": ["Penicillin", "Peanut Dust"],
        "active_vaccines": [
            {"name": "BCG", "date_given": "2020-03-12", "status": "Completed"},
            {"name": "Hepatitis B Birth Dose", "date_given": "2020-03-12", "status": "Completed"},
            {"name": "OPV 0", "date_given": "2020-03-12", "status": "Completed"},
            {"name": "Pentavalent 1", "date_given": "2020-04-24", "status": "Completed"},
            {"name": "OPV 1", "date_given": "2020-04-24", "status": "Completed"},
            {"name": "Pentavalent 2", "date_given": "2020-05-22", "status": "Completed"},
            {"name": "OPV 2", "date_given": "2020-05-22", "status": "Completed"}
        ]
    }

    _TRIAGE_LOGS = [
        {
            "timestamp": "2026-05-10T14:22:00",
            "risk_level": "Medium Risk",
            "symptoms_checked": {"fever": True, "joint_pain": True},
            "assessment": "Suspected Dengue/Viral syndrome. Clear warning signs issued for NSAID avoidance.",
            "doctor_assigned": "Dr. Aarav (PHC Gandhinagar)"
        },
        {
            "timestamp": "2026-04-18T09:10:00",
            "risk_level": "Low Risk",
            "symptoms_checked": {"cough": True, "runny_nose": True},
            "assessment": "Mild seasonal respiratory catarrh. Stayed hydrated; home-care recommendation complied.",
            "doctor_assigned": "System AI Triage Triage"
        }
    ]

    @classmethod
    def get_profile(cls) -> Dict[str, Any]:
        """Fetches the synced ABDM Health card profile details."""
        return cls._PROFILE

    @classmethod
    def update_profile(cls, data: Dict[str, Any]) -> Dict[str, Any]:
        """Updates patient record metrics (e.g. weight, height, allergies)."""
        cls._PROFILE.update(data)
        return cls._PROFILE

    @classmethod
    def get_triage_records(cls) -> List[Dict[str, Any]]:
        """Returns historical clinical triage inspections."""
        return cls._TRIAGE_LOGS

    @classmethod
    def log_triage(cls, risk_level: str, symptoms: Dict[str, bool], assessment: str) -> Dict[str, Any]:
        """Logs a new clinical triage assessment to the secure profile locker."""
        log_entry = {
            "timestamp": datetime.now().isoformat(),
            "risk_level": risk_level,
            "symptoms_checked": symptoms,
            "assessment": assessment,
            "doctor_assigned": "Nirogi Bharat AI Triage"
        }
        cls._TRIAGE_LOGS.insert(0, log_entry)
        return log_entry
