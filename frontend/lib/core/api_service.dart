import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'constants.dart';

class ApiService {
  static final String _baseUrl = AppConstants.getApiUrl();

  /// Reactive app-wide offline toggle
  static final ValueNotifier<bool> forceOfflineNotifier = ValueNotifier<bool>(false);

  static bool get forceOffline => forceOfflineNotifier.value;

  static set forceOffline(bool val) {
    forceOfflineNotifier.value = val;
  }

  /// Checks if the FastAPI backend is running and online.
  static Future<bool> isBackendOnline() async {
    if (forceOffline) return false;
    try {
      final response = await http.get(Uri.parse(_baseUrl)).timeout(const Duration(seconds: 2));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Sends a chat message to the RAG AI chatbot.
  static Future<Map<String, dynamic>> sendChatMessage(String message, String language, {String? persona}) async {
    if (forceOffline) {
      return _generateOfflineChatResponse(message, language);
    }
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/chat'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'message': message,
          'language': language,
          'persona': ?persona,
        }),
      ).timeout(const Duration(seconds: 20));

      if (response.statusCode == 200) {
        return jsonDecode(utf8.decode(response.bodyBytes));
      } else {
        throw Exception("Server returned status: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("ApiService.sendChatMessage failed ($e). Invoking offline fallback.");
      return _generateOfflineChatResponse(message, language);
    }
  }

  /// Fetches the patient synced ABDM profile card.
  static Future<Map<String, dynamic>> getPatientProfile() async {
    if (forceOffline) {
      return {
        "abdm_id": "91-5678-1234-9012 (Offline Mode)",
        "phr_address": "rajeshpatel@abdm",
        "patient_name": "Rajesh Patel",
        "dob": "2020-03-12",
        "gender": "Male",
        "weight_kg": 16.4,
        "height_cm": 104,
        "allergies": ["Penicillin", "Peanut Dust"],
        "active_vaccines": [
          {"name": "BCG", "date_given": "2020-03-12", "status": "Completed"},
          {"name": "OPV 0", "date_given": "2020-03-12", "status": "Completed"}
        ]
      };
    }
    try {
      final response = await http.get(Uri.parse('$_baseUrl/api/health/profile')).timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        return jsonDecode(utf8.decode(response.bodyBytes));
      } else {
        throw Exception("Server status: ${response.statusCode}");
      }
    } catch (_) {
      return {
        "abdm_id": "91-5678-1234-9012 (Simulated)",
        "phr_address": "rajeshpatel@abdm",
        "patient_name": "Rajesh Patel (Simulated)",
        "dob": "2020-03-12",
        "gender": "Male",
        "weight_kg": 16.4,
        "height_cm": 104,
        "allergies": ["Penicillin", "Peanut Dust"],
        "active_vaccines": [
          {"name": "BCG", "date_given": "2020-03-12", "status": "Completed"},
          {"name": "OPV 0", "date_given": "2020-03-12", "status": "Completed"}
        ]
      };
    }
  }

  /// Fetches patient triage logs from secure locker.
  static Future<List<dynamic>> getPatientHealthRecords() async {
    if (forceOffline) return [];
    try {
      final response = await http.get(Uri.parse('$_baseUrl/api/health/records')).timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        return jsonDecode(utf8.decode(response.bodyBytes));
      } else {
        throw Exception("Server status: ${response.statusCode}");
      }
    } catch (_) {
      return [];
    }
  }

  /// Sends a general-purpose clinical query to the Groq API directly client-side.
  static Future<Map<String, dynamic>> sendGeneralGroqMessage({
    required String message,
    String apiKey = const String.fromEnvironment('GROQ_API_KEY', defaultValue: ''),
    String model = 'llama-3.3-70b-versatile',
    required String language,
    List<Map<String, String>> history = const [],
  }) async {
    try {
      final url = Uri.parse('https://api.groq.com/openai/v1/chat/completions');
      final messagesPayload = <Map<String, String>>[];
      
      // Establish Nirogi Bharat empathetic system context
      messagesPayload.add({
        'role': 'system',
        'content': 'You are Nirogi Bharat, a highly capable, warm, and empathetic AI Public Health Companion. Answer the user\'s queries regarding public health, symptoms, child immunization schedules, and disease awareness with outstanding medical detail, clinical clarity, and rich formatting. Replying in the user\'s requested language (${language == "hi" ? "Hindi" : language == "gu" ? "Gujarati" : "English"}).',
      });
      
      // Feed conversation history
      messagesPayload.addAll(history);
      
      // Feed current user message
      messagesPayload.add({
        'role': 'user',
        'content': message,
      });
 
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': model.isNotEmpty ? model : 'llama-3.3-70b-versatile',
          'messages': messagesPayload,
          'temperature': 0.7,
        }),
      ).timeout(const Duration(seconds: 15));
 
      if (response.statusCode == 200) {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        final content = decoded['choices'][0]['message']['content'] ?? '';
        return {
          'response': content,
          'language': language,
          'sources': ['Nirogi Bharat Live AI Engine'],
        };
      } else {
        final errBody = response.body;
        throw Exception("Groq API error (status ${response.statusCode}): $errBody");
      }
    } catch (e) {
      debugPrint("ApiService.sendGeneralGroqMessage failed: $e. Invoking offline fallback.");
      return _generateOfflineChatResponse(message, language);
    }
  }

  /// Evaluates symptoms against the triage engine.
  static Future<Map<String, dynamic>> checkSymptoms({
    required Map<String, bool> symptoms,
    required Map<String, int> severity,
    required int durationDays,
    required String language,
  }) async {
    if (forceOffline) {
      return _calculateOfflineTriage(symptoms, severity, durationDays, language);
    }
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/symptoms/check'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'symptoms': symptoms,
          'severity': severity,
          'duration_days': durationDays,
          'language': language,
        }),
      ).timeout(const Duration(seconds: 20));

      if (response.statusCode == 200) {
        return jsonDecode(utf8.decode(response.bodyBytes));
      } else {
        throw Exception("Server error in checkSymptoms: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("ApiService.checkSymptoms failed ($e). Invoking offline triage.");
      return _calculateOfflineTriage(symptoms, severity, durationDays, language);
    }
  }

  /// Calculates vaccination schedule offline fallback.
  static Future<Map<String, dynamic>> getVaccinationSchedule(String birthDate, String language) async {
    if (forceOffline) {
      return _calculateOfflineSchedule(birthDate, language);
    }
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/vaccinations/schedule'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'birth_date': birthDate,
          'language': language,
        }),
      ).timeout(const Duration(seconds: 20));

      if (response.statusCode == 200) {
        return jsonDecode(utf8.decode(response.bodyBytes));
      } else {
        throw Exception("Server error in getVaccinationSchedule: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("ApiService.getVaccinationSchedule failed ($e). Invoking offline schedule.");
      return _calculateOfflineSchedule(birthDate, language);
    }
  }

  /// Gets outbreak warning alerts offline fallback.
  static Future<Map<String, dynamic>> getOutbreakAlerts(String language) async {
    if (forceOffline) {
      return _getOfflineAlerts(language);
    }
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/api/outbreaks?language=$language'),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(utf8.decode(response.bodyBytes));
      } else {
        throw Exception("Server error in getOutbreakAlerts: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("ApiService.getOutbreakAlerts failed ($e). Invoking offline alerts.");
      return _getOfflineAlerts(language);
    }
  }

  // ==========================================
  // OFFLINE HIGH-FIDELITY SIMULATOR ENGINE
  // ==========================================

  static Map<String, dynamic> _generateOfflineChatResponse(String query, String lang) {
    final queryLower = query.trim().toLowerCase();
    String reply = "";
    List<String> sources = [];

    // Comprehensive A-to-Z Diseases Local Database
    // Each contains name, description, symptoms, treatment, and advice/warnings.
    final Map<String, Map<String, Map<String, String>>> dictionary = {
      'en': {
        'a': {
          'name': 'Asthma (A)',
          'desc': 'Asthma is a chronic inflammation of the airways making it difficult for air to flow in and out of the lungs.',
          'sym': 'Recurrent wheezing (whistling breath), shortness of breath, chest tightness, and worsening cough at night.',
          'treat': 'Inhaled fast-acting bronchodilators (Salbutamol) to relieve spasms; regular inhaled corticosteroid controllers to suppress swelling.',
          'advise': 'Identify and steer clear of allergens (dust, pet dander, tobacco smoke, pollen). Keep emergency rescue inhalers nearby.',
        },
        'b': {
          'name': 'Bronchitis (B)',
          'desc': 'Bronchitis is an inflammation of the lining of the bronchial tubes, which carry air to and from your lungs.',
          'sym': 'Persistent cough producing yellow/grey mucus, chest discomfort, fatigue, slight fever, and shortness of breath.',
          'treat': 'Adequate rest, warm fluid intake, steam inhalation, and cough suppressants. Antibiotics are only used if a bacterial infection is diagnosed.',
          'advise': 'Stop smoking and avoid exposure to passive secondhand smoke. Wear face masks in heavily polluted or dusty places.',
        },
        'c': {
          'name': 'Cholera (C)',
          'desc': 'Cholera is an acute, waterborne bacterial diarrheal infection caused by swallowing contaminated food or water.',
          'sym': 'Sudden onset of voluminous, watery diarrhea (rice-water stools), rapid vomiting, extreme thirst, and severe leg cramps.',
          'treat': 'Immediate, aggressive oral rehydration therapy (ORS) or IV fluids. Antibiotics (such as Doxycycline) in severe clinical cases.',
          'advise': 'Strictly drink safe, boiled or chlorinated water. Wash hands with soap thoroughly. Avoid eating unpeeled raw fruits and street food.',
        },
        'd': {
          'name': 'Dengue Fever (D)',
          'desc': 'Dengue is a viral infection transmitted to humans by female Aedes aegypti mosquitoes, mostly biting during daytime.',
          'sym': 'Sudden high fever (up to 104°F/40°C), severe headache, retro-orbital eye pain, joint and muscle pains, and skin rashes.',
          'treat': 'High level oral hydration (water, ORS, coconut water) and rest. Manage high fever with Paracetamol.',
          'advise': 'STRICTLY AVOID NSAIDs like Aspirin or Ibuprofen, as they thin blood and trigger life-threatening internal bleeding. Empty standing water weekly.',
        },
        'e': {
          'name': 'Eczema (E)',
          'desc': 'Eczema (Atopic Dermatitis) is a chronic inflammatory skin condition causing patches of dry, extremely itchy skin.',
          'sym': 'Intense itching, dry scaly skin, red to brownish-gray patches, and small raised bumps that may leak fluid when scratched.',
          'treat': 'Daily application of thick, fragrance-free emollient moisturizers; topical corticosteroid creams as prescribed by a dermatologist.',
          'advise': 'Avoid scratching the skin as it leads to secondary bacterial infections. Use mild, fragrance-free soaps and wear soft cotton clothing.',
        },
        'f': {
          'name': 'Flu / Influenza (F)',
          'desc': 'Influenza is an acute viral respiratory infection affecting the nose, throat, and lungs, spreading via aerosol droplets.',
          'sym': 'Sudden high fever, body aches, chills, dry cough, sore throat, severe fatigue, and a runny or stuffed nose.',
          'treat': 'Bed rest, intense fluid intake, and over-the-counter fever reducers. Antivirals (Oseltamivir) if started early in high-risk patients.',
          'advise': 'Get a seasonal flu vaccine annually. Cover your mouth when coughing. Wash hands frequently to stop transmission.',
        },
        'g': {
          'name': 'Gastroenteritis (G)',
          'desc': 'Gastroenteritis (Stomach Flu) is the irritation and inflammation of the stomach and intestines, usually caused by viruses or bacteria.',
          'sym': 'Watery diarrhea, abdominal cramps, nausea, vomiting, low-grade fever, and dehydration symptoms.',
          'treat': 'Oral Rehydration Solution (ORS) is the cornerstone treatment to replenish electrolytes. Small, bland, non-greasy meals.',
          'advise': 'Maintain strict hand hygiene. Ensure food and milk products are pasteurized and cooked at correct temperatures.',
        },
        'h': {
          'name': 'Heart Attack / Hypertension (H)',
          'desc': 'Heart attacks occur when blood flow to the heart muscle is blocked. Hypertension is a chronic state of elevated blood pressure.',
          'sym': 'Crushing central chest pain radiating to left arm/jaw, severe shortness of breath, cold sweating, and dizziness.',
          'treat': 'CALL EMERGENCY AMBULANCE INSTANTLY. Chew a single adult Aspirin (325mg) if advised. High blood pressure requires daily anti-hypertensive drugs.',
          'advise': 'Adopt a low-sodium, heart-healthy diet. Stop tobacco usage immediately. Ensure regular blood pressure screenings.',
        },
        'i': {
          'name': 'Insomnia (I)',
          'desc': 'Insomnia is a highly common sleep disorder characterized by persistent difficulty falling asleep, staying asleep, or waking up too early.',
          'sym': 'Lying awake for hours at night, fragmented sleep, daytime fatigue, irritability, lack of concentration, and daytime sleepiness.',
          'treat': 'Cognitive Behavioral Therapy for Insomnia (CBT-I) is the primary long-term therapy. Temporary, regulated sleep aids under doctor supervision.',
          'advise': 'Maintain a strict sleep schedule. Turn off all screens 1 hour before bedtime. Avoid caffeine and heavy meals in the evening.',
        },
        'j': {
          'name': 'Jaundice / Hepatitis (J)',
          'desc': 'Jaundice is the yellowing of skin and eyes due to high bilirubin, often resulting from liver inflammation (Hepatitis).',
          'sym': 'Yellow eyes/skin, dark tea-colored urine, pale pale-colored stools, fatigue, abdominal pain, nausea, and loss of appetite.',
          'treat': 'Adequate rest, highly digestible low-fat diets, avoiding alcohol or liver-toxic drugs. Specific antiviral treatments as prescribed.',
          'advise': 'Get vaccinated against Hepatitis A & B. Avoid contaminated water and unsafe injections or unscreened blood transfusions.',
        },
        'k': {
          'name': 'Kidney Stones (K)',
          'desc': 'Kidney stones are hard, painful mineral and salt deposits that crystallize inside the kidneys and travel through the urinary tract.',
          'sym': 'Severe, sharp pain in the side and back (flank pain), pain radiating to the lower abdomen, blood in urine, painful urination, and nausea.',
          'treat': 'Drinking copious amounts of water to flush the stone. Strong pain medications. Medical therapies or lithotripsy for larger stones.',
          'advise': 'Drink 2.5 to 3 liters of water daily. Limit sodium (salt) and animal protein intake to prevent recurring calcium oxalate stones.',
        },
        'l': {
          'name': 'Lyme Disease (L)',
          'desc': 'Lyme disease is a tickborne bacterial illness transmitted to humans through the bite of infected blacklegged deer ticks.',
          'sym': 'Expanding red ring rash (bulls-eye rash / Erythema Migrans), flu-like fever, fatigue, joint swelling, and headache.',
          'treat': 'Early administration of oral antibiotics (such as Doxycycline or Amoxicillin) for 10-21 days as prescribed by a physician.',
          'advise': 'Wear long trousers tucked into socks when walking in high grasslands or woods. Check your body for ticks immediately after outdoor activities.',
        },
        'm': {
          'name': 'Malaria (M)',
          'desc': 'Malaria is a life-threatening blood parasite infection spread to humans through the bites of infected female Anopheles mosquitoes.',
          'sym': 'Cyclic attacks of high shaking chills, spiking fever, profuse sweating, severe headache, fatigue, anemia, and jaundice.',
          'treat': 'Rapid diagnostic blood tests and full completion of prescription anti-malarial therapies like ACT.',
          'advise': 'Sleep under Long-Lasting Insecticidal Nets (LLINs). Clear stagnant swampy pools around your household. Support municipal fogging.',
        },
        'n': {
          'name': 'Novel Coronavirus / COVID-19 (N)',
          'desc': 'COVID-19 is a highly contagious respiratory disease caused by the SARS-CoV-2 virus, spreading via airborne respiratory droplets.',
          'sym': 'Fever, dry cough, extreme fatigue, loss of taste or smell, breathing difficulties, sore throat, and body aches.',
          'treat': 'Symptomatic monitoring, warm fluids, and rest at home. Medical oxygen therapy and antivirals (Paxlovid) for severe cases.',
          'advise': 'Stay up to date with vaccines and boosters. Wear high-filtration masks (N95) in crowded, unventilated indoor spaces.',
        },
        'o': {
          'name': 'Obesity (O)',
          'desc': 'Obesity is a complex, chronic metabolic disease defined by excessive body fat accumulation that presents health risks like diabetes and CVD.',
          'sym': 'Elevated body mass index (BMI >= 30), shortness of breath during mild exertion, excessive joint pain, and severe sleep apnea.',
          'treat': 'Structured dietary calorie restriction, a comprehensive physical activity regimen, behavioral counseling, or metabolic bariatric surgery.',
          'advise': 'Reduce highly processed foods, sugary drinks, and sedentary screen time. Engage in 150 minutes of weekly aerobic exercise.',
        },
        'p': {
          'name': 'Pneumonia (P)',
          'desc': 'Pneumonia is an acute inflammatory infection that fills the air sacs (alveoli) in one or both lungs with pus and liquid.',
          'sym': 'Cough producing thick rust-colored phlegm, sharp stabbing chest pain when breathing or coughing, high fever, chills, and rapid breathing.',
          'treat': 'Antibiotics for bacterial pneumonia; antivirals for viral pneumonia. Warm fluids, rest, and medical oxygen if oxygen drops.',
          'advise': 'Undergo Pneumococcal vaccination, especially for children and the elderly. Wash hands frequently and stop smoking.',
        },
        'q': {
          'name': 'Q Fever (Q)',
          'desc': 'Q Fever is a zoonotic bacterial infection caused by Coxiella burnetii, primarily transmitted from infected livestock (cattle, sheep, goats).',
          'sym': 'Sudden severe headache, high spiking fever, chills, chest pain, dry cough, severe muscle aches, nausea, and vomiting.',
          'treat': 'Early administration of oral Doxycycline antibiotics as prescribed by a medical doctor, best started in the first 3 days of symptoms.',
          'advise': 'Avoid consuming unpasteurized raw milk and raw cheese products. Strictly practice sanitary hand washing around farm animals.',
        },
        'r': {
          'name': 'Rabies (R)',
          'desc': 'Rabies is a 100% fatal but 100% preventable viral disease of the central nervous system, spread through the saliva of infected animals.',
          'sym': 'Fever, headache, progressive hydrophobia (fear of water), aerophobia, extreme agitation, paralysis, and confusion.',
          'treat': 'No cure exists once clinical symptoms appear. IMMEDIATE wound washing with soap and Post-Exposure Prophylaxis (PEP) vaccine + immunoglobulin.',
          'advise': 'Wash animal bite wounds under running water with soap for 15 minutes. Vaccinate domestic pets against rabies. Avoid stray animals.',
        },
        's': {
          'name': 'Stroke (S)',
          'desc': 'A stroke is a medical emergency occurring when blood supply to a part of the brain is interrupted or reduced, depriving brain tissue of oxygen.',
          'sym': 'Sudden numbness or drooping of the face, sudden weakness in one arm, slurred speech, confusion, and loss of balance.',
          'treat': 'EMERGENCY IMMEDIATE HOSPITALIZATION. Thrombolytic clot-busting therapy (tPA) must be administered within 3 to 4.5 hours of onset.',
          'advise': 'Act F.A.S.T. (Face drooping, Arm weakness, Speech difficulty, Time to call). Keep high blood pressure and cholesterol tightly controlled.',
        },
        't': {
          'name': 'Tuberculosis / TB (T)',
          'desc': 'Tuberculosis is a contagious bacterial infection caused by Mycobacterium tuberculosis, primarily attacking the lungs.',
          'sym': 'Persistent cough lasting 3 weeks or more, coughing up blood or pink sputum, unexplained weight loss, night sweats, and low-grade fever.',
          'treat': 'Strict completion of a combination of anti-TB antibiotics (Isoniazid, Rifampicin, etc.) for a continuous 6-month DOTS course.',
          'advise': 'NEVER STOP anti-TB medications prematurely, as it leads to deadly Drug-Resistant TB (MDR-TB). Ensure infants get the BCG vaccine.',
        },
        'u': {
          'name': 'Urinary Tract Infection / UTI (U)',
          'desc': 'A UTI is a bacterial infection of any part of the urinary system, most commonly affecting the bladder and urethra.',
          'sym': 'Strong, persistent urge to urinate, a burning sensation during urination, cloudy or strong-smelling urine, and lower pelvic pain.',
          'treat': 'A short course of oral antibiotics (such as Nitrofurantoin or Bactrim) prescribed by a physician, combined with high fluid intake.',
          'advise': 'Drink plenty of water to flush out bacteria. Always wipe from front to back after urinating to prevent fecal bacteria from entering.',
        },
        'v': {
          'name': 'Varicella / Chickenpox (V)',
          'desc': 'Chickenpox is a highly contagious viral infection caused by the Varicella-Zoster Virus (VZV), spreading via respiratory droplets or fluid contact.',
          'sym': 'Itchy, fluid-filled blister rash appearing all over the body, accompanied by fever, headache, loss of appetite, and fatigue.',
          'treat': 'Symptomatic relief using Calamine lotion, cool oatmeal baths, and fever reduction. Antiviral drugs (Acyclovir) for high-risk patients.',
          'advise': 'Ensure children are vaccinated with the Varicella vaccine. Keep nails short to prevent scratching and secondary bacterial infections.',
        },
        'w': {
          'name': 'West Nile Virus (W)',
          'desc': 'West Nile Virus is a mosquito-borne viral disease transmitted to humans through the bite of infected Culex mosquitoes feeding at night.',
          'sym': 'Most cases are symptomless. 20% experience fever, headache, body aches, skin rashes, and swollen glands. Less than 1% develop severe encephalitis.',
          'treat': 'No specific antiviral treatment or vaccine exists. Supportive clinical care including IV fluids, pain control, and respiratory support.',
          'advise': 'Prevent mosquito bites by using insect repellents containing DEET. Clear standing stagnant water from pots and puddles.',
        },
        'x': {
          'name': 'Xeroderma / Dry Skin (X)',
          'desc': 'Xeroderma is a non-contagious medical term for extremely dry, rough, and cracked skin caused by lack of moisture in the outer skin layer.',
          'sym': 'Severe skin tightness after bathing, rough skin texture, scaling or peeling, deep painful cracks that may bleed, and skin redness.',
          'treat': 'Regular application of thick, oil-based moisturizers or ointments within 3 minutes after bathing; short, lukewarm showers.',
          'advise': 'Avoid harsh chemical soaps, alcohol-based skin cleansers, and dry indoor air. Use a humidifier in cold seasons.',
        },
        'y': {
          'name': 'Yellow Fever (Y)',
          'desc': 'Yellow fever is an acute viral hemorrhagic disease transmitted by infected Aedes and Haemagogus mosquitoes in tropical regions.',
          'sym': 'Fever, muscle pain, backache, headache, loss of appetite, nausea, and vomiting. 15% enter a toxic phase causing liver damage and jaundice.',
          'treat': 'No specific antiviral drug exists. Treatment focuses on supportive critical care: hydration, pain relief, and intensive monitoring.',
          'advise': 'Get the single-dose Yellow Fever vaccine (provides lifelong immunity). It is a mandatory requirement for travelers to endemic zones.',
        },
        'z': {
          'name': 'Zika Virus (Z)',
          'desc': 'Zika virus is a mosquito-borne viral infection spread by female Aedes mosquitoes, linked directly to congenital birth defects.',
          'sym': 'Mild fever, red conjunctivitis (red eyes), skin rash, joint and muscle pain, and headache lasting 2-7 days.',
          'treat': 'Supportive care: rest, plenty of fluids, and paracetamol for pain and fever. Avoid NSAIDs until dengue is ruled out.',
          'advise': 'Pregnant women must avoid Zika-endemic regions due to severe risk of fetal microcephaly. Sleep under bed nets.',
        },
        'diabetes': {
          'name': 'Diabetes Mellitus (Diabetes)',
          'desc': 'Diabetes is a chronic metabolic disease characterized by elevated levels of blood glucose (sugar), which leads over time to serious damage to the heart, blood vessels, eyes, kidneys, and nerves.',
          'sym': 'Increased thirst (polydipsia), frequent urination (polyuria), extreme hunger, unexplained weight loss, fatigue, blurry vision, and slow-healing sores.',
          'treat': 'Insulin therapy, oral glucose-lowering medications (like Metformin), regular blood sugar monitoring, and personalized healthy meal plans.',
          'advise': 'Adopt a low-glycemic, high-fiber diet. Engage in daily physical exercise. Inspect feet daily for cuts or sores to prevent diabetic ulcers.',
        },
        'typhoid': {
          'name': 'Typhoid Fever (Typhoid)',
          'desc': 'Typhoid is a life-threatening systemic infection caused by the bacterium Salmonella Typhi, usually spread through contaminated food or drinking water.',
          'sym': 'Sustained high fever (gradually rising to 103-104°F), severe headache, weakness, extreme fatigue, dry cough, stomach pain, constipation or diarrhea, and sometimes a flat, rose-colored rash.',
          'treat': 'Prompt administration of appropriate antibiotics (like Azithromycin or Ceftriaxone) prescribed by a doctor. Complete the full antibiotic course without skipping.',
          'advise': 'Drink only boiled or chemically treated safe water. Wash hands thoroughly before eating or preparing food. Ensure food is served steaming hot.',
        },
        'cold': {
          'name': 'Common Cold (Cold / Cough)',
          'desc': 'The common cold is a mild, self-limiting viral infection of the nose and throat (upper respiratory tract), most commonly caused by rhinoviruses.',
          'sym': 'Runny or stuffy nose, sneezing, scratchy or sore throat, mild dry cough, watery eyes, low-grade fever, and mild body aches.',
          'treat': 'Plentiful rest, warm fluid intake, steam inhalation, and saltwater gargling. Over-the-counter decongestants or lozenges for symptomatic relief.',
          'advise': 'Wash hands regularly with soap. Avoid touching your eyes, nose, and mouth with unwashed hands. Stay warm and away from sudden temperature shifts.',
        },
        'firstaid': {
          'name': 'Emergency First Aid (First Aid)',
          'desc': 'First aid is the immediate, temporary assistance given to any person suffering from a sudden illness or injury, designed to preserve life and prevent condition worsening.',
          'sym': 'Requires action in emergencies: severe bleeding, thermal burns, physical choking (airway obstruction), animal bites, or chemical exposure.',
          'treat': 'For Bleeding: Apply direct pressure with clean cloth. For Burns: Cool running water for 10-15 mins. For Choking: Perform Heimlich maneuver (abdominal thrusts).',
          'advise': 'Keep a fully stocked first aid kit at home and in vehicles. Always check for scene safety before helping. Call emergency line 108 immediately for critical trauma.',
        }
      },
      'hi': {
        'a': {
          'name': 'दमा / अस्थमा (Asthma - A)',
          'desc': 'अस्थमा श्वसन मार्ग की एक पुरानी सूजन की बीमारी है जिसके कारण फेफड़ों में हवा का प्रवाह कठिन हो जाता है।',
          'sym': 'बार-बार सांस फूलना, घरघराहट (wheezing), छाती में जकड़न, और रात या सुबह के समय खांसी का गंभीर होना।',
          'treat': 'तत्काल राहत के लिए ब्रोंकोडायलेटर इनहेलर (Salbutamol) लें। सूजन को नियंत्रित रखने के लिए नियमित रूप से कॉर्टिकोस्टेरॉइड इनहेलर लें।',
          'advise': 'धूल, धुएं, पालतू जानवरों के बाल और परागकणों जैसे ट्रिगर्स से बचें। अपना रेस्क्यू इनहेलर हमेशा साथ रखें।',
        },
        'b': {
          'name': 'श्वसनिका शोथ (Bronchitis - B)',
          'desc': 'ब्रोंकाइटिस फेफड़ों में हवा ले जाने वाली ब्रोंकियल नलियों की अंदरूनी परत में होने वाली सूजन है।',
          'sym': 'लगातार खांसी के साथ पीला या ग्रे रंग का बलगम आना, छाती में बेचैनी, अत्यधिक थकान, हल्का बुखार और सांस लेने में कठिनाई।',
          'treat': 'पर्याप्त आराम करें, गर्म तरल पदार्थ (गुनगुना पानी, सूप) पीएं, भाप लें और खांसी की दवा लें। डॉक्टर की सलाह पर ही एंटीबायोटिक्स लें।',
          'advise': 'धूम्रपान बिल्कुल न करें और निष्क्रिय धूम्रपान (secondhand smoke) से बचें। प्रदूषित स्थानों पर मास्क पहनें।',
        },
        'c': {
          'name': 'हैजा (Cholera - C)',
          'desc': 'हैजा एक तीव्र जीवाणु जनित दस्त की बीमारी है जो दूषित भोजन या पानी के सेवन से होती है।',
          'sym': 'अचानक बिना दर्द के बहुत अधिक पानी जैसे दस्त (चावल के पानी जैसे), उल्टी होना, अत्यधिक प्यास लगना और पैर की मांसपेशियों में ऐंठन।',
          'treat': 'तुरंत ओआरएस (ORS) का घोल पिलाएं या गंभीर स्थिति में आईवी फ्लूड चढ़ाएं। बच्चों को जिंक सप्लीमेंट दें।',
          'advise': 'केवल उबला हुआ या क्लोरीन युक्त स्वच्छ पानी पिएं। खाने से पहले साबुन से हाथ धोएं। सड़क किनारे कटे फल न खाएं।',
        },
        'd': {
          'name': 'डेंगू बुखार (Dengue - D)',
          'desc': 'डेंगू वायरस मादा एडीज मच्छर के काटने से फैलता है, जो मुख्य रूप से दिन के समय सक्रिय होते हैं।',
          'sym': 'अचानक तेज बुखार (104°F तक), आंखों के पीछे गंभीर दर्द, मांसपेशियों और जोड़ों में असहनीय दर्द, और त्वचा पर लाल चकत्ते।',
          'treat': 'प्रचुर मात्रा में तरल पदार्थ (नारियल पानी, ओआरएस, पानी) लें और पूरा आराम करें। बुखार के लिए केवल पैरासिटामोल लें।',
          'advise': 'भूलकर भी एस्पिरिन, आईबुप्रोफेन जैसी दवाएं न लें क्योंकि इनसे आंतरिक रक्तस्राव का खतरा बढ़ जाता है। पानी जमा न होने दें।',
        },
        'e': {
          'name': 'खाज-खुजली / एक्जिमा (Eczema - E)',
          'desc': 'एक्जिमा त्वचा की एक पुरानी सूजन वाली स्थिति है जिसके कारण त्वचा सूखी, लाल और अत्यधिक खुजलीदार हो जाती है।',
          'sym': 'तीव्र खुजली, रूखी पपड़ीदार त्वचा, लाल-भूरे रंग के धब्बे और छोटे दाने जिनसे खुजलाने पर पानी निकल सकता है।',
          'treat': 'नहाने के तुरंत बाद गाढ़ा, गंध रहित मॉइस्चराइज़र लगाएं। त्वचा रोग विशेषज्ञ की सलाह पर कोर्टिकोस्टेरॉइड क्रीम लगाएं।',
          'advise': 'त्वचा को खुजलाने से बचें क्योंकि इससे संक्रमण हो सकता है। सूती कपड़े पहनें और बिना खुशबू वाले साबुन का प्रयोग करें।',
        },
        'f': {
          'name': 'फ्लू / इन्फ्लूएंजा (Flu - F)',
          'desc': 'इन्फ्लूएंजा श्वसन तंत्र (नाक, गला और फेफड़े) का एक तीव्र संक्रामक वायरल संक्रमण है जो छींकने या खांसने की बूंदों से फैलता है।',
          'sym': 'अचानक तेज बुखार आना, पूरे शरीर में दर्द, ठंड लगना, सूखी खांसी, गले में खराश और अत्यधिक शारीरिक कमजोरी।',
          'treat': 'बिस्तर पर आराम करें, अधिक तरल पदार्थ लें और बुखार कम करने वाली दवा लें। गंभीर मरीजों में डॉक्टर की सलाह पर एंटीवायरल दवाएं लें।',
          'advise': 'प्रतिवर्ष फ्लू का टीका लगवाएं। खांसते समय मुंह ढकें और हाथों को नियमित रूप से धोते रहें।',
        },
        'g': {
          'name': 'जठरांत्र शोथ (Gastroenteritis - G)',
          'desc': 'पेट का फ्लू या गैस्ट्रोएंटेराइटिस पेट और आंतों की अंदरूनी परत में होने वाली सूजन है, जो वायरस या बैक्टीरिया के कारण होती है।',
          'sym': 'पानी जैसे दस्त, पेट में मरोड़ और दर्द, जी मिचलाना, उल्टी होना और निर्जलीकरण (डीहाइड्रेशन) के लक्षण।',
          'treat': 'इलेक्ट्रोलाइट्स की कमी को पूरा करने के लिए ओआरएस (ORS) घोल पिएं। सुपाच्य और हल्का भोजन ही खाएं।',
          'advise': 'हाथों की स्वच्छता का विशेष ध्यान रखें। स्वच्छ और अच्छी तरह पका हुआ भोजन ही ग्रहण करें।',
        },
        'h': {
          'name': 'दिल का दौरा / उच्च रक्तचाप (Heart Attack - H)',
          'desc': 'दिल का दौरा तब पड़ता है जब हृदय की मांसपेशियों में रक्त का प्रवाह बाधित हो जाता है। उच्च रक्तचाप रक्त वाहिकाओं में बढ़ा हुआ दबाव है।',
          'sym': 'छाती के बीच में तेज दबाव या दर्द जो बाएं हाथ या जबड़े तक जाता है, सांस फूलना, ठंडा पसीना आना और चक्कर आना।',
          'treat': 'तुरंत आपातकालीन एम्बुलेंस को कॉल करें। यदि डॉक्टर द्वारा सलाह दी गई हो, तो एक एस्पिरिन (325mg) चबाकर निगल लें।',
          'advise': 'भोजन में नमक (सोडियम) की मात्रा बहुत कम रखें। धूम्रपान और शराब का सेवन पूरी तरह छोड़ दें। नियमित बीपी जांचें।',
        },
        'i': {
          'name': 'अनिद्रा (Insomnia - I)',
          'desc': 'अनिद्रा एक आम नींद का विकार है जिसमें सोने में कठिनाई होना, रात में बार-बार आंख खुलना या बहुत जल्दी जाग जाना शामिल है।',
          'sym': 'रात को सोने के लिए घंटों तक जागते रहना, दिन में थकान, चिड़चिड़ापन, ध्यान केंद्रित न होना और दिन में नींद आना।',
          'treat': 'संज्ञानात्मक व्यवहार थेरेपी (CBT-I) इसका सर्वोत्तम इलाज है। डॉक्टर की देखरेख में अस्थायी रूप से नींद की दवाएं ले सकते हैं।',
          'advise': 'सोने और जागने का एक निश्चित समय तय करें। सोने से 1 घंटा पहले मोबाइल/टीवी बंद कर दें। शाम को कैफीन न लें।',
        },
        'j': {
          'name': 'पीलिया / हेपेटाइटिस (Jaundice - J)',
          'desc': 'पीलिया रक्त में बिलीरुबिन का स्तर बढ़ने से त्वचा और आंखों का पीला होना है, जो अक्सर लीवर की सूजन (हेपेटाइटिस) के कारण होता है।',
          'sym': 'आंखों और त्वचा का पीला होना, गहरे रंग का पेशाब आना, हल्के रंग का मल, पेट में दर्द, उल्टी और भूख न लगना।',
          'treat': 'पूर्ण आराम करें, बिना तेल-मसाले का हल्का भोजन लें, शराब और लीवर को नुकसान पहुंचाने वाली दवाओं से पूरी तरह दूर रहें।',
          'advise': 'हेपेटाइटिस ए और बी का टीका लगवाएं। केवल साफ उबला पानी पिएं और दूषित सुइयों के प्रयोग से बचें।',
        },
        'k': {
          'name': 'गुर्दे की पथरी (Kidney Stones - K)',
          'desc': 'गुर्दे की पथरी खनिजों और लवणों के ठोस जमाव हैं जो गुर्दे के अंदर बनते हैं और मूत्र मार्ग में रुकावट पैदा करते हैं।',
          'sym': 'पीठ और पसलियों के नीचे अचानक असहनीय दर्द होना, दर्द का पेट और जांघों की तरफ बढ़ना, पेशाब में खून आना या दर्द होना।',
          'treat': 'पथरी को बाहर निकालने के लिए अत्यधिक मात्रा में पानी पिएं। दर्द निवारक दवाएं लें। बड़ी पथरी के लिए लिथोट्रिप्सी कराएं।',
          'advise': 'प्रतिदिन 2.5 से 3 लीटर पानी अवश्य पिएं। नमक और पशु प्रोटीन का सेवन सीमित करें ताकि पथरी दोबारा न बने।',
        },
        'l': {
          'name': 'लाइम रोग (Lyme Disease - L)',
          'desc': 'लाइम रोग एक जीवाणु जनित बीमारी है जो संक्रमित ब्लैकलेग्ड हिरण के कीड़ों (ticks) के काटने से इंसानों में फैलती है।',
          'sym': 'काटने के स्थान पर लाल गोलाकार निशान (सांड की आंख जैसा रैश), बुखार, सिरदर्द, थकान और जोड़ों में दर्द।',
          'treat': 'संक्रमण की शुरुआत में डॉक्टर द्वारा बताए अनुसार 10-21 दिनों तक डॉक्सीसाइक्लिन या अन्य एंटीबायोटिक्स का सेवन करें।',
          'advise': 'झाड़ियों या घास वाले क्षेत्रों में जाते समय पूरी आस्तीन के कपड़े पहनें। घर लौटने पर शरीर की जांच करें।',
        },
        'm': {
          'name': 'मलेरिया (Malaria - M)',
          'desc': 'मलेरिया एक गंभीर रक्त जनित परजीवी संक्रमण है जो संक्रमित मादा एनोफिलीज मच्छर के काटने से फैलता है।',
          'sym': 'ठंड और कंपकंपी के साथ तेज बुखार चढ़ना, अत्यधिक पसीना आना, सिरदर्द, उल्टी होना और खून की कमी (एनीमिया)।',
          'treat': 'तुरंत खून की जांच करवाएं और डॉक्टर द्वारा लिखी गई एंटी-मलेरिया दवाओं (जैसे ACT) का पूरा कोर्स समाप्त करें।',
          'advise': 'हमेशा कीटनाशक उपचारित मच्छरदानी (LLIN) में सोएं। घर के आस-पास जमे पानी को साफ करें और कीटनाशक छिड़काएं।',
        },
        'n': {
          'name': 'कोविड-19 (Novel Coronavirus - N)',
          'desc': 'कोविड-19 एक अत्यधिक संक्रामक श्वसन रोग है जो सार्स-सीओवी-2 वायरस के कारण होता है और हवा के माध्यम से फैलता है।',
          'sym': 'बुखार, सूखी खांसी, अत्यधिक थकान, स्वाद या गंध का चला जाना, सांस लेने में कठिनाई और गले में खराश।',
          'treat': 'लक्षणों की निगरानी करें, आराम करें और गुनगुना पानी लें। गंभीर मामलों में तुरंत ऑक्सीजन थेरेपी और एंटीवायरल दवाएं लें।',
          'advise': 'कोविड वैक्सीन की खुराकें पूरी रखें। भीड़-भाड़ वाले बंद स्थानों पर एन95 (N95) मास्क का प्रयोग करें।',
        },
        'o': {
          'name': 'मोटापा (Obesity - O)',
          'desc': 'मोटापा एक जटिल पुरानी बीमारी है जिसमें शरीर में अत्यधिक वसा जमा हो जाती है, जो मधुमेह और हृदय रोगों के खतरे को बढ़ाती है।',
          'sym': 'बॉडी मास इंडेक्स (BMI) का 30 या उससे अधिक होना, थोड़ा चलने पर सांस फूलना, जोड़ों में दर्द और सोते समय खर्राटे आना।',
          'treat': 'कैलोरी नियंत्रित संतुलित आहार लें, शारीरिक गतिविधि बढ़ाएं, व्यवहारिक परामर्श लें या आवश्यकतानुसार सर्जरी कराएं।',
          'advise': 'मीठे पेय पदार्थों, जंक फूड और प्रोसेस्ड भोजन से पूरी तरह बचें। प्रतिदिन कम से कम 30 मिनट व्यायाम करें।',
        },
        'p': {
          'name': 'निमोनिया (Pneumonia - P)',
          'desc': 'निमोनिया एक या दोनों फेफड़ों के वायु थैलियों (alveoli) में होने वाला एक तीव्र संक्रमण है, जिसमें मवाद और तरल पदार्थ भर जाता है।',
          'sym': 'बलगम वाली गंभीर खांसी, सांस लेते या खांसते समय छाती में तेज दर्द, तेज बुखार, ठंड लगना और सांस का तेजी से चलना।',
          'treat': 'जीवाणु निमोनिया के लिए एंटीबायोटिक्स लें; तरल पदार्थ पिएं और आराम करें। ऑक्सीजन का स्तर गिरने पर अस्पताल में भर्ती हों।',
          'advise': 'बच्चों और बुजुर्गों को निमोनिया का टीका अवश्य लगवाएं। धूम्रपान छोड़ें और व्यक्तिगत स्वच्छता रखें।',
        },
        'q': {
          'name': 'क्यू बुखार (Q Fever - Q)',
          'desc': 'क्यू बुखार एक जीवाणु संक्रमण है जो कॉक्सिएला बर्नेटी बैक्टीरिया के कारण होता है और संक्रमित पशुओं (गाय, भेड़, बकरी) से फैलता है।',
          'sym': 'अचानक तेज बुखार आना, सिर में तेज दर्द, ठंड लगना, सूखी खांसी, मांसपेशियों में दर्द, जी मिचलाना और उल्टी।',
          'treat': 'डॉक्टर के पर्चे के अनुसार शुरुआती दिनों में ही डॉक्सीसाइक्लिन एंटीबायोटिक का सेवन अत्यंत आवश्यक है।',
          'advise': 'कच्चा दूध या बिना पाश्चुरीकृत डेयरी उत्पादों का सेवन न करें। पशुओं के संपर्क में आने के बाद साबुन से हाथ धोएं।',
        },
        'r': {
          'name': 'रेबीज (Rabies - R)',
          'desc': 'रेबीज केंद्रीय तंत्रिका तंत्र की एक घातक बीमारी है जो संक्रमित जानवर (विशेषकर पागल कुत्ते) की लार या काटने से फैलती है।',
          'sym': 'बुखार, सिरदर्द, पानी से अत्यधिक डर लगना (हाइड्रोफोबिया), हवा से डर लगना, पागलपन, लकवा और भ्रम की स्थिति।',
          'treat': 'लक्षण दिखने के बाद कोई इलाज नहीं है। काटने के तुरंत बाद घाव को साबुन से धोएं और एंटी-रेबीज वैक्सीन (PEP) लगवाएं।',
          'advise': 'जानवर के काटने पर घाव को तुरंत बहते पानी के नीचे 15 मिनट तक साबुन से धोएं। पालतू जानवरों का टीकाकरण कराएं।',
        },
        's': {
          'name': 'मस्तिष्क आघात / स्ट्रोक (Stroke - S)',
          'desc': 'स्ट्रोक तब होता है जब मस्तिष्क के किसी हिस्से में रक्त का प्रवाह रुक जाता है, जिससे मस्तिष्क की कोशिकाओं को ऑक्सीजन नहीं मिल पाती।',
          'sym': 'अचानक चेहरे का एक तरफ लटक जाना, एक हाथ में कमजोरी महसूस होना, बोलने में लड़खड़ाहट होना और चलने में संतुलन खोना।',
          'treat': 'यह एक आपातकालीन स्थिति है। लक्षण दिखने के 3 से 4 घंटे के भीतर मरीज को थ्रोम्बोलाइटिक (tPA) थेरेपी मिलना अत्यंत आवश्यक है।',
          'advise': 'F.A.S.T. नियम याद रखें (Face, Arm, Speech, Time)। उच्च रक्तचाप और कोलेस्ट्रॉल के स्तर को नियंत्रण में रखें।',
        },
        't': {
          'name': 'तपेदिक / टीबी (Tuberculosis - T)',
          'desc': 'तपेदिक माइकोबैक्टीरियम ट्यूबरकुलोसिस नामक बैक्टीरिया के कारण होने वाला एक संक्रामक संक्रमण है जो फेफड़ों पर हमला करता है।',
          'sym': '3 सप्ताह या उससे अधिक समय तक लगातार खांसी रहना, बलगम में खून आना, वजन कम होना, रात में पसीना आना और हल्का बुखार।',
          'treat': 'डॉक्टर की देखरेख में एंटी-टीबी दवाओं (Isoniazid, Rifampicin) का 6 महीने का पूरा डॉट्स (DOTS) कोर्स बिना छोड़े लें।',
          'advise': 'टीबी की दवा बीच में कभी न छोड़ें, अन्यथा यह जानलेवा एमडीआर-टीबी (MDR-TB) का रूप ले सकती है। बच्चों को बीसीजी का टीका लगवाएं।',
        },
        'u': {
          'name': 'मूत्र मार्ग संक्रमण (UTI - U)',
          'desc': 'यूटीआई मूत्र प्रणाली के किसी भी हिस्से में होने वाला जीवाणु संक्रमण है, जो आमतौर पर मूत्राशय और मूत्रमार्ग को प्रभावित करता है।',
          'sym': 'बार-बार पेशाब आने की तीव्र इच्छा, पेशाब के समय जलन होना, पेशाब का रंग धुंधला या दुर्गंधयुक्त होना, और पीठ के निचले हिस्से में दर्द।',
          'treat': 'डॉक्टर द्वारा दी गई एंटीबायोटिक दवाओं का लघु कोर्स पूरा करें और प्रचुर मात्रा में पानी पिएं।',
          'advise': 'मूत्र मार्ग में बैक्टीरिया के प्रसार को रोकने के लिए पर्याप्त पानी पिएं और शौच के बाद आगे से पीछे की ओर सफाई करें।',
        },
        'v': {
          'name': 'चेचक / चिकनपॉक्स (Chickenpox - V)',
          'desc': 'चिकनपॉक्स वेरिसेला-जोस्टर वायरस के कारण होने वाला एक अत्यधिक संक्रामक वायरल संक्रमण है, जो हवा या सीधे संपर्क से फैलता है।',
          'sym': 'पूरे शरीर पर खुजलीदार लाल दाने और पानी से भरे फफोले निकलना, साथ में बुखार आना, सिरदर्द होना और भूख न लगना।',
          'treat': 'खुजली से राहत के लिए कैलामाइन लोशन लगाएं और गुनगुने पानी से नहाएं। बुखार के लिए केवल पैरासिटामोल लें।',
        },
        'w': {
          'name': 'पश्चिम नील वायरस (West Nile - W)',
          'desc': 'वेस्ट नाइल वायरस मच्छरों से फैलने वाली एक बीमारी है जो मुख्य रूप से संक्रमित क्यूलेक्स मच्छर के काटने से फैलती है।',
          'sym': 'ज्यादातर मामलों में कोई लक्षण नहीं होते। कुछ लोगों में बुखार, सिरदर्द, शरीर में दर्द, चकत्ते और ग्रंथियों में सूजन होती है।',
          'treat': 'इसका कोई विशिष्ट एंटीवायरल इलाज या टीका नहीं है। गंभीर मामलों में अस्पताल में सहायक उपचार (फ्लूड और दर्द निवारक) दिया जाता है।',
          'advise': 'मच्छरों के काटने से बचें। पूरी आस्तीन के कपड़े पहनें और मच्छर रोधी क्रीम (DEET) का प्रयोग करें। जमे पानी को हटाएं।',
        },
        'x': {
          'name': 'शुष्क त्वचा (Xeroderma - X)',
          'desc': 'जेरोडर्मा त्वचा की बाहरी परत में नमी की कमी के कारण होने वाली अत्यधिक शुष्क, खुरदरी और फटी हुई त्वचा की स्थिति है।',
          'sym': 'नहाने के बाद त्वचा में खिंचाव महसूस होना, त्वचा का लाल होना, पपड़ी निकलना और गहरी दर्दनाक दरारें पड़ना जिनसे खून आ सकता है।',
          'treat': 'नहाने के तुरंत बाद गाढ़ा तेल आधारित मॉइस्चराइज़र या पेट्रोलियम जेली लगाएं। केवल गुनगुने पानी से कम समय के लिए नहाएं।',
          'advise': 'कठोर रासायनिक साबुन और शराब युक्त सौंदर्य उत्पादों से बचें। सर्दियों में कमरे में ह्यूमिडिफायर का उपयोग करें।',
        },
        'y': {
          'name': 'पीला बुखार (Yellow Fever - Y)',
          'desc': 'पीला बुखार एक तीव्र वायरल रक्तस्रावी बीमारी है जो संक्रमित मच्छरों द्वारा उष्णकटिबंधीय क्षेत्रों में फैलती है।',
          'sym': 'अचानक बुखार आना, मांसपेशियों में गंभीर दर्द (विशेषकर पीठ में), सिरदर्द, भूख न लगना, जी मिचलाना, उल्टी और पीलिया।',
          'treat': 'कोई विशिष्ट एंटीवायरल दवा उपलब्ध नहीं है। उपचार केवल लक्षणों को नियंत्रित करने और सहायक देखभाल (तरल पदार्थ) पर आधारित है।',
          'advise': 'प्रभावित क्षेत्रों की यात्रा करने से पहले पीला बुखार का टीका अवश्य लगवाएं, जो जीवनभर के लिए सुरक्षा प्रदान करता है।',
        },
        'z': {
          'name': 'जीका वायरस (Zika Virus - Z)',
          'desc': 'जीका वायरस मुख्य रूप से एडीज मच्छरों द्वारा फैलाया जाने वाला संक्रमण है, जो गर्भवती महिलाओं में अजन्मे बच्चे में विकृति का कारण बनता है।',
          'sym': 'हल्का बुखार आना, आंखें लाल होना (कंजंक्टिवाइटिस), त्वचा पर चकत्ते, जोड़ों और मांसपेशियों में दर्द जो 2-7 दिनों तक रहता है।',
          'treat': 'पर्याप्त आराम करें, प्रचुर मात्रा में तरल पदार्थ लें और बुखार के लिए पैरासिटामोल लें। एस्पिरिन या आईबुप्रोफेन से बचें।',
          'advise': 'गर्भवती महिलाओं को जीका प्रभावित क्षेत्रों की यात्रा करने से पूरी तरह बचना चाहिए। मच्छरों से बचाव के उपाय अपनाएं।',
        },
        'diabetes': {
          'name': 'मधुमेह / डायबिटीज (Diabetes)',
          'desc': 'मधुमेह एक पुरानी चयापचय (metabolic) बीमारी है जिसमें रक्त शर्करा (शुगर) का स्तर सामान्य से अधिक हो जाता है। यह समय के साथ हृदय, गुर्दे, आंखों और नसों को गंभीर नुकसान पहुंचाता है।',
          'sym': 'बार-बार प्यास लगना, बार-बार पेशाब आना (विशेषकर रात में), अचानक वजन कम होना, अत्यधिक भूख लगना, थकान, धुंधली दृष्टि और घाव भरने में लंबा समय लगना।',
          'treat': 'इंसुलिन थेरेपी, मौखिक शुगर कम करने वाली दवाएं (जैसे मेटफॉर्मिन), नियमित ब्लड शुगर की जांच और संतुलित आहार।',
          'advise': 'भोजन में मीठे और कार्बोहाइड्रेट की मात्रा बहुत कम रखें। दैनिक रूप से व्यायाम करें। मधुमेह के रोगियों को पैरों की चोट से बचना चाहिए और प्रतिदिन पैरों की जांच करनी चाहिए।',
        },
        'typhoid': {
          'name': 'मियादी बुखार / टाइफाइड (Typhoid)',
          'desc': 'टाइफाइड साल्मोनेला टाइफी नामक बैक्टीरिया के कारण होने वाला एक गंभीर संक्रमण है, जो दूषित पानी या दूषित भोजन के माध्यम से फैलता है।',
          'sym': 'लगातार तेज बुखार (जो धीरे-धीरे 103-104°F तक बढ़ जाता है), सिरदर्द, पेट में दर्द, कमजोरी, कब्ज या दस्त, और छाती पर गुलाबी रंग के हल्के चकत्ते।',
          'treat': 'डॉक्टर की सलाह पर तुरंत सही एंटीबायोटिक दवाओं (जैसे एजिथ्रोमाइसिन) का सेवन शुरू करें। ठीक होने के बाद भी दवा का पूरा कोर्स समाप्त करें।',
          'advise': 'केवल उबला हुआ या स्वच्छ पेयजल पिएं। भोजन करने से पहले हाथों को साबुन से अच्छी तरह धोएं। सड़क किनारे मिलने वाले खुले खाद्य पदार्थों से बचें।',
        },
        'cold': {
          'name': 'सामान्य सर्दी-जुकाम (Common Cold / Cough)',
          'desc': 'सामान्य सर्दी-जुकाम नाक और गले का एक हल्का, स्व-सीमित वायरल संक्रमण है, जो मुख्य रूप से राइनोवायरस के कारण होता है।',
          'sym': 'नाक बहना या बंद होना, गले में खराश या चुभन, छींक आना, हल्की सूखी खांसी आना, आंखों से पानी गिरना और हल्का बदन दर्द।',
          'treat': 'पर्याप्त विश्राम करें, गुनगुना पानी पिएं, गर्म सूप या काढ़ा लें, भाप लें और नमक के पानी से गरारे करें। लक्षण कम करने के लिए केवल सुरक्षित दवाएं लें।',
          'advise': 'नियमित रूप से साबुन से हाथ धोएं। बीमार व्यक्तियों के निकट संपर्क से बचें। खांसते या छींकते समय हमेशा टिशू या कोहनी का उपयोग करें।',
        },
        'firstaid': {
          'name': 'प्राथमिक चिकित्सा / फर्स्ट एड (Emergency First Aid)',
          'desc': 'प्राथमिक चिकित्सा किसी भी अचानक बीमारी या चोट से पीड़ित व्यक्ति को जीवन बचाने और स्थिति को बिगड़ने से रोकने के लिए दी जाने वाली तत्काल, अस्थायी सहायता है।',
          'sym': 'आपातकालीन स्थितियां जैसे: गंभीर रक्तस्राव, जलना, दम घुटना (गले में कुछ फंसना), सांप या कुत्ते का काटना, और अचानक बेहोश होना।',
          'treat': 'रक्तस्राव के लिए: साफ कपड़े से घाव पर सीधा दबाव डालें। जलने पर: 10-15 मिनट ठंडे बहते पानी के नीचे रखें। दम घुटने पर: पेट के ऊपरी हिस्से पर दबाव डालें (हाइमलिच पैंतरेबाज़ी)।',
          'advise': 'घर और वाहन में हमेशा एक फर्स्ट एड किट तैयार रखें। किसी भी गंभीर चोट या गंभीर दुर्घटना की स्थिति में बिना समय गंवाए तुरंत आपातकालीन एम्बुलेंस (108) को कॉल करें।',
        }
      },
      'gu': {
        'a': {
          'name': 'દમા / અસ્થમા (Asthma - A)',
          'desc': 'અસ્થમા એ શ્વસન માર્ગની લાંબા ગાળાની સોજાની બીમારી છે જેના કારણે ફેફસામાં હવાની અવરજવર મુશ્કેલ બને છે.',
          'sym': 'વારંવાર શ્વાસ ચડવો, શ્વાસ લેતી વખતે સીટી જેવો અવાજ આવવો (wheezing), છાતીમાં જકડન અને રાત્રે ખાંસી વધી જવી.',
          'treat': 'ત્વરિત રાહત માટે બ્રોન્કોડાયલેટર ઇન્હેલર (Salbutamol) લો. સોજો નિયંત્રણમાં રાખવા ડૉક્ટરની સલાહ મુજબ નિયમિત ઇન્હેલર વાપરો.',
          'advise': 'ધૂળ, ધુમાડો, પાલતુ પ્રાણીઓના વાળ અને પરાગરજ જેવા એલર્જીક તત્વોથી દૂર રહો. કટોકટીનું ઇન્હેલર હંમેશા પાસે રાખો.',
        },
        'b': {
          'name': 'બ્રોન્કાઇટિસ (Bronchitis - B)',
          'desc': 'બ્રોન્કાઇટિસ એ ફેફસામાં હવા લઈ જતી નળીઓમાં થતો સોજો છે, જે વાયરસ અથવા બેક્ટેરિયાના ચેપથી થાય છે.',
          'sym': 'લાંબા ગાળાની ખાંસી સાથે પીળા કે રાખોડી રંગનો ગળફો આવવો, છાતીમાં દુખાવો, ભારે થાક લાગવો અને શ્વાસ લેવામાં તકલીફ.',
          'treat': 'પૂરતો આરામ કરો, ગરમ પ્રવાહી (નવશેકું પાણી, સૂપ) લો, નાસ લો અને ખાંસીની દવા લો. ડૉક્ટરની સલાહ વગર એન્ટીબાયોટીક્સ ન લો.',
          'advise': 'ધૂમ્રપાન સંપૂર્ણ બંધ કરો અને સિગારેટના ધુમાડાથી બચો. પ્રદૂષિત કે ધૂળવાળી જગ્યાએ હંમેશા માસ્ક પહેરો.',
        },
        'c': {
          'name': 'કોલેરા (Cholera - C)',
          'desc': 'કોલેરા એ બેક્ટેરિયાથી થતો અતિ તીવ્ર ઝાડા-ઉલટીનો રોગ છે, જે દૂષિત ખોરાક અથવા પાણી પીવાથી ફેલાય છે.',
          'sym': 'અચાનક દુખાવા વગર પુષ્કળ પ્રમાણમાં ચોખાના ઓસામણ જેવા પાણી જેવા ઝાડા થવા, ઉલટી થવી અને શરીરમાં પાણી ઘટી જવું.',
          'treat': 'શરીરમાં પાણીની અછત પૂરી કરવા તાત્કાલિક ઓઆરએસ (ORS) નું દ્રાવણ આપો. ગંભીર સ્થિતિમાં બોટલ (IV Fluids) ચડાવો.',
          'advise': 'હંમેશા ઉકાળેલું અથવા ક્લોરીનયુક્ત શુદ્ધ પાણી જ પીવો. જમતા પહેલા સાબુથી હાથ ધોવો. ખુલ્લો ખોરાક ન ખાવો.',
        },
        'd': {
          'name': 'ડેન્ગ્યુ તાવ (Dengue - D)',
          'desc': 'ડેન્ગ્યુ એ એડીસ મચ્છર કરડવાથી ફેલાતો વાયરલ તાવ છે, જે મચ્છરો મોટેભાગે દિવસે જ કરડે છે.',
          'sym': 'અચાનક જ ભારે તાવ આવવો (104°F સુધી), આંખોની પાછળ અસહ્ય દુખાવો થવો, સાંધા અને સ્નાયુઓમાં તીવ્ર કળતર થવી.',
          'treat': 'પુષ્કળ પ્રમાણમાં પ્રવાહી (નાળિયેર પાણી, ઓઆરએસ, પાણી) લો અને આરામ કરો. તાવ માટે માત્ર પેરાસીટામોલ જ વાપરો.',
          'advise': 'ડેન્ગ્યુમાં ક્યારેય પણ એસ્પિરિન કે આઈબુપ્રોફેન જેવી દવાઓ ન લેવી, તેનાથી લોહી પાતળું થાય છે અને આંતરિક બ્લીડીંગ થઈ શકે છે.',
        },
        'e': {
          'name': 'ખરજવું / એક્ઝીમા (Eczema - E)',
          'desc': 'એક્ઝીમા એ ત્વચાનો સોજો અને એલર્જીની બીમારી છે જેનાથી ત્વચા અત્યંત સૂકી, લાલ અને ખંજવાળવાળી બને છે.',
          'sym': 'તીવ્ર ખંજવાળ આવવી, સૂકી ભીંગડાવાળી ત્વચા થવી, લાલ-કાળા ડાઘ પડવા અને ખંજવાળવાથી તેમાંથી પાણી નીકળવું.',
          'treat': 'નહાયા પછી ૩ મિનિટની અંદર સુગંધ વગરનું મોઇશ્ચરાઇઝર લગાવો. ડૉક્ટરના પ્રિસ્ક્રિપ્શન મુજબ સ્ટીરોઈડ ક્રીમ લગાવો.',
          'advise': 'ત્વચાને નખથી ખંજવાળવાનું ટાળો નહીંતર બેક્ટેરિયાનો ચેપ લાગી શકે છે. સુતરાઉ કપડાં પહેરો.',
        },
        'f': {
          'name': 'ફ્લૂ / ઇન્ફલ્યુએન્ઝા (Flu - F)',
          'desc': 'ઇન્ફલ્યુએન્ઝા એ શ્વસનતંત્રનો ચેપી વાયરલ રોગ છે જે દર્દીના ખાંસવાથી કે છીંકવાથી હવામાં ફેલાય છે.',
          'sym': 'અચાનક ભારે તાવ આવવો, આખા શરીરમાં કળતર થવી, ધ્રુજારી લાગવી, સૂકી ખાંસી થવી, ગળું પકડાવું અને ભારે અશક્તિ આવવી.',
          'treat': 'પથારીવશ આરામ કરો, પુષ્કળ પાણી પીવો અને તાવની દવા લો. જોખમી દર્દીઓમાં ડૉક્ટરની સલાહ મુજબ એન્ટીવાયરલ ગોળીઓ આપો.',
          'advise': 'દર વર્ષે ફ્લૂની રસી અપાવો. ખાંસતી વખતે મોં આડે રૂમાલ રાખો અને હાથ વારંવાર સાબુથી ધોતા રહો.',
        },
        'g': {
          'name': 'ઝાડા-ઉલટી (Gastroenteritis - G)',
          'desc': 'ગેસ્ટ્રોએન્ટેરાઇટિસ એટલે જઠર અને આંતરડામાં થતો સોજો છે, જે દૂષિત પાણી, બેક્ટેરિયા કે વાયરસના કારણે થાય છે.',
          'sym': 'પાણી જેવા ઝાડા થવા, પેટમાં ચૂક આવવી, ઉબકા અને ઉલટી થવા, તાવ આવવો અને શરીરમાં અશક્તિ અને ડીહાઈડ્રેશન થવું.',
          'treat': 'શરીરનું પાણી જાળવી રાખવા ઓઆરએસ (ORS) ના પાણી પીતા રહો. હળવો અને સુપાચ્ય ખોરાક ખાવો.',
          'advise': 'જમતા પહેલા અને શૌચાલય વાપર્યા બાદ હાથ બરાબર સાબુથી ધોવાની ટેવ પાડો. બહારનું પાણી પીવાનું ટાળો.',
        },
        'h': {
          'name': 'હાર્ટ એટેક / હાઈ બ્લડ પ્રેશર (Heart Attack - H)',
          'desc': 'હાર્ટ એટેક હૃદયના સ્નાયુઓમાં લોહીનો પ્રવાહ બંધ થવાથી થાય છે. હાઈ બીપી એ નળીઓમાં લોહીનું દબાણ વધવાની સ્થિતિ છે.',
          'sym': 'છાતીની મધ્યમાં અસહ્ય દબાણ કે દુખાવો જે ડાબા હાથ, ગરદન કે જડબા તરફ ફેલાય છે, શ્વાસ ટૂંકો થવો અને ઠંડો પરસેવો થવો.',
          'treat': 'તાત્કાલિક કાર્ડિયાક ઇમરજન્સી એમ્બ્યુલન્સ બોલાવો. જો સક્ષમ હોય તો એસ્પિરિન (325mg) ની ગોળી ચાવીને ગળી જાવ.',
          'advise': 'ખોરાકમાં મીઠું (નમક) એકદમ ઓછું કરો. ધૂમ્રપાન અને ગુટખાનું સેવન તુરંત બંધ કરો. રોજ બીપી મપાવો.',
        },
        'i': {
          'name': 'અનદ્રા (Insomnia - I)',
          'desc': 'અનિદ્રા એ ઊંઘની ગંભીર વિકૃતિ છે જેમાં પૂરતો સમય હોવા છતાં ઊંઘ આવતી નથી અથવા અધવચ્ચેથી વારંવાર આંખ ખૂલી જાય છે.',
          'sym': 'રાત્રે કલાકો સુધી જાગતા રહેવું, ઊંઘ પૂરી ન થવી, દિવસ દરમિયાન થાક લાગવો, ગુસ્સો આવવો અને એકાગ્રતાનો અભાવ.',
          'treat': 'કોગ્નિટિવ બિહેવિયરલ થેરાપી (CBT-I) શ્રેષ્ઠ ઇલાજ છે. જરૂર પડે ડૉક્ટરની સલાહ મુજબ અલ્પ સમય માટે ઊંઘની ગોળીઓ લો.',
          'advise': 'સુવા અને જાગવાનો સમય નક્કી કરો. સુતા પહેલા ૧ કલાક સુધી મોબાઈલ વાપરવો નહીં. સાંજે ચા-કોફી ટાળો.',
        },
        'j': {
          'name': 'કમળો / હેપેટાઇટિસ (Jaundice - J)',
          'desc': 'કમળો એ લીવરમાં સોજો આવવાને કારણે લોહીમાં બિલીરૂબીનનું પ્રમાણ વધતાં આંખો અને ચામડી પીળી થવાની સ્થિતિ છે.',
          'sym': 'આંખો અને ચામડી પીળી થવી, ઘેરા પીળા રંગનો પેશાબ આવવો, થાક લાગવો, પેટમાં દુખાવો અને ભૂખ ન લાગવી.',
          'treat': 'સંપૂર્ણ આરામ કરવો, તેલ-મસાલા વગરનો સાદો ખોરાક લેવો, દારૂ અને લીવરને નુકસાન કરતી દવાઓથી બિલકુલ દૂર રહેવું.',
          'advise': 'હેપેટાઇટિસ એ અને બી ની રસી સમયસર મુકાવો. ઉકાળેલું ચોખ્ખું પાણી જ પીવો અને દૂષિત ઇન્જેક્શનથી બચો.',
        },
        'k': {
          'name': 'પથરી (Kidney Stones - K)',
          'desc': 'કિડની સ્ટોન એ પેશાબમાં રહેલા ક્ષારો જામી જવાથી કિડનીમાં થતી પથરી છે, જે પેશાબ માર્ગમાં અડચણ ઉભી કરે છે.',
          'sym': 'પેટની બંને બાજુ કે પીઠના ભાગે અચાનક અસહ્ય દુખાવો થવો, પેશાબ કરતી વખતે બળતરા થવી કે લોહી આવવું.',
          'treat': 'પથરીને પેશાબ વાટે બહાર કાઢવા પુષ્કળ પાણી પીવો. ડૉક્ટરની સલાહ મુજબ દવાઓ લો. મોટી પથરી માટે લિથોટ્રિપ્સી કરાવો.',
          'advise': 'રોજ ૨.૫ થી ૩ લીટર પાણી પીવો. ટામેટાં, પાલક અને સોડિયમ (મીઠું) નું સેવન ઓછું કરો જેથી ફરી પથરી ન બને.',
        },
        'l': {
          'name': 'લાઇમ રોગ (Lyme Disease - L)',
          'desc': 'લાઇમ રોગ એ બેક્ટેરિયાથી થતો ચેપ છે જે પશુઓ પર જોવા મળતી ખાસ ઇતરડી (tick) કરડવાથી મનુષ્યોમાં ફેલાય છે.',
          'sym': 'કરડવાની જગ્યાએ લાલ ચકામું થવું (સાંઢની આંખ જેવું ગોળ નિશાન), તાવ આવવો, માથું દુખવું, થાક અને સાંધાનો દુખાવો.',
          'treat': 'રોગની શરૂઆતમાં જ ડૉક્ટરની સલાહ મુજબ ૧૦-૨૧ દિવસ સુધી ડોક્સીસાઇક્લીન એન્ટીબાયોટીક્સનો કોર્સ પૂર્ણ કરો.',
          'advise': 'ઘાસવાળા કે જંગલ વિસ્તારમાં જતી વખતે આખા શરીરને ઢાંકતા કપડાં પહેરો. ઘરે આવી શરીર તપાસો.',
        },
        'm': {
          'name': 'મેલેરિયા (Malaria - M)',
          'desc': 'મેલેરિયા એ એક ગંભીર અને જીવલેણ પરોપજીવી ચેપ છે જે સંક્રમિત માદા એનોફિલીસ મચ્છર કરડવાથી ફેલાય છે.',
          'sym': 'ધ્રુજારી અને ઠંડી લાગવા સાથે એકાંતરે તીવ્ર તાવ આવવો, પુષ્કળ પરસેવો વળવો, માથું દુખવું અને શરીરમાં લોહીની ઉણપ થવી.',
          'treat': 'તાવ આવે ત્યારે વિલંબ વગર લોહીની તપાસ કરાવો અને ડૉક્ટરે પ્રિસ્ક્રાઇબ કરેલ એન્ટી-મેલેરિયલ (ACT) દવાઓનો કોર્સ પૂરો કરો.',
          'advise': 'હંમેશા મચ્છરદાની નીચે જ સુવો. ઘરની આસપાસ ખાબોચિયામાં પાણી જમા ન થવા દો અને દવાનો છંટકાવ કરાવો.',
        },
        'n': {
          'name': 'કોરોનાવાયરસ (COVID-19 - N)',
          'desc': 'કોવિડ-19 એ સાર્સ-સીઓવી-૨ વાયરસથી થતો અત્યંત ચેપી શ્વસન રોગ છે જે હવામાં ડ્રોપલેટ્સથી ફેલાય છે.',
          'sym': 'તાવ આવવો, સૂકી ખાંસી થવી, ગંધ કે સ્વાદ જતો રહેવો, શ્વાસ લેવામાં તકલીફ થવી અને ગળામાં બળતરા થવી.',
          'treat': 'શારીરિક લક્ષણો તપાસો, પૂરતો આરામ કરો અને ગરમ પાણી પીવો. ગંભીર કેસોમાં તાત્કાલિક ઓક્સિજન અને એન્ટીવાયરલ સારવાર મેળવો.',
          'advise': 'વેક્સિન અને બૂસ્ટર સમયસર મુકાવો. ભીડભાડ વાળી જગ્યાએ હંમેશા N95 માસ્કનો ઉપયોગ આગ્રહપૂર્વક કરો.',
        },
        'o': {
          'name': 'મેદસ્વીતા (Obesity - O)',
          'desc': 'મેદસ્વીતા એ શરીરમાં ચરબીનો અતિશય જમાવ થવાની લાંબાગાળાની જટિલ સ્થિતિ છે, જે ડાયાબિટીસ અને હૃદયરોગનું જોખમ વધારે છે.',
          'sym': 'બોડી માસ ઇન્ડેક્સ (BMI) ૩૦ કે તેથી વધુ હોવો, થોડું ચાલતા શ્વાસ ચડવો, ગોઠણ અને સાંધાનો દુખાવો અને નસકોરાં બોલવા.',
          'treat': 'ખોરાકમાં કેલરીનું પ્રમાણ ઘટાડવું, રોજ કસરત કરવી, ડાયેટિશિયનની સલાહ લેવી અથવા જરૂર પડે બેરિયાટ્રિક સર્જરી કરાવવી.',
          'advise': 'ગળ્યા પીણાં, ચરબીયુક્ત જંક ફૂડ અને બેઠાડુ જીવનશૈલી ત્યાગો. અઠવાડિયામાં ૧૫૦ મિનિટ ઝડપી ચાલવાની કસરત કરો.',
        },
        'p': {
          'name': 'ન્યુમોનિયા (Pneumonia - P)',
          'desc': 'ન્યુમોનિયા એ બેક્ટેરિયા કે વાયરસથી એક કે બંને ફેફસાના વાયુકોષોમાં થતો સોજો અને તેમાં પરુ ભરાવવાની ગંભીર સ્થિતિ છે.',
          'sym': 'ગળફા વાળી ખાંસી થવી, શ્વાસ લેતી વખતે છાતીમાં તીવ્ર દુખાવો થવો, ભારે તાવ આવવો, ધ્રુજારી ચડવી અને શ્વાસ ઝડપી ચાલવો.',
          'treat': 'બેક્ટેરિયલ ન્યુમોનિયા માટે તાત્કાલિક એન્ટીબાયોટીક્સ શરૂ કરો, પ્રવાહી પીવો અને આરામ કરો. ઓક્સિજન ઓછું થાય તો દાખલ થાઓ.',
          'advise': 'બાળકો અને વયસ્કોને ન્યુમોનિયા વિરોધી રસી મુકાવો. ધૂમ્રપાન બંધ કરો અને સ્વચ્છતા જાળવો.',
        },
        'q': {
          'name': 'ક્યૂ તાવ (Q Fever - Q)',
          'desc': 'ક્યૂ તાવ એ પ્રાણીઓ (ગાય, ઘેટા, બકરી) માંથી મનુષ્યોમાં ફેલાતો બેક્ટેરિયલ ચેપ છે જે કોક્સિએલા બર્નેટી નામના જીવાણુથી થાય છે.',
          'sym': 'અચાનક ભારે તાવ આવવો, અસહ્ય માથાનો દુખાવો, ઠંડી લાગવી, સૂકી ખાંસી, સાંધા-સ્નાયુનો દુખાવો અને ઉલટી થવી.',
          'treat': 'ચેપની શરૂઆતના પ્રથમ ૩ દિવસમાં જ ડૉક્ટરની સલાહ મુજબ ડોક્સીસાઇક્લીન એન્ટીબાયોટીક્સ શરૂ કરવી અત્યંત જરૂરી છે.',
          'advise': 'કાચું દૂધ કે પેશ્ચ્યુરાઇઝ્ડ કર્યા વગરની ચીઝ ક્યારેય ખાશો નહીં. પશુઓની માવજત કર્યા બાદ બરાબર હાથ ધોવો.',
        },
        'r': {
          'name': 'હડકવા (Rabies - R)',
          'desc': 'હડકવા એ હડકાયા પ્રાણી (ખાસ કરીને કૂતરા) ના કરડવાથી ફેલાતો અત્યંત જીવલેણ વાયરલ રોગ છે જે મગજ પર અસર કરે છે.',
          'sym': 'તાવ આવવો, પાણીથી અત્યંત ડર લાગવો (હાઈડ્રોફોબિયા), લાળ પડવી, આક્રમક વર્તન અને છેલ્લે લકવો થવો.',
          'treat': 'લક્ષણો દેખાયા બાદ કોઈ ઇલાજ નથી. કરડ્યા બાદ તુરંત ઘાવ સાબુથી ધોઈ નાખી હડકવા વિરોધી રસી (PEP) મુકાવવી જ પડે.',
          'advise': 'પ્રાણી કરડે તો ઘાને વહેતા પાણી નીચે ૧૫ મિનિટ સુધી સાબુથી ધોવો. પાલતુ કૂતરાઓને હડકવા વિરોધી રસી મુકાવો.',
        },
        's': {
          'name': 'લકવો / સ્ટ્રોક (Stroke - S)',
          'desc': 'મગજના કોઈ ભાગમાં લોહી પહોંચતું બંધ થવાને કારણે મગજના કોષો નાશ પામવાની કટોકટીની તબીબી સ્થિતિ છે.',
          'sym': 'અચાનક મોં એક બાજુ ત્રાસુ થઈ જવું, એક હાથ કે પગમાં નબળાઈ આવવી, બોલવામાં જીભ થોથવાવી અને સંતુલન ગુમાવવું.',
          'treat': 'તાત્કાલિક ઇમરજન્સી હોસ્પિટલ પહોંચો. લક્ષણો શરૂ થયાના ૩ કલાકની અંદર લોહી ગંઠાવાની દવા (tPA) આપવી અનિવાર્ય છે.',
          'advise': 'F.A.S.T. નિયમ હંમેશા યાદ રાખો (Face, Arm, Speech, Time). લોહીનું દબાણ (બીપી) કાબૂમાં રાખો.',
        },
        't': {
          'name': 'ક્ષય રોગ / ટીબી (Tuberculosis - T)',
          'desc': 'ટીબી એ માયકોબેક્ટેરિયમ ટ્યુબરક્યુલોસિસ નામના બેક્ટેરિયાથી થતો હવામાં ફેલાતો ચેપી રોગ છે જે ફેફસા પર હુમલો કરે છે.',
          'sym': '૩ અઠવાડિયા કે તેથી વધુ સમય સુધી સતત ખાંસી રહેવી, ગળફામાં લોહી આવવું, વજન ઘટવું, રાત્રે તાવ અને પરસેવો થવો.',
          'treat': 'ડૉક્ટરની સીધી દેખરેખ હેઠળ સળંગ ૬ મહિના સુધી ટીબીની દવાઓનો ડોટ્સ (DOTS) કોર્સ બિલકુલ ચૂક્યા વગર પૂરો કરો.',
          'advise': 'દવાઓ અધવચ્ચેથી ક્યારેય બંધ ન કરો, નહીંતર અત્યંત ઘાતક ડ્રગ-રેઝિસ્ટન્ટ ટીબી (MDR-TB) થઈ શકે છે. રસી મુકાવો.',
        },
        'u': {
          'name': 'પેશાબ માર્ગમાં ચેપ (UTI - U)',
          'desc': 'યુટીઆઈ એ પેશાબની પ્રણાલીમાં બેક્ટેરિયા ફેલાવવાનો ચેપ છે જે મોટેભાગે મૂત્રાશય અને મૂત્રમાર્ગને નુકસાન કરે છે.',
          'sym': 'વારંવાર પેશાબ જવાની તીવ્ર ઈચ્છા થવી, પેશાબ કરતી વખતે સખત બળતરા થવી અને પેશાબ ડહોળો કે દુર્ગંધયુક્ત આવવો.',
          'treat': 'ડૉક્ટરની સલાહ મુજબ એન્ટીબાયોટીક દવાઓનો ટૂંકો કોર્સ પૂરો કરો અને પેશાબ સાફ લાવવા પુષ્કળ પાણી પીવો.',
          'advise': 'રોજ પૂરતું પાણી પીવાની ટેવ રાખો. પેશાબ રોકી રાખવો નહીં. શૌચ બાદ પાછળથી આગળ સફાઈ ન કરવી.',
        },
        'v': {
          'name': 'અછબડા (Chickenpox - V)',
          'desc': 'અછબડા એ વેરિસેલા ઝોસ્ટર વાયરસથી થતો અત્યંત ચેપી રોગ છે જે હવા દ્વારા કે ફોલ્લાના સીધા સંપર્કથી ફેલાય છે.',
          'sym': 'આખા શરીરે ખંજવાળવાળા લાલ ફોલ્લા નીકળવા, તાવ આવવો, માથું દુખવું અને ભારે અશક્તિ વર્તાવી.',
          'treat': 'ખંજવાળ શાંત કરવા કેલેમાઈન લોશન લગાવો અને નવશેકા પાણીથી સ્નાન કરાવો. તાવ માટે ફક્ત પેરાસીટામોલ આપો.',
        },
        'w': {
          'name': 'વેસ્ટ નાઇલ વાયરસ (West Nile - W)',
          'desc': 'વેસ્ટ નાઇલ વાયરસ એ મચ્છરો દ્વારા ફેલાતો વાયરલ રોગ છે જે રાત્રે કરડતા ક્યુલેક્સ મચ્છરો દ્વારા ફેલાય છે.',
          'sym': 'મોટાભાગના કેસોમાં કોઈ લક્ષણો હોતા નથી. ૨૦% કેસોમાં તાવ, માથાનો દુખાવો, શરીરે ફોલ્લીઓ અને સોજો આવે છે.',
          'treat': 'આ રોગ માટે કોઈ ખાસ રસી કે દવા નથી. હોસ્પિટલમાં દાખલ કરી પ્રવાહી અને લક્ષણો ઘટાડવાની સારવાર આપવામાં આવે છે.',
          'advise': 'મચ્છરો કરડવાથી બચો. રાત્રે મચ્છર ભગાડવાની ક્રીમ (DEET) લગાવો અને ઘર પાસે જમા ગંદુ પાણી ખાલી કરો.',
        },
        'x': {
          'name': 'સૂકી ત્વચા (Xeroderma - X)',
          'desc': 'ઝેરોડર્મા એ ત્વચાના ઉપરના સ્તરમાં ભેજ ઓછો થવાને કારણે ત્વચા અત્યંત સૂકી, ખરબચડી અને ફાટી જવાની બિન-ચેપી સ્થિતિ છે.',
          'sym': 'નાહ્યા પછી ત્વચામાં સખત ખેંચાણ થવી, પતરી વળવી અને ત્વચા પર ઊંડી તિરાડો પડવી જેમાંથી લોહી પણ નીકળે.',
          'treat': 'નાહ્યા બાદ તુરંત તેલયુક્ત ક્રીમ, વેસેલિન કે પેટ્રોલિયમ જેલી લગાવો. નાહવા માટે સહેજ ગરમ પાણી જ વાપરવું.',
          'advise': 'હાનિકારક કેમિકલવાળા સાબુ અને આલ્કોહોલ યુક્ત સાધનો વાપરવા નહીં. શિયાળામાં ત્વચા સંભાળ રાખો.',
        },
        'y': {
          'name': 'પીળો તાવ (Yellow Fever - Y)',
          'desc': 'યેલો ફીવર એ મચ્છરોથી ફેલાતો તીવ્ર વાયરલ તાવ છે, જે આફ્રિકા અને અમેરિકાના ઉષ્ણકટિબંધ વિસ્તારોમાં જોવા મળે છે.',
          'sym': 'એકાએક ભારે તાવ આવવો, કમર અને સ્નાયુઓમાં તીવ્ર કળતર થવી, ઉબકા, ઉલટી અને છેલ્લે કમળો થવો.',
          'treat': 'કોઈ ખાસ એન્ટીવાયરલ ઇલાજ નથી. તબીબી દેખરેખ હેઠળ પ્રવાહી અને લક્ષણો ઘટાડવા માટેની સારવાર આપવામાં આવે છે.',
          'advise': 'પ્રભાવિત દેશોની મુસાફરી કરતા પહેલા ફરજિયાત યેલો ફીવર રસી મુકાવો, જે આજીવન સુરક્ષા આપે છે.',
        },
        'z': {
          'name': 'ઝીકા વાયરસ (Zika Virus - Z)',
          'desc': 'ઝીકા વાયરસ એ એડીસ મચ્છરથી ફેલાતો વાયરલ ચેપ છે, જે ગર્ભવતી મહિલાઓમાં ગર્ભસ્થ શિશુના મગજની ખામી માટે જવાબદાર છે.',
          'sym': 'ઝીણો તાવ આવવો, આંખો લાલ થવી (કંજંક્ટીવાઇટીસ), ચામડી પર લાલ ચકામા પડવા અને સાંધા-સ્નાયુમાં દુખાવો.',
          'treat': 'પૂરતો આરામ કરવો, ખૂબ પાણી અને પ્રવાહી પીવું અને તાવ માટે પેરાસીટામોલ લેવી. એસ્પિરિન બિલકુલ ન લેવી.',
          'advise': 'સગર્ભા સ્ત્રીઓએ જીકા પ્રભાવિત વિસ્તારોની મુસાફરી કરવી જોઈએ નહીં કારણ કે તે બાળક માટે અત્યંત જોખમી છે.',
        },
        'diabetes': {
          'name': 'ડાયાબિટીસ / મધુપ્રમેહ (Diabetes)',
          'desc': 'ડાયાબિટીસ એ એક લાંબા ગાળાનો ચયાપચયનો રોગ છે, જે લોહીમાં ગ્લુકોઝ (સુગર) નું પ્રમાણ વધે છે. લાંબા ગાળે આ હૃદય, આંખો, કિડની અને નસોને ગંભીર નુકસાન પહોંચાડી શકે છે.',
          'sym': 'વધુ પડતી તરસ લાગવી, વારંવાર પેશાબ થવો (ખાસ કરીને રાત્રે), થાક લાગવો, કારણ વગર વજન ઘટવું, ઝાંખું દેખાવું અને ઘા રૂઝાવામાં સમય લાગવો.',
          'treat': 'ઇન્સ્યુલિન ઇન્જેક્શન, ડૉક્ટરની સલાહ મુજબ લોહીમાં સુગર ઘટાડવાની ગોળીઓ (જેમ કે મેટફોર્મિન), સુગરની નિયમિત તપાસ અને સંતુલિત આહાર.',
          'advise': 'ખોરાકમાં ખાંડ અને કાર્બોહાઇડ્રેટ્સનું પ્રમાણ ઘટાડો. દરરોજ વ્યાયામ કરો. ડાયાબિટીસના દર્દીઓએ ખાસ કરીને પગની કાળજી રાખવી અને ઘા ન થવા દેવો.',
        },
        'typhoid': {
          'name': 'ટાઇફોઇડ તાવ (Typhoid)',
          'desc': 'ટાઇફોઇડ એ સાલ્મોનેલા ટાઇફી નામના બેક્ટેરિયાથી થતો ગંભીર ચેપ છે, જે દૂષિત ખોરાક અને પીવાના પાણી દ્વારા ફેલાય છે.',
          'sym': 'સતત વધતો તીવ્ર તાવ (૧૦૩-૧૦૪°F સુધી), માથાનો દુખાવો, પેટમાં દુખાવો, ભારે નબળાઈ, કબજિયાત અથવા ઝાડા અને છાતી પર ગુલાબી ચામડીના ચાઠા.',
          'treat': 'ડૉક્ટરની સલાહ અનુસાર યોગ્ય એન્ટીબાયોટીક્સ સારવાર. તાવ ઓછો થાય તો પણ દવાનો કોર્સ અધૂરો ન છોડો.',
          'advise': 'ઉકાળેલું કે શુદ્ધ કરેલું પાણી જ પીવો. જમતા પહેલા હાથ સાબુથી વ્યવસ્થિત ધોવો. ગરમાગરમ ખોરાક જ લો અને ખુલ્લા ખોરાકથી બચો.',
        },
        'cold': {
          'name': 'સામાન્ય શરદી અને ઉધરસ (Common Cold)',
          'desc': 'સામાન્ય શરદી એ નાક અને ગળાનો સામાન્ય વાયરલ ચેપ છે જે મોટે ભાગે રાઇનોવાયરસ દ્વારા ફેલાય છે અને જાતે જ મટી જાય છે.',
          'sym': 'નાક વહેવું અથવા બંધ થવું, ગળામાં બળતરા કે સોજો, છીંક આવવી, હળવી ઉધરસ, આંખોમાંથી પાણી આવવું અને હળવો તાવ કે શરીરનો દુખાવો.',
          'treat': 'પૂરતો આરામ, ગરમ પાણી કે પ્રવાહી ખોરાક લેવો, ગરમ પાણીની નાસ લેવી અને હળવા ગરમ પાણીના કોગળા કરવા.',
          'advise': 'વારંવાર સાબુથી હાથ ધોવાની ટેવ રાખો. બીમાર વ્યક્તિઓથી અંતર રાખો. ઉધરસ કે છીંક ખાતી વખતે મોં આડે રૂમાલ રાખો.',
        },
        'firstaid': {
          'name': 'તાત્કાલિક પ્રાથમિક સારવાર (Emergency First Aid)',
          'desc': 'પ્રાથમિક સારવાર એ અચાનક બીમાર કે ઇજાગ્રસ્ત બનેલ વ્યક્તિનો જીવ બચાવવા અને સ્થિતિ બગડતી અટકાવવા માટે અપાતી તાત્કાલિક અને કામચલાઉ મદદ છે.',
          'sym': 'કટોકટીની સ્થિતિઓ જેમ કે: વધુ પડતું લોહી વહેવું, દાઝવું, ગળામાં કંઈક ફસાઈ જવું (ગૂંગળામણ), સાપ કે કૂતરાનું કરડવું વગેરે.',
          'treat': 'લોહી વહેતું અટકાવવા: ઘા પર સ્વચ્છ કપડાથી દબાણ આપો. દાઝવા પર: ૧૦-૧૫ મિનિટ વહેતા ઠંડા પાણી નીચે રાખો. ગૂંગળામણ પર: પેટના ઉપરના ભાગે દબાણ આપો.',
          'advise': 'ઘર અને વાહનમાં હંમેશા ફર્સ્ટ એઇડ બોક્સ તૈયાર રાખો. કોઈપણ મોટી અકસ્માત કે ઇમરજન્સીમાં સમય બગાડ્યા વગર તુરંત ૧૦૮ એમ્બ્યુલન્સને ફોન કરો.',
        }
      }
    };

    // Attempt direct keyword matching in any of the three languages first
    String matchedChar = "";
    final words = queryLower.split(RegExp(r'\s+'));

    // Check English words
    final Map<String, String> englishKeywords = {
      "asthma": "a",
      "bronchitis": "b",
      "cholera": "c",
      "dengue": "d",
      "eczema": "e",
      "influenza": "f", "flu": "f",
      "gastroenteritis": "g", "diarrhea": "g",
      "heart": "h", "hypertension": "h", "bp": "h", "cardio": "h",
      "insomnia": "i", "sleep": "i",
      "jaundice": "j", "hepatitis": "j",
      "kidney": "k", "stone": "k",
      "lyme": "l",
      "malaria": "m",
      "covid": "n", "corona": "n", "sars": "n",
      "obesity": "o", "fat": "o",
      "pneumonia": "p",
      "q fever": "q",
      "rabies": "r", "dog": "r",
      "stroke": "s", "paralysis": "s",
      "tb": "t", "tuberculosis": "t",
      "uti": "u", "urinary": "u",
      "chickenpox": "v", "varicella": "v",
      "west nile": "w",
      "dry skin": "x", "xeroderma": "x",
      "yellow fever": "y",
      "zika": "z",
      "diabetes": "diabetes", "sugar": "diabetes",
      "typhoid": "typhoid",
      "cold": "cold", "cough": "cold", "coughing": "cold",
      "first aid": "firstaid", "firstaid": "firstaid", "choking": "firstaid", "burns": "firstaid", "first-aid": "firstaid",
    };

    for (var w in words) {
      for (var entry in englishKeywords.entries) {
        if (w.contains(entry.key)) {
          matchedChar = entry.value;
          break;
        }
      }
      if (matchedChar.isNotEmpty) {
        break;
      }
    }

    // Check Hindi words
    if (matchedChar.isEmpty) {
      final Map<String, String> hindiKeywords = {
        "दमा": "a", "अस्थमा": "a",
        "श्वसनिका": "b",
        "हैजा": "c",
        "डेंगू": "d",
        "खुजली": "e", "एक्जिमा": "e",
        "फ्लू": "f",
        "दस्त": "g",
        "दिल": "h", "उच्च रक्तचाप": "h", "बीपी": "h",
        "अनिद्रा": "i", "नींद": "i",
        "पीलिया": "j", "हेपेटाइटिस": "j",
        "पथरी": "k",
        "लाइम": "l",
        "मलेरिया": "m",
        "कोविड": "n", "कोरोना": "n",
        "मोटापा": "o",
        "निमोनिया": "p",
        "क्यू बुखार": "q",
        "रेबीज": "r", "कुत्ता": "r",
        "स्ट्रोक": "s", "लकवा": "s",
        "तपेदिक": "t", "टीबी": "t",
        "पेशाब": "u", "मूत्र": "u",
        "चेचक": "v",
        "नील वायरस": "w",
        "शुष्क त्वचा": "x",
        "पीला बुखार": "y",
        "जीका": "z",
        "मधुमेह": "diabetes", "शुगर": "diabetes", "डायबिटीज": "diabetes",
        "मियादी बुखार": "typhoid", "टाइफाइड": "typhoid", "टायफाइड": "typhoid",
        "सर्दी": "cold", "जुकाम": "cold", "खांसी": "cold",
        "प्राथमिक चिकित्सा": "firstaid", "प्राथमिक उपचार": "firstaid", "प्राथमिक सहायता": "firstaid", "फर्स्ट एड": "firstaid",
      };

      for (var entry in hindiKeywords.entries) {
        if (queryLower.contains(entry.key)) {
          matchedChar = entry.value;
          break;
        }
      }
    }

    // Check Gujarati words
    if (matchedChar.isEmpty) {
      final Map<String, String> gujaratiKeywords = {
        "શ્વાસ": "a", "અસ્થમા": "a",
        "બ્રોન્કાઇટિસ": "b",
        "કોલેરા": "c",
        "ડેન્ગ્યુ": "d",
        "ખરજવું": "e", "એક્ઝીમા": "e",
        "ફ્લૂ": "f",
        "ઝાડા-ઉલટી": "g",
        "હાર્ટ": "h", "બ્લડ પ્રેશર": "h", "બીપી": "h",
        "અનદ્રા": "i", "ઊંઘ": "i",
        "કમળો": "j", "હેપેટાઇટિસ": "j",
        "પથરી": "k",
        "લાઇમ": "l",
        "મેલેરિયા": "m",
        "કોરોના": "n",
        "મેદસ્વીતા": "o",
        "ન્યુમોનિયા": "p",
        "ક્યૂ તાવ": "q",
        "હડકવા": "r", "કૂતરા": "r",
        "લકવો": "s", "સ્ટ્રોક": "s",
        "ટીબી": "t", "ક્ષય": "t",
        "ચેપ": "u",
        "અછબડા": "v",
        "вест નાઇલ": "w",
        "સૂકી ત્વચા": "x",
        "પીળો તાવ": "y",
        "ઝીકા": "z",
        "ડાયાબિટીસ": "diabetes", "સુગર": "diabetes",
        "ટાઇફોઇડ": "typhoid",
        "શરદી": "cold", "ઉધરસ": "cold",
        "પ્રાથમિક સારવાર": "firstaid", "પ્રાથમિક ઉપચાર": "firstaid", "ફર્સ્ટ એઇડ": "firstaid",
      };

      for (var entry in gujaratiKeywords.entries) {
        if (queryLower.contains(entry.key)) {
          matchedChar = entry.value;
          break;
        }
      }
    }

    // Deep semantic symptom keyword search if still no direct match
    if (matchedChar.isEmpty) {
      // Stop words lists to clean user's described problem
      final stopWords = {
        "i", "have", "has", "had", "a", "the", "and", "or", "to", "in", "of", "with", "my", "is", "for", "on", "me", "am", "you", "your", "feel", "having", "suffering", "from", "problem", "say", "saying",
        "है", "हैं", "का", "की", "के", "में", "को", "से", "पर", "और", "या", "मुझे", "मेरा", "मेरी", "मेरे", "बुखार", "दर्द", "समस्या", "दिक्कत", "परेशानी", "हो", "रहा", "रही", "था", "थी",
        "છે", "હું", "મને", "મારું", "મારા", "તમે", "અને", "અથવા", "માટે", "થી", "પણ", "પર", "માં", "તાવ", "દુખાવો", "તકલીફ", "થાય"
      };

      // Filter query tokens to get clean search keywords
      final queryTokens = queryLower
          .replaceAll(RegExp(r'[^\w\s\u0900-\u097F\u0A80-\u0AFF]'), ' ')
          .split(RegExp(r'\s+'))
          .map((t) => t.trim())
          .where((t) => t.isNotEmpty && !stopWords.contains(t))
          .toList();

      if (queryTokens.isNotEmpty) {
        String bestKey = "";
        int highestScore = 0;

        // Perform cross-lingual search across all dictionaries concurrently
        dictionary.forEach((dictLang, dictData) {
          dictData.forEach((key, entry) {
            int score = 0;
            final name = (entry['name'] ?? "").toLowerCase();
            final desc = (entry['desc'] ?? "").toLowerCase();
            final sym = (entry['sym'] ?? "").toLowerCase();
            final treat = (entry['treat'] ?? "").toLowerCase();
            final advise = (entry['advise'] ?? "").toLowerCase();

            for (final token in queryTokens) {
              if (name.contains(token)) score += 5;
              if (desc.contains(token)) score += 3;
              if (sym.contains(token)) score += 2;
              if (treat.contains(token)) score += 1;
              if (advise.contains(token)) score += 1;
            }

            if (score > highestScore) {
              highestScore = score;
              bestKey = key;
            }
          });
        });

        // Set match if we have a reasonable score threshold (e.g. at least 2)
        if (highestScore >= 2) {
          matchedChar = bestKey;
        }
      }
    }

    // Direct single letter match fallback (e.g. user typed "A" or "a")
    if (matchedChar.isEmpty && queryLower.length == 1 && RegExp(r'^[a-z]$').hasMatch(queryLower)) {
      matchedChar = queryLower;
    }

    // Build the final response if a disease is matched
    if (matchedChar.isNotEmpty && dictionary[lang == "hi" ? "hi" : lang == "gu" ? "gu" : "en"]!.containsKey(matchedChar)) {
      final entry = dictionary[lang == "hi" ? "hi" : lang == "gu" ? "gu" : "en"]![matchedChar]!;
      sources = ["$matchedChar.md"];

      if (lang == "hi") {
        reply = "### ${entry['name']} (ऑफ़लाइन मित्र इंजन)\n\n"
            "**1. समस्या का विवरण (Description):**\n${entry['desc']}\n\n"
            "**2. प्रमुख लक्षण (Symptoms):**\n${entry['sym']}\n\n"
            "**3. चिकित्सा उपचार (Treatment):**\n${entry['treat']}\n\n"
            "**4. जन स्वास्थ्य सलाह (Advise):**\n${entry['advise']}";
      } else if (lang == "gu") {
        reply = "### ${entry['name']} (ઓફલાઇન મિત્ર એન્જિન)\n\n"
            "**1. સમસ્યાનું વર્ણન (Description):**\n${entry['desc']}\n\n"
            "**2. મુખ્ય લક્ષણો (Symptoms):**\n${entry['sym']}\n\n"
            "**3. તબીબી સારવાર (Treatment):**\n${entry['treat']}\n\n"
            "**4. જન આરોગ્ય સલાહ (Advise):**\n${entry['advise']}";
      } else {
        reply = "### ${entry['name']} (Offline Mitra Engine)\n\n"
            "**1. Description:**\n${entry['desc']}\n\n"
            "**2. Symptoms:**\n${entry['sym']}\n\n"
            "**3. Treatment:**\n${entry['treat']}\n\n"
            "**4. Advise:**\n${entry['advise']}";
      }
    } else {
      // General A-Z Directory index if no match
      if (lang == "hi") {
        reply = "नमस्ते! मैं निरोगी भारत हूँ (ऑफ़लाइन मोड में कार्यरत)।\n\n"
            "मेरे स्थानीय डेटाबेस में रोगों की एक **A से Z तक की सूची** सुरक्षित है। कृपया किसी रोग का नाम लिखें, या नीचे से कोई वर्ण (जैसे 'A' या 'M') लिखकर खोजें:\n\n"
            "**A** (दमा), **B** (ब्रोंकाइटिस), **C** (हैजा), **D** (डेंगू), **E** (एक्जिमा), **F** (फ्लू), **G** (दस्त), **H** (दिल का दौरा), **I** (अनिद्रा), **J** (पीलिया), **K** (पथरी), **L** (लाइम), **M** (मलेरिया), **N** (कोविड-19), **O** (मोटापा), **P** (निमोनिया), **Q** (क्यू बुखार), **R** (रेबीज), **S** (स्ट्रोक), **T** (टीबी), **U** (यूटीआई), **V** (चेचक), **W** (पश्चिम नील), **X** (शुष्क त्वचा), **Y** (पीला बुखार), **Z** (जीका)";
      } else if (lang == "gu") {
        reply = "નમસ્તે! હું નિરોગી ભારત છું (ઑફલાઇન મોડમાં કાર્યરત).\n\n"
            "મારા સ્થાનિક ડેટાબેઝમાં તમામ રોગોની **A થી Z સુધીની યાદી** છે. કૃપા કરીને કોઈ રોગનું નામ લખો, અથવા નીચેથી કોઈપણ અક્ષર (જેમ કે 'A' કે 'M') લખીને શોધો:\n\n"
            "**A** (દમા), **B** (બ્રોન્કાઇટિસ), **C** (કોલેરા), **D** (ડેન્ગ્યુ), **E** (એક્ઝીમા), **F** (ફ્લૂ), **G** (ઝાડા-ઉલટી), **H** (હાર્ટ એટેક), **I** (અનદ્રા), **J** (કમળો), **K** (પથરી), **L** (લાઇમ), **M** (મેલેરિયા), **N** (કોરોના), **O** (મેદસ્વીતા), **P** (ન્યુમોનિયા), **Q** (ક્યૂ તાવ), **R** (હડકવા), **S** (લકવો), **T** (ટીબી), **U** (ચેપ), **V** (અછબડા), **W** (વેસ્ટ નાઇલ), **X** (સૂકી ત્વચા), **Y** (પીળો તાવ), **Z** (ઝીકા)";
      } else {
        reply = "Hello! I am Nirogi Bharat (operating in Offline Fallback Mode).\n\n"
            "I have an extensive local **A-to-Z Diseases Directory** saved in my embedded database. Type any disease name or send any single letter (like 'A' or 'M') to explore:\n\n"
            "**A** (Asthma), **B** (Bronchitis), **C** (Cholera), **D** (Dengue), **E** (Eczema), **F** (Flu), **G** (Gastroenteritis), **H** (Heart Attack), **I** (Insomnia), **J** (Jaundice), **K** (Kidney Stones), **L** (Lyme), **M** (Malaria), **N** (COVID-19), **O** (Obesity), **P** (Pneumonia), **Q** (Q Fever), **R** (Rabies), **S** (Stroke), **T** (Tuberculosis), **U** (UTI), **V** (Chickenpox), **W** (West Nile), **X** (Xeroderma), **Y** (Yellow Fever), **Z** (Zika)";
      }
    }

    final disclaimer = lang == "hi"
        ? "\n\n---\n*⚠️ **महत्वपूर्ण अस्वीकरण (ऑफ़लाइन):** यह जानकारी केवल सामान्य जागरूकता के लिए है। यह पेशेवर डॉक्टर की सलाह का विकल्प नहीं है। किसी भी आपातकाल में तुरंत डॉक्टर से संपर्क करें।*"
        : lang == "gu"
            ? "\n\n---\n*⚠️ **મહત્વપૂર્ણ અસ્વીકરણ (ઓફલાઇન):** આ માહિતી માત્ર સામાન્ય જાગૃતિ માટે છે. તે વ્યાવસાયિક ડૉક્ટરની સલાહનો વિકલ્પ નથી. કટોકટીમાં તુરંત ડૉક્ટરનો સંપર્ક કરો.*"
            : "\n\n---\n*⚠️ **Medical Disclaimer (Offline):** This brief is for educational awareness only. It is not an alternative to licensed clinical consultation. Always consult a certified doctor in emergency.*";

    return {
      'response': reply + disclaimer,
      'language': lang,
      'sources': sources,
    };
  }

  static Map<String, dynamic> _calculateOfflineTriage(
      Map<String, bool> symptoms, Map<String, int> severity, int durationDays, String lang) {
    bool isHigh = symptoms['shortness_of_breath'] == true ||
        symptoms['chest_pain'] == true ||
        symptoms['bleeding'] == true ||
        durationDays >= 7;

    bool isMed = symptoms['fever'] == true &&
        (symptoms['chills'] == true || symptoms['joint_pain'] == true || symptoms['rash'] == true || durationDays >= 3);

    String riskLevel = "Low Risk";
    String assessment = "";
    List<String> advice = [];
    String disclaimer = "";

    if (isHigh) {
      riskLevel = "High Risk";
      if (lang == "hi") {
        assessment = "आपके लक्षण गंभीर श्रेणी के हैं। सांस लेने में कठिनाई या रक्तस्राव गंभीर बीमारी का संकेत है।";
        advice = [
          "बिना किसी देरी के निकटतम अस्पताल के आपातकालीन विभाग से संपर्क करें।",
          "घर पर स्वयं किसी गंभीर दवा का सेवन न करें।",
          "रोगी का ऑक्सीजन स्तर (SpO2) तुरंत मापें।"
        ];
        disclaimer = "अस्वीकरण: यह केवल सूचनात्मक मार्गदर्शन है। तुरंत डॉक्टर से संपर्क करें।";
      } else if (lang == "gu") {
        assessment = "તમારા લક્ષણો ગંભીર શ્રેણીના છે. શ્વાસ લેવામાં તકલીફ અથવા રક્તસ્રાવ ગંભીર રોગ સૂચવે છે.";
        advice = [
          "કોઈપણ વિલંબ વગર નજીકની હોસ્પિટલની ઇમરજન્સી સેવા મેળવો.",
          "જાતે કોઈ ભારે દવાઓ લેવાનું ટાળો.",
          "દર્દીનું ઓક્સિજન લેવલ (SpO2) ચેક કરો."
        ];
        disclaimer = "અસ્વીકરણ: આ માત્ર શૈક્ષણિક માહિતી છે. તરત જ ડૉક્ટરનો સંપર્ક કરો.";
      } else {
        assessment = "Your reported symptoms are flagged as high risk. Shortness of breath or bleeding indicates potential complications.";
        advice = [
          "Seek emergency clinical evaluation at the nearest hospital immediately.",
          "Check oxygen saturation levels (SpO2) without delay.",
          "Do not consume antibiotics or self-medicate."
        ];
        disclaimer = "Disclaimer: This tool is for educational purposes only and is not a substitute for professional medical care.";
      }
    } else if (isMed) {
      riskLevel = "Medium Risk";
      if (lang == "hi") {
        assessment = "बुखार के साथ जोड़ों में दर्द, ठंड लगना या चकत्ते आना डेंगू या मलेरिया जैसे संक्रमणों के लक्षण हो सकते हैं।";
        advice = [
          "अगले 24 घंटे में सामान्य चिकित्सक (General Physician) से मिलें।",
          "डॉक्टर की सलाह पर मलेरिया/डेंगू के लिए रक्त परीक्षण कराएं।",
          "बुखार के लिए केवल पैरासिटामोल लें, आईबुप्रोफेन/एस्पिरिन से बचें।"
        ];
        disclaimer = "अस्वीकरण: यह केवल सूचनात्मक मार्गदर्शन है।";
      } else if (lang == "gu") {
        assessment = "તાવ સાથે સાંધાનો દુખાવો કે ઠંડી લાગવી એ ડેન્ગ્યુ કે મેલેરિયા જેવા ચેપના લક્ષણો હોઈ શકે છે.";
        advice = [
          "આગામી ૨૪ કલાકમાં જનરલ ફિઝિશિયનનો સંપર્ક કરો.",
          "ડૉક્ટરની સલાહ મુજબ ડેન્ગ્યુ/મેલેરિયા માટે લોહીનો ટેસ્ટ કરાવો.",
          "તાવ માટે પેરાસીટામોલ લો. એસ્પિરિન કે આઈબુપ્રોફેન લેવાનું ટાળો."
        ];
        disclaimer = "અસ્વીકરણ: આ માત્ર શૈક્ષણિક માહિતી છે.";
      } else {
        assessment = "Your symptoms match a moderate risk profile. Fever with joint pains or chills suggests vector-borne infections.";
        advice = [
          "Consult a general physician within 24 hours.",
          "Obtain blood diagnostic testing for Dengue/Malaria as advised by a clinician.",
          "Manage fever with Paracetamol; strictly avoid Aspirin or Ibuprofen."
        ];
        disclaimer = "Disclaimer: For educational awareness only.";
      }
    } else {
      riskLevel = "Low Risk";
      if (lang == "hi") {
        assessment = "आपके लक्षण सामान्य सर्दी-जुकाम या मौसमी बदलाव से मेल खाते हैं।";
        advice = [
          "घर पर आराम करें और गुनगुना पानी पिएं।",
          "गले के दर्द के लिए गरारे करें और भाप लें।",
          "लक्षण 3 दिन से अधिक बने रहने पर डॉक्टर से परामर्श लें।"
        ];
        disclaimer = "अस्वीकरण: यह केवल सूचनात्मक मार्गदर्शन है।";
      } else if (lang == "gu") {
        assessment = "તમારા લક્ષણો સામાન્ય શરદી અથવા સામાન્ય વાયરલ તાવ જેવા લાગે છે.";
        advice = [
          "ઘરે આરામ કરો અને નવશેકું પાણી પીવો.",
          "ગળાના દુખાવા માટે ગરમ પાણીના કોગળા કરો અને નાસ લો.",
          "જો લક્ષણો ૩ દિવસથી વધુ રહે તો ડૉક્ટરને બતાવો."
        ];
        disclaimer = "અસ્વીકરણ: આ માત્ર શૈક્ષણિક માહિતી છે.";
      } else {
        assessment = "Your symptoms represent a low risk profile, typical of common cold or minor viral infections.";
        advice = [
          "Rest adequately at home and stay well-hydrated.",
          "Practice steam inhalation and gargle with warm saline water.",
          "Monitor symptoms and consult a doctor if they persist beyond 3 days."
        ];
        disclaimer = "Disclaimer: For educational awareness only.";
      }
    }

    return {
      'risk_level': riskLevel,
      'assessment': assessment,
      'advice': advice,
      'disclaimer': disclaimer,
    };
  }

  static Map<String, dynamic> _calculateOfflineSchedule(String birthDateStr, String lang) {
    DateTime dob;
    try {
      dob = DateTime.parse(birthDateStr);
    } catch (_) {
      dob = DateTime.now();
    }

    // Mock India scheduler calculations
    List<Map<String, String>> schedule = [];
    final List<Map<String, dynamic>> rawMetadata = [
      {"name": "BCG", "offset": 0, "age_en": "At Birth", "age_hi": "जन्म के समय", "age_gu": "જન્મ સમયે", "prevents_en": "Tuberculosis (TB)"},
      {"name": "OPV 0", "offset": 0, "age_en": "At Birth", "age_hi": "जन्म के समय", "age_gu": "જન્મ સમયે", "prevents_en": "Polio"},
      {"name": "Pentavalent 1", "offset": 42, "age_en": "6 Weeks", "age_hi": "6 सप्ताह", "age_gu": "6 અઠવાડિયા", "prevents_en": "Diphtheria, Whooping Cough, Tetanus, HepB, Hib"},
      {"name": "OPV 1", "offset": 42, "age_en": "6 Weeks", "age_hi": "6 सप्ताह", "age_gu": "6 અઠવાડિયા", "prevents_en": "Polio"},
      {"name": "Pentavalent 2", "offset": 70, "age_en": "10 Weeks", "age_hi": "10 सप्ताह", "age_gu": "10 અઠવાડિયા", "prevents_en": "Diphtheria, Whooping Cough, Tetanus, HepB, Hib"},
      {"name": "Pentavalent 3", "offset": 98, "age_en": "14 Weeks", "age_hi": "14 सप्ताह", "age_gu": "14 અઠવાડિયા", "prevents_en": "Diphtheria, Whooping Cough, Tetanus, HepB, Hib"},
      {"name": "MR 1", "offset": 270, "age_en": "9 Months", "age_hi": "9 महीने", "age_gu": "9 મહિના", "prevents_en": "Measles and Rubella"},
      {"name": "DPT Booster 1", "offset": 480, "age_en": "16-24 Months", "age_hi": "16-24 महीने", "age_gu": "16-24 મહિના", "prevents_en": "Diphtheria, Pertussis, Tetanus"},
    ];

    for (var raw in rawMetadata) {
      final due = dob.add(Duration(days: raw['offset'] as int));
      final monthsList = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
      final formattedDate = "${due.day.toString().padLeft(2, '0')} ${monthsList[due.month - 1]} ${due.year}";

      String age = raw['age_en'] as String;
      String prevents = raw['prevents_en'] as String;

      if (lang == 'hi') {
        age = raw['age_hi'] as String;
        if (raw['name'] == 'BCG') prevents = "तपेदिक (टीबी)";
        if (raw['name'] == 'OPV 0') prevents = "पोलियो";
        if (raw['name'].toString().contains('Pentavalent')) prevents = "डिप्थीरिया, काली खांसी, टिटनेस, हेपेटाइटिस बी, हिब";
        if (raw['name'] == 'MR 1') prevents = "खसरा और रूबेला";
      } else if (lang == 'gu') {
        age = raw['age_gu'] as String;
        if (raw['name'] == 'BCG') prevents = "ટ્યુબરક્યુલોસિસ (ટીબી)";
        if (raw['name'] == 'OPV 0') prevents = "પોલિયો";
        if (raw['name'].toString().contains('Pentavalent')) prevents = "ડિફ્થેરિયા, કાળી ખાંસી, ધનુર, હિપેટાઇટિસ બી, હીબ";
        if (raw['name'] == 'MR 1') prevents = "ઓરી અને રૂબેલા";
      }

      schedule.add({
        "name": raw['name'] as String,
        "full_name": "${raw['name']} Vaccine",
        "due_age": age,
        "due_date": formattedDate,
        "prevents": prevents,
        "dosage_route": "Recommended Dose and Route",
      });
    }

    return {
      'birth_date': birthDateStr,
      'schedule': schedule,
    };
  }

  static Map<String, dynamic> _getOfflineAlerts(String lang) {
    List<Map<String, dynamic>> alerts = [];

    if (lang == "hi") {
      alerts = [
        {
          "id": "outbreak_001",
          "state": "दिल्ली और एनसीआर",
          "disease": "डेंगू का बढ़ता प्रकोप",
          "risk_level": "High",
          "headline": "नगर निगम प्रभागों में डेंगू के मामलों में भारी उछाल दर्ज",
          "description": "बारिश के बाद मच्छरों का प्रजनन स्थल अत्यधिक बढ़ गया है। जलभराव को रोकने के लिए घरों के कूलर और बर्तनों को साफ रखें।",
          "precautions": [
            "एयर कूलर और गमलों से जमा पानी खाली करें।",
            "मच्छर भगाने वाली क्रीम का प्रयोग करें।"
          ]
        },
        {
          "id": "outbreak_002",
          "state": "महाराष्ट्र",
          "disease": "मलेरिया चेतावनी",
          "risk_level": "Moderate",
          "headline": "तटीय क्षेत्रों में मलेरिया निगरानी सक्रिय",
          "description": "तटीय क्षेत्रों में रुके हुए पानी के कारण एनाफिलीज मच्छर बढ़ रहे हैं। बुखार होने पर तुरंत खून की जांच कराएं।",
          "precautions": [
            "हमेशा मच्छरदानी के नीचे सोएं।",
            "ठंड और कंपकंपी के साथ बुखार आने पर तुरंत रिपोर्ट करें।"
          ]
        }
      ];
    } else if (lang == "gu") {
      alerts = [
        {
          "id": "outbreak_001",
          "state": "દિલ્હી અને એનસીઆર",
          "disease": "ડેન્ગ્યુનો વધતો પ્રકોપ",
          "risk_level": "High",
          "headline": "મ્યુનિસિપલ ડિવિઝનોમાં ડેન્ગ્યુના કેસોમાં મોટો ઉછાળો",
          "description": "વરસાદ બાદ મચ્છરોનું ઉત્પત્તિ સ્થાન વધી ગયું છે. ઘરોમાં પાણી ભરાઈ ન રહે તેનું ખાસ ધ્યાન રાખો.",
          "precautions": [
            "કૂલર અને કુંડામાંથી ભરાયેલું પાણી ખાલી કરો.",
            "બહાર જતી વખતે મચ્છર ભગાડવાની ક્રીમ વાપરો."
          ]
        },
        {
          "id": "outbreak_002",
          "state": "મહારાષ્ટ્ર",
          "disease": "મેલેરિયા ચેતવણી",
          "risk_level": "Moderate",
          "headline": "દરિયાકાંઠાના વિસ્તારોમાં મેલેરિયા દેખરેખ સક્રિય",
          "description": "દરિયાકાંઠાના વિસ્તારોમાં મચ્છરોની સંખ્યા વધી રહી છે. તાવ આવતા જ તરત લોહીનો ટેસ્ટ કરાવો.",
          "precautions": [
            "હંમેશા મચ્છરદાની નીચે જ સુવો.",
            "ધ્રुજારી સાથે તાવ આવે તો વિલંબ વગર ડૉક્ટરને બતાવો."
          ]
        }
      ];
    } else {
      alerts = [
        {
          "id": "outbreak_001",
          "state": "Delhi & NCR",
          "disease": "Dengue Surge",
          "risk_level": "High",
          "headline": "Spike in Dengue Cases Reported across Municipal Divisions",
          "description": "Aedes mosquito breeding sites are exponentially increasing due to stagnant rain waters. Vector control is actively fogging.",
          "precautions": [
            "Empty standing water weekly from pots and coolers.",
            "Wear long-sleeved clothing and apply DEET insect repellent."
          ]
        },
        {
          "id": "outbreak_002",
          "state": "Maharashtra",
          "disease": "Malaria Watch",
          "risk_level": "Moderate",
          "headline": "Pre-Monsoon Malaria Watch Activated in Coastal Zones",
          "description": "Construction stagnant waters have triggered an uptick in Anopheles count. Early fever checks are advised.",
          "precautions": [
            "Sleep under long-lasting insecticidal nets (LLINs).",
            "Immediately check for malaria upon onset of chills and cyclic fevers."
          ]
        }
      ];
    }

    return {'alerts': alerts};
  }
}
