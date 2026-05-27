from datetime import datetime, timedelta
from typing import List, Dict, Any

class VaccinationScheduler:
    # Defining national immunization schedule guidelines for India (offset in days from birth)
    VACCINES_METADATA = [
        {
            "name": "BCG",
            "full_name": "Bacillus Calmette-Guérin",
            "days_offset": 0,
            "due_age_en": "At Birth",
            "due_age_hi": "जन्म के समय",
            "due_age_gu": "જન્મ સમયે",
            "prevents_en": "Tuberculosis (TB)",
            "prevents_hi": "तपेदिक (टीबी)",
            "prevents_gu": "ટ્યુબરક્યુલોસિસ (ટીબી)",
            "dosage_en": "0.1 ml, Intradermal (Left Upper Arm)",
            "dosage_hi": "0.1 मिली, त्वचा के भीतर (बाएं ऊपरी हाथ)",
            "dosage_gu": "0.1 મિલી, ત્વચાની અંદર (ડાબો ઉપરનો હાથ)"
        },
        {
            "name": "OPV 0",
            "full_name": "Oral Polio Vaccine (Birth Dose)",
            "days_offset": 0,
            "due_age_en": "At Birth",
            "due_age_hi": "जन्म के समय",
            "due_age_gu": "જન્મ સમયે",
            "prevents_en": "Poliomyelitis (Polio)",
            "prevents_hi": "पोलियोमाइलाइटिस (पोलियो)",
            "prevents_gu": "પોલિયોમાયલેટીસ (પોલિયો)",
            "dosage_en": "2 drops, Oral",
            "dosage_hi": "2 बूंद, मुंह से",
            "dosage_gu": "2 ટીપાં, મોં દ્વારા"
        },
        {
            "name": "Hep B Birth",
            "full_name": "Hepatitis B (Birth Dose)",
            "days_offset": 0,
            "due_age_en": "At Birth",
            "due_age_hi": "जन्म के समय",
            "due_age_gu": "જન્મ સમયે",
            "prevents_en": "Hepatitis B Virus (Liver infection)",
            "prevents_hi": "हेपेटाइटिस बी वायरस (यकृत संक्रमण)",
            "prevents_gu": "હિપેટાઇટિસ બી વાયરસ (યકૃતનો ચેપ)",
            "dosage_en": "0.5 ml, Intramuscular (Anterolateral mid-thigh)",
            "dosage_hi": "0.5 मिली, मांसपेशियों में (जांघ के बाहरी हिस्से में)",
            "dosage_gu": "0.5 મિલી, સ્નાયુની અંદર (સાથળની બહારનો ભાગ)"
        },
        {
            "name": "OPV 1",
            "full_name": "Oral Polio Vaccine 1st Dose",
            "days_offset": 42, # 6 weeks
            "due_age_en": "6 Weeks",
            "due_age_hi": "6 सप्ताह",
            "due_age_gu": "6 અઠવાડિયા",
            "prevents_en": "Poliomyelitis (Polio)",
            "prevents_hi": "पोलियो",
            "prevents_gu": "પોલિયો",
            "dosage_en": "2 drops, Oral",
            "dosage_hi": "2 बूंद, मुंह से",
            "dosage_gu": "2 ટીપાં, મોં દ્વારા"
        },
        {
            "name": "Pentavalent 1",
            "full_name": "Pentavalent Vaccine 1st Dose",
            "days_offset": 42,
            "due_age_en": "6 Weeks",
            "due_age_hi": "6 सप्ताह",
            "due_age_gu": "6 અઠવાડિયા",
            "prevents_en": "Diphtheria, Pertussis, Tetanus, Hepatitis B, Hib",
            "prevents_hi": "डिप्थीरिया, काली खांसी, टिटनेस, हेपेटाइटिस बी, हिब",
            "prevents_gu": "ડિફ્થેરિયા, કાળી ખાંસી, ધનુર, હિપેટાઇટિસ બી, હીબ",
            "dosage_en": "0.5 ml, Intramuscular (Anterolateral mid-thigh)",
            "dosage_hi": "0.5 मिली, मांसपेशियों में",
            "dosage_gu": "0.5 મિલી, સ્નાયુની અંદર"
        },
        {
            "name": "Rotavirus 1",
            "full_name": "Rotavirus Vaccine 1st Dose (RVV 1)",
            "days_offset": 42,
            "due_age_en": "6 Weeks",
            "due_age_hi": "6 सप्ताह",
            "due_age_gu": "6 અઠવાડિયા",
            "prevents_en": "Severe Rotavirus Diarrhea",
            "prevents_hi": "रोटावायरस जनित गंभीर दस्त",
            "prevents_gu": "રોટાવાયરસથી થતા ગંભીર ઝાડા",
            "dosage_en": "5 drops (or 2.5 ml liquid), Oral",
            "dosage_hi": "5 बूंद, मुंह से",
            "dosage_gu": "5 ટીપાં, મોં દ્વારા"
        },
        {
            "name": "f-IPV 1",
            "full_name": "Fractional Inactivated Polio Vaccine 1",
            "days_offset": 42,
            "due_age_en": "6 Weeks",
            "due_age_hi": "6 सप्ताह",
            "due_age_gu": "6 અઠવાડિયા",
            "prevents_en": "Poliomyelitis (Polio booster)",
            "prevents_hi": "पोलियो (अतिरिक्त सुरक्षा)",
            "prevents_gu": "પોલિયો (વધારાની સુરક્ષા)",
            "dosage_en": "0.1 ml, Intradermal (Right Upper Arm)",
            "dosage_hi": "0.1 मिली, त्वचा के भीतर (दाएं ऊपरी हाथ)",
            "dosage_gu": "0.1 મિલી, ત્વચાની અંદર (જમણો ઉપરનો હાથ)"
        },
        {
            "name": "PCV 1",
            "full_name": "Pneumococcal Conjugate Vaccine 1",
            "days_offset": 42,
            "due_age_en": "6 Weeks",
            "due_age_hi": "6 सप्ताह",
            "due_age_gu": "6 અઠવાડિયા",
            "prevents_en": "Pneumococcus Pneumonia & Meningitis",
            "prevents_hi": "न्यूमोकोकल निमोनिया और दिमागी बुखार",
            "prevents_gu": "ન્યુમોકોકલ ન્યુમોનિયા અને મગજનો તાવ",
            "dosage_en": "0.5 ml, Intramuscular (Anterolateral mid-thigh)",
            "dosage_hi": "0.5 मिली, मांसपेशियों में",
            "dosage_gu": "0.5 મિલી, સ્નાયુની અંદર"
        },
        {
            "name": "OPV 2",
            "full_name": "Oral Polio Vaccine 2nd Dose",
            "days_offset": 70, # 10 weeks
            "due_age_en": "10 Weeks",
            "due_age_hi": "10 सप्ताह",
            "due_age_gu": "10 અઠવાડિયા",
            "prevents_en": "Poliomyelitis (Polio)",
            "prevents_hi": "पोलियो",
            "prevents_gu": "પોલિયો",
            "dosage_en": "2 drops, Oral",
            "dosage_hi": "2 बूंद, मुंह से",
            "dosage_gu": "2 ટીપાં, મોં દ્વારા"
        },
        {
            "name": "Pentavalent 2",
            "full_name": "Pentavalent Vaccine 2nd Dose",
            "days_offset": 70,
            "due_age_en": "10 Weeks",
            "due_age_hi": "10 सप्ताह",
            "due_age_gu": "10 અઠવાડિયા",
            "prevents_en": "Diphtheria, Pertussis, Tetanus, Hepatitis B, Hib",
            "prevents_hi": "डिप्थीरिया, काली खांसी, टिटनेस, हेपेटाइटिस बी, हिब",
            "prevents_gu": "ડિફ્થેરિયા, કાળી ખાંસી, ધનુર, હિપેટાઇટિસ બી, હીબ",
            "dosage_en": "0.5 ml, Intramuscular (Anterolateral mid-thigh)",
            "dosage_hi": "0.5 मिली, मांसपेशियों में",
            "dosage_gu": "0.5 મિલી, સ્નાયુની અંદર"
        },
        {
            "name": "Rotavirus 2",
            "full_name": "Rotavirus Vaccine 2nd Dose",
            "days_offset": 70,
            "due_age_en": "10 Weeks",
            "due_age_hi": "10 सप्ताह",
            "due_age_gu": "10 અઠવાડિયા",
            "prevents_en": "Severe Rotavirus Diarrhea",
            "prevents_hi": "रोटावायरस जनित दस्त",
            "prevents_gu": "રોટાવાયરસથી થતા ઝાડા",
            "dosage_en": "5 drops, Oral",
            "dosage_hi": "5 बूंद, मुंह से",
            "dosage_gu": "5 ટીપાં, મોં દ્વારા"
        },
        {
            "name": "OPV 3",
            "full_name": "Oral Polio Vaccine 3rd Dose",
            "days_offset": 98, # 14 weeks
            "due_age_en": "14 Weeks",
            "due_age_hi": "14 सप्ताह",
            "due_age_gu": "14 અઠવાડિયા",
            "prevents_en": "Poliomyelitis (Polio)",
            "prevents_hi": "पोलियो",
            "prevents_gu": "પોલિયો",
            "dosage_en": "2 drops, Oral",
            "dosage_hi": "2 बूंद, मुंह से",
            "dosage_gu": "2 ટીપાં, મોં દ્વારા"
        },
        {
            "name": "Pentavalent 3",
            "full_name": "Pentavalent Vaccine 3rd Dose",
            "days_offset": 98,
            "due_age_en": "14 Weeks",
            "due_age_hi": "14 सप्ताह",
            "due_age_gu": "14 અઠવાડિયા",
            "prevents_en": "Diphtheria, Pertussis, Tetanus, Hepatitis B, Hib",
            "prevents_hi": "डिप्थीरिया, काली खांसी, टिटनेस, हेपेटाइटिस बी, हिब",
            "prevents_gu": "ડિફ્થેરિયા, કાળી ખાંસી, ધનુર, હિપેટાઇટિસ બી, હીબ",
            "dosage_en": "0.5 ml, Intramuscular (Anterolateral mid-thigh)",
            "dosage_hi": "0.5 मिली, मांसपेशियों में",
            "dosage_gu": "0.5 મિલી, સ્નાયુની અંદર"
        },
        {
            "name": "Rotavirus 3",
            "full_name": "Rotavirus Vaccine 3rd Dose",
            "days_offset": 98,
            "due_age_en": "14 Weeks",
            "due_age_hi": "14 सप्ताह",
            "due_age_gu": "14 અઠવાડિયા",
            "prevents_en": "Severe Rotavirus Diarrhea",
            "prevents_hi": "रोटावायरस जनित दस्त",
            "prevents_gu": "રોટાવાયરસથી થતા ઝાડા",
            "dosage_en": "5 drops, Oral",
            "dosage_hi": "5 बूंद, मुंह से",
            "dosage_gu": "5 ટીપાં, મોં દ્વારા"
        },
        {
            "name": "f-IPV 2",
            "full_name": "Fractional Inactivated Polio Vaccine 2",
            "days_offset": 98,
            "due_age_en": "14 Weeks",
            "due_age_hi": "14 सप्ताह",
            "due_age_gu": "14 અઠવાડિયા",
            "prevents_en": "Poliomyelitis (Polio booster)",
            "prevents_hi": "पोलियो (अतिरिक्त सुरक्षा)",
            "prevents_gu": "પોલિયો (વધારાની સુરક્ષા)",
            "dosage_en": "0.1 ml, Intradermal (Right Upper Arm)",
            "dosage_hi": "0.1 मिली, त्वचा के भीतर",
            "dosage_gu": "0.1 મિલી, ત્વચાની અંદર"
        },
        {
            "name": "PCV 2",
            "full_name": "Pneumococcal Conjugate Vaccine 2",
            "days_offset": 98,
            "due_age_en": "14 Weeks",
            "due_age_hi": "14 सप्ताह",
            "due_age_gu": "14 અઠવાડિયા",
            "prevents_en": "Pneumococcus Pneumonia & Meningitis",
            "prevents_hi": "न्यूमोकोकल निमोनिया",
            "prevents_gu": "ન્યુમોકોકલ ન્યુમોનિયા",
            "dosage_en": "0.5 ml, Intramuscular (Anterolateral mid-thigh)",
            "dosage_hi": "0.5 मिली, मांसपेशियों में",
            "dosage_gu": "0.5 મિલી, સ્નાયુની અંદર"
        },
        {
            "name": "MR 1",
            "full_name": "Measles & Rubella 1st Dose",
            "days_offset": 270, # 9 months
            "due_age_en": "9 Months",
            "due_age_hi": "9 महीने",
            "due_age_gu": "9 મહિના",
            "prevents_en": "Measles and Rubella (German Measles)",
            "prevents_hi": "खसरा और रूबेला",
            "prevents_gu": "ઓરી અને રૂબેલા",
            "dosage_en": "0.5 ml, Subcutaneous (Right Upper Arm)",
            "dosage_hi": "0.5 मिली, त्वचा के ठीक नीचे (दाएं ऊपरी हाथ)",
            "dosage_gu": "0.5 મિલી, ત્વચાની નીચે (જમણો ઉપરનો હાથ)"
        },
        {
            "name": "PCV Booster",
            "full_name": "Pneumococcal Conjugate Vaccine Booster",
            "days_offset": 270,
            "due_age_en": "9 Months",
            "due_age_hi": "9 महीने",
            "due_age_gu": "9 મહિના",
            "prevents_en": "Pneumococcal Pneumonia Reinforcement",
            "prevents_hi": "न्यूमोकोकल निमोनिया (अतिरिक्त सुरक्षा)",
            "prevents_gu": "ન્યુમોકોકલ ન્યુમોનિયા (વધારાની સુરક્ષા)",
            "dosage_en": "0.5 ml, Intramuscular (Anterolateral mid-thigh)",
            "dosage_hi": "0.5 मिली, मांसपेशियों में",
            "dosage_gu": "0.5 મિલી, સ્નાયુની અંદર"
        },
        {
            "name": "Vit A 1",
            "full_name": "Vitamin A 1st Dose",
            "days_offset": 270,
            "due_age_en": "9 Months",
            "due_age_hi": "9 महीने",
            "due_age_gu": "9 મહિના",
            "prevents_en": "Vitamin A Deficiency & Night Blindness",
            "prevents_hi": "विटामिन ए की कमी और रतौंधी",
            "prevents_gu": "વિટામિન એ ની ઉણપ અને રતાંધળાપણું",
            "dosage_en": "1 ml (1 lakh IU), Oral with MR 1",
            "dosage_hi": "1 मिली (1 लाख IU), मुंह से (MR 1 के साथ)",
            "dosage_gu": "1 મિલી (1 લાખ IU), મોં દ્વારા (MR 1 સાથે)"
        },
        {
            "name": "MR 2",
            "full_name": "Measles & Rubella 2nd Dose",
            "days_offset": 480, # 16 months
            "due_age_en": "16-24 Months",
            "due_age_hi": "16-24 महीने",
            "due_age_gu": "16-24 મહિના",
            "prevents_en": "Measles and Rubella Booster",
            "prevents_hi": "खसरा और रूबेला",
            "prevents_gu": "ઓરી અને રૂબેલા",
            "dosage_en": "0.5 ml, Subcutaneous (Right Upper Arm)",
            "dosage_hi": "0.5 मिली, त्वचा के ठीक नीचे (दाएं ऊपरी हाथ)",
            "dosage_gu": "0.5 મિલી, ત્વચાની નીચે (જમણો ઉપરનો હાથ)"
        },
        {
            "name": "DPT Booster 1",
            "full_name": "Diphtheria, Pertussis & Tetanus Booster 1",
            "days_offset": 480,
            "due_age_en": "16-24 Months",
            "due_age_hi": "16-24 महीने",
            "due_age_gu": "16-24 મહિના",
            "prevents_en": "Diphtheria, Whooping Cough, Tetanus",
            "prevents_hi": "डिप्थीरिया, काली खांसी, टिटनेस",
            "prevents_gu": "ડિફ્થેરિયા, કાળી ખાંસી, ધનુર",
            "dosage_en": "0.5 ml, Intramuscular (Anterolateral mid-thigh)",
            "dosage_hi": "0.5 मिली, मांसपेशियों में",
            "dosage_gu": "0.5 મિલી, સ્નાયુની અંદર"
        },
        {
            "name": "DPT Booster 2",
            "full_name": "Diphtheria, Pertussis & Tetanus Booster 2",
            "days_offset": 1825, # 5 years
            "due_age_en": "5-6 Years",
            "due_age_hi": "5-6 वर्ष",
            "due_age_gu": "5-6 વર્ષ",
            "prevents_en": "Diphtheria, Whooping Cough, Tetanus Reinforcement",
            "prevents_hi": "डिप्थीरिया, काली खांसी, टिटनेस",
            "prevents_gu": "ડિફ્થેરિયા, કાળી ખાંસી, ધનુર",
            "dosage_en": "0.5 ml, Intramuscular (Left Upper Arm)",
            "dosage_hi": "0.5 मिली, मांसपेशियों में (बाएं ऊपरी हाथ)",
            "dosage_gu": "0.5 મિલી, સ્નાયુની અંદર (ડાબો ઉપરનો હાથ)"
        },
        {
            "name": "Td 10",
            "full_name": "Tetanus & Adult Diphtheria Booster (10y)",
            "days_offset": 3650, # 10 years
            "due_age_en": "10 Years",
            "due_age_hi": "10 वर्ष",
            "due_age_gu": "10 વર્ષ",
            "prevents_en": "Tetanus and Diphtheria",
            "prevents_hi": "टिटनेस और डिप्थीरिया (वयस्क खुराक)",
            "prevents_gu": "ધનુર અને ડિફ્થેરિયા (પુખ્ત ડોઝ)",
            "dosage_en": "0.5 ml, Intramuscular (Upper Arm)",
            "dosage_hi": "0.5 मिली, मांसपेशियों में (ऊपरी हाथ)",
            "dosage_gu": "0.5 મિલી, સ્નાયુની અંદર (ઉપરનો હાથ)"
        },
        {
            "name": "Td 16",
            "full_name": "Tetanus & Adult Diphtheria Booster (16y)",
            "days_offset": 5840, # 16 years
            "due_age_en": "16 Years",
            "due_age_hi": "16 वर्ष",
            "due_age_gu": "16 વર્ષ",
            "prevents_en": "Tetanus and Diphtheria",
            "prevents_hi": "टिटनेस और डिप्थीरिया (वयस्क खुराक)",
            "prevents_gu": "ધનુર અને ડિફ્થેરિયા (પુખ્ત ડોઝ)",
            "dosage_en": "0.5 ml, Intramuscular (Upper Arm)",
            "dosage_hi": "0.5 मिली, मांसपेशियों में (ऊपरी हाथ)",
            "dosage_gu": "0.5 મિલી, સ્નાયુની અંદર (ઉપરનો હાથ)"
        }
    ]

    @classmethod
    def calculate_schedule(cls, birth_date_str: str, language: str = "en") -> List[Dict[str, Any]]:
        """
        Parses a birth date string 'YYYY-MM-DD' and computes corresponding dates
        for vaccines in the National Immunization Schedule of India.
        """
        try:
            birth_date = datetime.strptime(birth_date_str, "%Y-%m-%d")
        except ValueError:
            # Fallback to current date if parsing fails
            birth_date = datetime.now()

        calculated_schedule = []

        for item in cls.VACCINES_METADATA:
            due_date = birth_date + timedelta(days=item["days_offset"])
            
            # Format due date nicely
            # Example: '24 Jun 2026' or local language translations if helpful
            date_formatted = due_date.strftime("%d %b %Y")

            # Localize names and parameters
            if language == "hi":
                due_age = item["due_age_hi"]
                prevents = item["prevents_hi"]
                dosage_route = item["dosage_hi"]
            elif language == "gu":
                due_age = item["due_age_gu"]
                prevents = item["prevents_gu"]
                dosage_route = item["dosage_gu"]
            else:
                due_age = item["due_age_en"]
                prevents = item["prevents_en"]
                dosage_route = item["dosage_en"]

            calculated_schedule.append({
                "name": item["name"],
                "full_name": item["full_name"],
                "due_age": due_age,
                "due_date": date_formatted,
                "prevents": prevents,
                "dosage_route": dosage_route
            })

        return calculated_schedule
