import re
from typing import Dict, Any, List

class NLPParser:
    """
    Rasa/Dialogflow-style Natural Language Understanding (NLU) Engine.
    Performs token processing, intent classification, and entity extraction 
    across English, Hindi, and Gujarati medical queries.
    """

    # Supported intents mapping
    INTENTS = {
        "TRIAGE_SYMPTOMS": ["triage", "symptom", "pain", "fever", "cough", "breath", "ache", "chills", "bleeding", "लक्षण", "दर्द", "बुखार", "खांसी", "सांस", "લક્ષણ", "દુખાવો", "તાવ", "ખાંસી", "શ્વાસ"],
        "SCHED_VACCINES": ["vaccine", "immunization", "scheduler", "bcg", "opv", "pentavalent", "booster", "shot", "dob", "birthdate", "टीका", "टीकाकरण", "शिशु", "रसी", "રસીકરણ", "જન્મ"],
        "OUTBREAK_ALERT": ["outbreak", "alert", "threat", "epidemic", "zone", "spread", "infection", "चेतावनी", "प्रकोप", "सक्रिय", "ચેતવણી", "ફેલાવો", "ખાબોચિયા"],
        "VIEW_PROFILE": ["profile", "abdm", "record", "health card", "card", "history", "patient", "खाता", "प्रोफाइल", "कार्ड", "રેકોર્ડ", "પ્રોફાઇલ", "કાર્ડ"]
    }

    # Entities matching databases
    DISEASE_KEYWORDS = {
        "dengue": ["dengue", "breakbone", "डेंगू", "डेन्गु", "ડેન્ગ્યુ"],
        "malaria": ["malaria", "anopheles", "मलेरिया", "મેલેરિયા"],
        "covid": ["covid", "corona", "cov-2", "कोविड", "कोरोना", "કોરોના", "કોવિડ"],
        "asthma": ["asthma", "wheeze", "दमा", "अस्थमा", "દમા", "અસ્થમા"],
        "tuberculosis": ["tuberculosis", "tb", "टीबी", "ક્ષય", "ટીબી"]
    }

    SYMPTOM_KEYWORDS = {
        "fever": ["fever", "temperature", "pyrexia", "बुखार", "ताप", "તાવ"],
        "cough": ["cough", "throat", "bronchial", "खांसी", "कफ", "ખાંસી", "કફ"],
        "shortness_of_breath": ["breath", "suffocation", "respiratory", "सांस", "दम", "શ્વાસ"],
        "joint_pain": ["joint", "bone pain", "arthralgia", "जोड़", "हड्डी", "સાંધા", "હાડકા"],
        "rash": ["rash", "skin spot", "erythema", "चकत्ते", "लाल", "ચકામા", "લાલ"]
    }

    GEOGRAPHIC_KEYWORDS = {
        "gujarat": ["gujarat", "gujrat", "ahmedabad", "surat", "gandhinagar", "गुजरात", "ગુજરાત", "અમદાવાદ", "સૂરત"],
        "delhi": ["delhi", "ncr", "delhi-ncr", "दिल्ली", "દિલ્હી"],
        "maharashtra": ["maharashtra", "mumbai", "pune", "महाराष्ट्र", "मुंबई", "મહારાષ્ટ્ર", "મુંબઈ"],
        "rajasthan": ["rajasthan", "jaipur", "राजस्थान", "રાજસ્થાન"]
    }

    @classmethod
    def detect_language(cls, text: str) -> str:
        """Determines the language (en, hi, gu) using Unicode character block checks."""
        # Devanagari range for Hindi: \u0900-\u097F
        if re.search(r'[\u0900-\u097F]', text):
            return "hi"
        # Gujarati range: \u0A80-\u0AFF
        if re.search(r'[\u0A80-\u0AFF]', text):
            return "gu"
        return "en"

    @classmethod
    def parse(cls, query: str) -> Dict[str, Any]:
        """
        Parses a medical text query, returning Intent, Entities, and confidence.
        Mimics Rasa/Dialogflow REST NLU parsing JSON responses.
        """
        clean_query = query.strip().lower()
        lang = cls.detect_language(query)

        # 1. Intent Classification (Score-based token alignment)
        intent_scores = {intent: 0 for intent in cls.INTENTS}
        
        for intent, kw_list in cls.INTENTS.items():
            for kw in kw_list:
                if kw in clean_query:
                    intent_scores[intent] += 1

        best_intent = "GENERAL_QUERIES"
        max_score = 0
        for intent, score in intent_scores.items():
            if score > max_score:
                max_score = score
                best_intent = intent

        # Compute confidence score dynamically (range 0.0 to 1.0)
        confidence = 0.5
        if max_score > 0:
            confidence = min(0.6 + (max_score * 0.1), 0.98)
        else:
            confidence = 0.72  # Baseline standard confidence for generic RAG search

        # 2. Entity Extraction
        extracted_entities = []

        # Find Diseases
        for disease, keywords in cls.DISEASE_KEYWORDS.items():
            for kw in keywords:
                if kw in clean_query:
                    extracted_entities.append({
                        "entity": "disease",
                        "value": disease,
                        "text": kw,
                        "confidence": 0.95
                    })
                    break

        # Find Symptoms
        for symptom, keywords in cls.SYMPTOM_KEYWORDS.items():
            for kw in keywords:
                if kw in clean_query:
                    extracted_entities.append({
                        "entity": "symptom",
                        "value": symptom,
                        "text": kw,
                        "confidence": 0.92
                    })
                    break

        # Find Geographic locations
        for loc, keywords in cls.GEOGRAPHIC_KEYWORDS.items():
            for kw in keywords:
                if kw in clean_query:
                    extracted_entities.append({
                        "entity": "location",
                        "value": loc,
                        "text": kw,
                        "confidence": 0.90
                    })
                    break

        return {
            "query": query,
            "language": lang,
            "intent": {
                "name": best_intent,
                "confidence": confidence
            },
            "entities": extracted_entities,
            "framework_simulator": "Rasa-Dialogflow Native Hybrid"
        }
