from typing import Dict, Any, List

class SymptomChecker:
    @staticmethod
    def assess_symptoms(symptoms: Dict[str, bool], severity: Dict[str, int], duration_days: int, language: str = "en") -> Dict[str, Any]:
        """
        Assesses a set of symptoms and categorizes the patient's condition into:
        'High Risk', 'Medium Risk', or 'Low Risk'.
        Generates localized medical suggestions, assessments, and warnings.
        """
        # Lowercase keys for standardized matching
        symptoms_clean = {k.lower().strip(): v for k, v in symptoms.items()}
        severity_clean = {k.lower().strip(): int(v) for k, v in severity.items()}

        active_symptoms = [s for s, present in symptoms_clean.items() if present]

        # Clinical indicators
        has_fever = symptoms_clean.get("fever", False)
        has_cough = symptoms_clean.get("cough", False)
        has_shortness_of_breath = symptoms_clean.get("shortness_of_breath", False) or symptoms_clean.get("breathing_difficulty", False)
        has_chest_pain = symptoms_clean.get("chest_pain", False)
        has_chills = symptoms_clean.get("chills", False) or symptoms_clean.get("shaking_chills", False)
        has_rash = symptoms_clean.get("rash", False) or symptoms_clean.get("skin_rash", False)
        has_joint_pain = symptoms_clean.get("joint_pain", False) or symptoms_clean.get("severe_joint_pain", False)
        has_headache = symptoms_clean.get("headache", False)
        has_vomiting = symptoms_clean.get("vomiting", False) or symptoms_clean.get("nausea", False)
        has_bleeding = symptoms_clean.get("bleeding", False) or symptoms_clean.get("gum_bleeding", False)
        has_confusion = symptoms_clean.get("confusion", False) or symptoms_clean.get("extreme_fatigue", False)

        # Check maximum severity
        max_severity = 0
        for sym in active_symptoms:
            max_severity = max(max_severity, severity_clean.get(sym, 1))

        # Triage Logic
        # 1. High Risk Category
        if (
            has_shortness_of_breath or 
            has_chest_pain or 
            has_bleeding or 
            has_confusion or 
            (has_fever and duration_days >= 7) or
            max_severity >= 5
        ):
            risk_level = "High Risk"
        # 2. Medium Risk Category
        elif (
            (has_fever and (has_chills or has_rash or has_joint_pain or has_vomiting)) or
            (has_fever and duration_days >= 3) or
            max_severity >= 3 or
            len(active_symptoms) >= 4
        ):
            risk_level = "Medium Risk"
        # 3. Low Risk Category
        else:
            risk_level = "Low Risk"

        # Content Generation depending on language
        if language == "hi":
            disclaimer = (
                "महत्वपूर्ण सूचना: यह लक्षण जांचकर्ता केवल शैक्षिक उद्देश्यों के लिए है। यह पेशेवर चिकित्सा "
                "सलाह, निदान या उपचार का विकल्प नहीं है। गंभीर लक्षणों के मामले में तुरंत डॉक्टर से संपर्क करें।"
            )
            if risk_level == "High Risk":
                assessment = "आपके लक्षण गंभीर हैं और किसी गंभीर संक्रमण या श्वसन संबंधी समस्या का संकेत हो सकते हैं।"
                advice = [
                    "बिना किसी देरी के निकटतम अस्पताल या डॉक्टर से संपर्क करें।",
                    "यदि सांस लेने में कठिनाई हो रही है, तो तत्काल ऑक्सीजन स्तर (SpO2) की जांच करें।",
                    "अपने आप कोई भारी दवा या एंटीबायोटिक न लें।",
                    "आराम करें और लगातार पानी, ओआरएस (ORS) या तरल पदार्थ पीते रहें।"
                ]
            elif risk_level == "Medium Risk":
                assessment = "आपके लक्षणों (जैसे बुखार के साथ जोड़ों में दर्द, ठंड लगना या चकत्ते) के लिए चिकित्सकीय मूल्यांकन की आवश्यकता है।"
                advice = [
                    "24 घंटे के भीतर एक सामान्य चिकित्सक (General Physician) से परामर्श लें।",
                    "मच्छर जनित बीमारियों (जैसे डेंगू या मलेरिया) की जांच के लिए डॉक्टर की सलाह पर रक्त परीक्षण करवाएं।",
                    "बुखार के लिए केवल डॉक्टर की सलाह पर पैरासिटामोल लें। एस्पिरिन या आईबुप्रोफेन से बचें।",
                    "पर्याप्त आराम करें और नारियल पानी या ओआरएस का सेवन करें।"
                ]
            else:
                assessment = "आपके लक्षण सामान्य सर्दी-जुकाम या हल्के संक्रमण से मेल खाते हैं। हालांकि, स्थिति पर नजर रखें।"
                advice = [
                    "घर पर रहकर पर्याप्त आराम करें और गुनगुना पानी पिएं।",
                    "भाप लें और गले में खराश के लिए नमक के पानी से गरारे करें।",
                    "यदि बुखार 3 दिन से अधिक समय तक बना रहता है या लक्षण बढ़ते हैं, तो डॉक्टर से संपर्क करें।"
                ]
        
        elif language == "gu":
            disclaimer = (
                "મહત્વપૂર્ણ સૂચના: આ લક્ષણ તપાસકર્તા માત્ર શૈક્ષણિક હેતુઓ માટે છે. તે વ્યાવસાયિક તબીબી "
                "સલાહ, નિદાન અથવા સારવારનો વિકલ્પ નથી. ગંભીર લક્ષણોના કિસ્સામાં તરત જ ડૉક્ટરનો સંપર્ક કરો."
            )
            if risk_level == "High Risk":
                assessment = "તમારા લક્ષણો ગંભીર છે અને તે કોઈ ગંભીર ચેપ અથવા શ્વસનની તકલીફ સૂચવી શકે છે."
                advice = [
                    "કોઈપણ વિલંબ વગર નજીકની હોસ્પિટલ અથવા ડૉક્ટરનો સંપર્ક કરો.",
                    "જો શ્વાસ લેવામાં તકલીફ થતી હોય, તો તરત જ ઓક્સિજન લેવલ (SpO2) ચેક કરો.",
                    "ડૉક્ટરની સલાહ વગર કોઈ ભારે દવાઓ કે એન્ટિબાયોટિક્સ ન લેશો.",
                    "પૂરતો આરામ કરો અને પાણી, ઓઆરએસ (ORS) કે પ્રવાહી લેતા રહો."
                ]
            elif risk_level == "Medium Risk":
                assessment = "તમારા લક્ષણો (જેમ કે તાવ સાથે સાંધાનો દુખાવો, ઠંડી લાગવી અથવા ચકામા) તબીબી મૂલ્યાંકનની જરૂરિયાત દર્શાવે છે."
                advice = [
                    "24 કલાકની અંદર જનરલ ફિઝિશિયનનો સંપર્ક કરી તબીબી સલાહ લો.",
                    "ડેન્ગ્યુ કે મેલેરિયા જેવા મચ્છરજનિત રોગોની તપાસ માટે ડૉક્ટરની સલાહ મુજબ લોહીનો ટેસ્ટ કરાવો.",
                    "તાવ માટે માત્ર પેરાસીટામોલ લો. એસ્પિરિન કે આઈબુપ્રોફેન લેવાનું ટાળો.",
                    "પુષ્કળ પ્રમાણમાં પ્રવાહી (નાળિયેર પાણી, ઓઆરએસ) નું સેવન કરો."
                ]
            else:
                assessment = "તમારા લક્ષણો સામાન્ય શરદી અથવા હળવા ચેપ જેવા લાગે છે. તેમ છતાં, તમારા સ્વાસ્થ્ય પર નજર રાખો."
                advice = [
                    "ઘરે રહીને પૂરતો આરામ કરો અને હૂંફાળું પાણી પીવો.",
                    "નાસ લો અને ગળાની ખરાશ માટે નવશેકા મીઠાવાળા પાણીના કોગળા કરો.",
                    "જો તાવ 3 દિવસથી વધુ સમય સુધી રહે અથવા લક્ષણો વધે, તો ડૉક્ટરનો સંપર્ક કરો."
                ]
        
        else: # Default English
            disclaimer = (
                "IMPORTANT NOTICE: This symptom checker is for educational purposes only. It is not a substitute "
                "for professional medical advice, diagnosis, or treatment. Always consult a healthcare professional immediately "
                "for severe symptoms."
            )
            if risk_level == "High Risk":
                assessment = (
                    "Your reported symptoms are significant and could indicate a severe infection, severe respiratory compromise, "
                    "or potential complications. Urgent attention is advised."
                )
                advice = [
                    "Seek immediate medical attention at the nearest emergency clinic or hospital.",
                    "Monitor your oxygen saturation (SpO2) using a pulse oximeter if experiencing breathing difficulties.",
                    "Do not self-medicate with high-dose steroids or unprescribed antibiotics.",
                    "Keep yourself extremely well hydrated with water or Oral Rehydration Salts (ORS)."
                ]
            elif risk_level == "Medium Risk":
                assessment = (
                    "Your symptoms (such as fever accompanied by rash, cyclic chills, vomiting, or joint pain) "
                    "suggest a moderate condition that requires formal clinical evaluation."
                )
                advice = [
                    "Consult a general physician within the next 24 hours.",
                    "Get a professional blood test for vector-borne infections (Dengue, Malaria) as advised by your doctor.",
                    "Use Paracetamol for fever management. STRICTLY AVOID Aspirin or Ibuprofen until Dengue is ruled out.",
                    "Maintain hydration with fresh juices, coconut water, or ORS solutions."
                ]
            else:
                assessment = (
                    "Your symptoms match those of a mild viral illness, common cold, or minor respiratory tract infection."
                )
                advice = [
                    "Rest well at home and drink plenty of warm fluids.",
                    "Practice steam inhalation and gargle with warm salt water for throat relief.",
                    "If fever persists beyond 3 days or symptoms worsen, consult a certified doctor."
                ]

        return {
            "risk_level": risk_level,
            "assessment": assessment,
            "advice": advice,
            "disclaimer": disclaimer
        }
