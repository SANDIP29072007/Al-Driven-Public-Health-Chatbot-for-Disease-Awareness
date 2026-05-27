import os
import sys

# Append parent directories to allow local module resolutions
current_dir = os.path.dirname(os.path.abspath(__file__))
app_dir = os.path.abspath(os.path.join(current_dir, ".."))
sys.path.append(app_dir)

from app.core.rag_engine import RAGEngine
from app.core.response_generator import ResponseGenerator
from app.core.symptom_checker import SymptomChecker
from app.core.vaccination_scheduler import VaccinationScheduler
from app.core.outbreak_alerts import OutbreakAlerts

def run_tests():
    print("==================================================")
    print("STARTING NIROGI BHARAT BACKEND SYSTEM TEST SUITE")
    print("==================================================")

    # Test 1: RAG Engine Indexing & Retrieval
    print("\n[Test 1] Verifying RAG Engine and Cosine Similarity Matching...")
    kb_path = os.path.join(app_dir, "knowledge_base")
    engine = RAGEngine(kb_directory=kb_path)
    
    print(f"-> Successfully loaded {len(engine.documents)} document chunks from Knowledge Base.")
    assert len(engine.documents) > 0, "RAG Error: No documents indexed."
    
    # Test Dengue query
    matches = engine.retrieve("Dengue prevention mosquito breeding sites", top_k=2)
    print(f"-> Query 'Dengue prevention' yielded {len(matches)} matches.")
    assert len(matches) > 0, "RAG Error: Failed to retrieve dengue matches."
    print(f"   Top Match: {matches[0][0]['source']} | Section: {matches[0][0]['section']} (Score: {matches[0][1]:.3f})")

    # Test 2: Response Generator Dual-mode Verification
    print("\n[Test 2] Verifying Response Generator compilation & translations...")
    generator = ResponseGenerator(rag_engine=engine)
    
    # English check
    en_res = generator.generate_response("How to prevent Dengue?", language="en")
    assert "Dengue" in en_res["response"], "Response Error: Dengue response missing English keywords."
    assert "Disclaimer" in en_res["response"] or "disclaimer" in en_res["response"].lower(), "Response Error: Missing clinical warning."
    print("-> English response validated successfully.")

    # Hindi check
    hi_res = generator.generate_response("मलेरिया के लक्षण क्या हैं?", language="hi")
    assert "अस्वीकरण" in hi_res["response"], "Response Error: Hindi response missing disclaimer warning."
    print("-> Hindi translation response validated successfully.")

    # Gujarati check
    gu_res = generator.generate_response("બીસીજી રસી ક્યારે મુકાય?", language="gu")
    assert "અસ્વીકરણ" in gu_res["response"], "Response Error: Gujarati response missing disclaimer warning."
    print("-> Gujarati translation response validated successfully.")

    # Test 3: Symptom Checker Risk Matrix
    print("\n[Test 3] Verifying Symptom Checker Risk Matrix and Triage Scoring...")
    
    # High Risk scenario: Shortness of breath
    high_triage = SymptomChecker.assess_symptoms(
        symptoms={"fever": True, "cough": True, "shortness_of_breath": True},
        severity={"fever": 4, "cough": 3, "shortness_of_breath": 5},
        duration_days=4,
        language="en"
    )
    print(f"-> High Risk Triage Category: {high_triage['risk_level']}")
    assert high_triage["risk_level"] == "High Risk", "Triage Error: Failed to tag shortness of breath as high risk."
    assert len(high_triage["advice"]) > 0, "Triage Error: Advice checklist empty."

    # Medium Risk scenario: Fever + joint pain + duration 4 days
    med_triage = SymptomChecker.assess_symptoms(
        symptoms={"fever": True, "joint_pain": True},
        severity={"fever": 3, "joint_pain": 3},
        duration_days=4,
        language="hi"
    )
    print(f"-> Medium Risk Triage Category: {med_triage['risk_level']}")
    assert med_triage["risk_level"] == "Medium Risk", "Triage Error: Failed to tag fever + joint pain as medium risk."

    # Low Risk scenario: Simple cough
    low_triage = SymptomChecker.assess_symptoms(
        symptoms={"cough": True},
        severity={"cough": 1},
        duration_days=2,
        language="gu"
    )
    print(f"-> Low Risk Triage Category: {low_triage['risk_level']}")
    assert low_triage["risk_level"] == "Low Risk", "Triage Error: Failed to tag simple cough as low risk."

    # Test 4: Childhood Vaccine Date Calculator
    print("\n[Test 4] Verifying Childhood Vaccine Date Calculator (India)...")
    dob = "2026-01-01"
    schedule_en = VaccinationScheduler.calculate_schedule(dob, language="en")
    schedule_hi = VaccinationScheduler.calculate_schedule(dob, language="hi")
    
    assert len(schedule_en) == len(VaccinationScheduler.VACCINES_METADATA), "Scheduler Error: Vaccine list length mismatch."
    
    # BCG (birth)
    bcg = schedule_en[0]
    print(f"-> Birth vaccine BCG recommendation date: {bcg['due_date']} (Target: At Birth)")
    assert bcg["due_date"] == "01 Jan 2026", "Scheduler Error: Due date offset incorrect."
    
    # OPV 1 (6 weeks = +42 days)
    opv1 = schedule_en[3]
    print(f"-> 6-Week vaccine OPV 1 recommendation date: {opv1['due_date']} (Target: 12 Feb 2026)")
    assert opv1["due_date"] == "12 Feb 2026", "Scheduler Error: Due date offset incorrect."
    
    # Check Hindi vaccine translation
    bcg_hi = schedule_hi[0]
    assert bcg_hi["due_age"] == "जन्म के समय", "Scheduler Error: Failed to translate due age to Hindi."
    print("-> Vaccine date calculator and translations validated successfully.")

    # Test 5: Outbreak Tracker Regional Alerts
    print("\n[Test 5] Verifying Outbreak Tracker alerts feed...")
    alerts = OutbreakAlerts.get_alerts(language="gu")
    assert len(alerts) > 0, "Outbreak Error: Active threat alerts empty."
    print(f"-> Retrieved {len(alerts)} localized threat alerts in Gujarati.")
    # Safely print ASCII fields to prevent Windows terminal encoding crashes
    print(f"   Sample Alert ID: {alerts[0]['id']} | Risk Level: {alerts[0]['risk_level']}")

    print("\n==================================================")
    print("SUCCESS: ALL BACKEND BUSINESS ENGINES PASSED VERIFICATION!")
    print("==================================================")

if __name__ == "__main__":
    run_tests()
