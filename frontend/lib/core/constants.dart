import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

class AppConstants {
  // Premium Curated Color Palette (Deep Emerald + Mint + Slate)
  static const Color primaryColor = Color(0xFF0D9488);    // Teal 600
  static const Color primaryDarkColor = Color(0xFF0F766E); // Teal 700
  static const Color secondaryColor = Color(0xFF10B981);   // Emerald 500
  static const Color accentColor = Color(0xFF6366F1);      // Indigo 500
  static const Color warningColor = Color(0xFFF59E0B);     // Amber 500
  static const Color dangerColor = Color(0xFFEF4444);      // Red 500
  
  // Backgrounds
  static const Color darkBgColor = Color(0xFF0F172A);      // Slate 900
  static const Color darkCardBg = Color(0xFF1E293B);       // Slate 800
  static const Color lightBgColor = Color(0xFFF8FAFC);     // Slate 50
  static const Color lightCardBg = Colors.white;

  // Base API configuration (FastAPI server endpoint)
  // When running in Android Emulator, 10.0.2.2 points back to localhost.
  // When running on Web, localhost:8000 points to the server.
  static const String baseApiUrlWeb = "http://localhost:8089";
  static const String baseApiUrlEmulator = "http://10.0.2.2:8089";
  
  static String getApiUrl() {
    // Dynamic platform resolution: Web uses localhost, Android Emulator uses 10.0.2.2 loopback
    if (kIsWeb) {
      return baseApiUrlWeb;
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      return baseApiUrlEmulator;
    } else {
      return baseApiUrlWeb; // iOS simulator / other platform default
    }
  }

  // Backup dictionary system for fast and 100% reliable localizations
  static const Map<String, Map<String, String>> localizedValues = {
    'en': {
      'app_title': 'Nirogi Bharat',
      'home_tab': 'Home',
      'chat_tab': 'Nirogi Bharat Chat',
      'vaccine_tab': 'Vaccine Planner',
      'outbreak_tab': 'Outbreak Alerts',
      'triage_tab': 'Symptom Checker',
      'welcome_title': 'Nirogi Bharat',
      'welcome_subtitle': 'Your AI Public Health Guide',
      'active_alerts_header': 'Regional Health Threats',
      'quick_shortcuts': 'Nirogi Bharat Health Services',
      'disclaimer_title': '⚠️ Public Health Disclaimer',
      'disclaimer_body': 'Nirogi Bharat is an AI-driven educational tool designed to raise disease awareness. It is NOT a substitute for professional medical consultation, clinical diagnosis, or emergency triage. Please consult a licensed doctor for any medical concerns.',
      'disclaimer_btn': 'I Understand & Accept',
      'chat_placeholder': 'Ask Nirogi Bharat about Dengue, vaccines, sanitation...',
      'chat_send': 'Send',
      'quick_ask_title': 'Tap to consult:',
      'symptom_checker_title': 'Smart Symptom Checker',
      'symptom_checker_subtitle': 'Assess symptoms & get immediate clinical triaging advice',
      'symptom_prompt': 'Select symptoms you are currently experiencing:',
      'symptom_severity_prompt': 'Adjust symptom severity (1 - Mild, 5 - Critical):',
      'symptom_duration_prompt': 'Duration of symptoms (Days):',
      'symptom_submit': 'Analyze Symptoms',
      'triage_result_title': 'Clinical Risk Appraisal',
      'triage_risk': 'Appraised Risk Level: ',
      'triage_assessment': 'Clinical Assessment:',
      'triage_advice': 'Actionable Guidelines:',
      'vaccine_scheduler_title': 'Smart Vaccine Planner',
      'vaccine_scheduler_subtitle': 'National Immunization Schedule of India',
      'vaccine_dob_prompt': 'Enter Child\'s Date of Birth:',
      'vaccine_btn_generate': 'Generate Calendar',
      'vaccine_timeline_header': 'Recommended Immunization Timeline',
      'vaccine_prevents': 'Prevents:',
      'vaccine_dosage': 'Dose & Route:',
      'outbreak_tracker_title': 'Epidemic Outbreak Tracker',
      'outbreak_tracker_subtitle': 'Real-time regional alerts & precautions',
      'outbreak_risk': 'Risk Level:',
      'outbreak_precautions': 'Precautionary Measures:',
      'settings_tab': 'More Options'
    },
    'hi': {
      'app_title': 'निरोगी भारत',
      'home_tab': 'होम',
      'chat_tab': 'निरोगी भारत चैट',
      'vaccine_tab': 'टीका योजना',
      'outbreak_tab': 'महामारी अलर्ट',
      'triage_tab': 'लक्षण जांच',
      'welcome_title': 'निरोगी भारत',
      'welcome_subtitle': 'आपका एआई जन स्वास्थ्य मार्गदर्शक',
      'active_alerts_header': 'क्षेत्रीय स्वास्थ्य चेतावनी',
      'quick_shortcuts': 'निरोगी भारत सेवाएं',
      'disclaimer_title': '⚠️ जन स्वास्थ्य अस्वीकरण',
      'disclaimer_body': 'निरोगी भारत एक एआई-संचालित शैक्षिक मंच है जिसे बीमारी के प्रति जागरूकता बढ़ाने के लिए बनाया गया है। यह पेशेवर डॉक्टर की सलाह, नैदानिक निदान या आपातकालीन चिकित्सा का विकल्प नहीं है। किसी भी स्वास्थ्य चिंता के लिए कृपया लाइसेंस प्राप्त चिकित्सक से परामर्श लें।',
      'disclaimer_btn': 'मुझे स्वीकार है',
      'chat_placeholder': 'डेंगू, मलेरिया, टीकों के बारे में पूछें...',
      'chat_send': 'भेजें',
      'quick_ask_title': 'परामर्श के लिए टैप करें:',
      'symptom_checker_title': 'स्मार्ट लक्षण जांच',
      'symptom_checker_subtitle': 'लक्षणों का मूल्यांकन करें और तत्काल मार्गदर्शन प्राप्त करें',
      'symptom_prompt': 'अनुभव किए जा रहे लक्षणों का चयन करें:',
      'symptom_severity_prompt': 'तीव्रता समायोजित करें (1 - हल्का, 5 - गंभीर):',
      'symptom_duration_prompt': 'लक्षणों की अवधि (दिन):',
      'symptom_submit': 'विश्लेषण करें',
      'triage_result_title': 'चिकित्सीय जोखिम मूल्यांकन',
      'triage_risk': 'जोखिम स्तर: ',
      'triage_assessment': 'नैदानिक मूल्यांकन:',
      'triage_advice': 'अनुशंसित सुरक्षा कदम:',
      'vaccine_scheduler_title': 'स्मार्ट टीका योजना',
      'vaccine_scheduler_subtitle': 'राष्ट्रीय टीकाकरण कार्यक्रम भारत',
      'vaccine_dob_prompt': 'बच्चे की जन्म तिथि दर्ज करें:',
      'vaccine_btn_generate': 'कैलेंडर बनाएं',
      'vaccine_timeline_header': 'अनुशंसित प्रतिरक्षण समय-सारणी',
      'vaccine_prevents': 'बचाव करता है:',
      'vaccine_dosage': 'खुराक और मार्ग:',
      'outbreak_tracker_title': 'महामारी अलर्ट ट्रैकर',
      'outbreak_tracker_subtitle': 'वास्तविक समय की चेतावनी और सुरक्षा दिशानिर्देश',
      'outbreak_risk': 'जोखिम स्तर:',
      'outbreak_precautions': 'अनिवार्य सार्वजनिक सावधानियां:',
      'settings_tab': 'अधिक विकल्प'
    },
    'gu': {
      'app_title': 'નિરોગી ભારત',
      'home_tab': 'હોમ',
      'chat_tab': 'નિરોગી ભારત ચેટ',
      'vaccine_tab': 'રસી આયોજન',
      'outbreak_tab': 'રોગચાળો એલર્ટ',
      'triage_tab': 'લક્ષણ તપાસ',
      'welcome_title': 'નિરોગી ભારત',
      'welcome_subtitle': 'આપનો એઆઈ જાહેર આરોગ્ય સાથી',
      'active_alerts_header': 'પ્રાદેશિક ચેતવણીઓ',
      'quick_shortcuts': 'નિરોગી ભારત સેવાઓ',
      'disclaimer_title': '⚠️ જાહેર આરોગ્ય અસ્વીકરણ',
      'disclaimer_body': 'નિરોગી ભારત એ રોગો પ્રત્યે જાગૃતિ લાવવા માટે રચાયેલ એઆઈ-સંચાલિત શૈક્ષણિક પ્લેટફોર્મ છે. તે વ્યાવસાયિક તબીબી સલાહ, નિદાન કે ઇમરજન્સી સારવારનો વિકલ્પ નથી. કોઈ પણ આરોગ્ય સંબંધી પ્રશ્ન માટે કૃપા કરીને ડૉક્ટરની સલાહ લો.',
      'disclaimer_btn': 'હું સ્વીકારું છું',
      'chat_placeholder': 'ડેન્ગ્યુ, રસી, સ્વચ્છતા વિશે પૂછો...',
      'chat_send': 'મોકલો',
      'quick_ask_title': 'પૂછવા માટે ટેપ કરો:',
      'symptom_checker_title': 'સ્માર્ટ લક્ષણ તપાસકર્તા',
      'symptom_checker_subtitle': 'લક્ષણો તપાસો અને તાત્કાલિક માર્ગદર્શન મેળવો',
      'symptom_prompt': 'તમે અનુભવી રહ્યા હો તે લક્ષણો પસંદ કરો:',
      'symptom_severity_prompt': 'લક્ષણોની તીવ્રતા સેટ કરો (૧ - સામાન્ય, ૫ - ગંભીર):',
      'symptom_duration_prompt': 'લક્ષણોનો સમયગાળો (દિવસો):',
      'symptom_submit': 'લક્ષણોનું વિશ્લેષણ કરો',
      'triage_result_title': 'તબીબી જોખમ મૂલ્યાંકન',
      'triage_risk': 'જોખમનું સ્તર: ',
      'triage_assessment': 'તબીબી મૂલ્યાંકન:',
      'triage_advice': 'ભલામણ કરેલ સુરક્ષા પગલાં:',
      'vaccine_scheduler_title': 'સ્માર્ટ રસી આયોજન',
      'vaccine_scheduler_subtitle': 'રાષ્ટ્રીય રસીકરણ પત્રક ભારત',
      'vaccine_dob_prompt': 'બાળકની જન્મ તારીખ પસંદ કરો:',
      'vaccine_btn_generate': 'કેલેન્ડર બનાવો',
      'vaccine_timeline_header': 'ભલામણ કરેલ રસીકરણ સમયરેખા',
      'vaccine_prevents': 'બચાવે છે:',
      'vaccine_dosage': 'ડોઝ અને રીત:',
      'outbreak_tracker_title': 'રોગચાળો ટ્રેકર',
      'outbreak_tracker_subtitle': 'વાસ્તવિક સમયની ચેતવણીઓ અને સાવચેતીઓ',
      'outbreak_risk': 'જોખમ સ્તર:',
      'outbreak_precautions': 'ફરજિયાત સાવચેતીઓ:',
      'settings_tab': 'વધુ વિકલ્પો'
    }
  };

  static String get(String key, String langCode) {
    String lang = localizedValues.containsKey(langCode) ? langCode : 'en';
    return localizedValues[lang]?[key] ?? localizedValues['en']?[key] ?? key;
  }
}
