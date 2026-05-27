import os
import urllib.request
import json
from typing import List, Dict, Any
from app.core.rag_engine import RAGEngine

class ResponseGenerator:
    def __init__(self, rag_engine: RAGEngine):
        self.rag_engine = rag_engine
        
        # Load API keys from environment
        self.gemini_key = os.getenv("GEMINI_API_KEY")
        self.openai_key = os.getenv("OPENAI_API_KEY")
        self.groq_key = os.getenv("GROQ_API_KEY")
        self.gemini_base_url = os.getenv("GEMINI_BASE_URL", "https://generativelanguage.googleapis.com").rstrip("/")

        # Static response fallbacks when offline or no API keys are provided
        self.local_faqs = {
            "en": {
                "dengue": (
                    "### Dengue Fever Information\n\n"
                    "**Transmission:** Transmitted by female *Aedes aegypti* mosquitoes, which bite during daytime hours.\n\n"
                    "**Key Symptoms:**\n"
                    "- Sudden high fever (up to 104°F)\n"
                    "- Severe headache & pain behind the eyes\n"
                    "- Extreme muscle and joint pain ('break-bone fever')\n"
                    "- Nausea, vomiting, and skin rashes\n\n"
                    "**Prevention Checklist:**\n"
                    "1. **Clear standing water** weekly from coolers, pots, and buckets.\n"
                    "2. Use mosquito repellents containing DEET, Picaridin, or IR3535.\n"
                    "3. Sleep under insecticide-treated bed nets.\n\n"
                    "**Treatment & Safety Warning:**\n"
                    "- Maintain intense oral hydration (Water, ORS, Coconut water).\n"
                    "- **STRICTLY AVOID NSAIDs** like Ibuprofen, Aspirin, or Naproxen, as they can cause severe internal bleeding. Only use **Paracetamol** for fever."
                ),
                "malaria": (
                    "### Malaria Information\n\n"
                    "**Transmission:** Spread through the bite of infected female *Anopheles* mosquitoes, mostly active between dusk and dawn.\n\n"
                    "**Key Symptoms:**\n"
                    "- Cyclic episodes of high fever\n"
                    "- Shaking chills followed by profuse sweating\n"
                    "- Headache, fatigue, and muscle aches\n"
                    "- Anemia or Jaundice (yellowing of skin/eyes)\n\n"
                    "**Prevention Checklist:**\n"
                    "1. Use Long-Lasting Insecticidal Nets (LLINs).\n"
                    "2. Support local municipal indoor residual spraying (IRS).\n"
                    "3. Clear weeds and drain swampy patches around your home.\n\n"
                    "**Treatment:** Requires rapid blood diagnostic testing (RDT) and completion of full antimalarial drug regimens (like ACT) prescribed by a doctor."
                ),
                "covid": (
                    "### COVID-19 Information\n\n"
                    "**Transmission:** Spreads through respiratory droplets when breathing, coughing, or talking.\n\n"
                    "**Prevention Protocol:**\n"
                    "- Get fully vaccinated and receive boosters.\n"
                    "- Wear high-quality masks (N95) in crowded indoor areas.\n"
                    "- Keep rooms well-ventilated; wash hands frequently.\n\n"
                    "**Emergency Warning:** Seek immediate emergency clinical care if SpO2 drops below 94% or if chest pain and breathing difficulties arise."
                ),
                "vaccination": (
                    "### National Immunization Schedule of India\n\n"
                    "Routine vaccines protect infants from highly infectious, life-threatening diseases:\n"
                    "- **At Birth:** BCG (Tuberculosis protection), OPV 0 (Oral Polio), Hepatitis B Birth Dose.\n"
                    "- **At 6, 10, & 14 Weeks:** Pentavalent (Diphtheria, Pertussis, Tetanus, Hep B, Hib), Rotavirus Vaccine, OPV, fractional IPV, and Pneumococcal Conjugate Vaccine (PCV).\n"
                    "- **At 9 Months:** Measles-Rubella (MR 1st Dose), PCV Booster, Vitamin A.\n"
                    "- **At 16-24 Months:** MR 2nd Dose, DPT Booster 1, OPV Booster.\n"
                    "- **At 5-6 Years:** DPT Booster 2."
                ),
                "hygiene": (
                    "### Water, Sanitation, and Hygiene (WASH) Guide\n\n"
                    "**Clean Water Treatment:**\n"
                    "- **Boiling:** Keep water at a rolling boil for 1 full minute to kill pathogens.\n"
                    "- **Filtration:** Use modern RO/UV filters to strip chemical and biological contaminants.\n"
                    "- **Storage:** Always store drinking water in covered, narrow-necked vessels.\n\n"
                    "**Five Steps of Proper Handwashing:**\n"
                    "1. **Wet** hands with clean water.\n"
                    "2. **Lather** with soap (include backs of hands, under nails, between fingers).\n"
                    "3. **Scrub** for at least 20 seconds.\n"
                    "4. **Rinse** thoroughly under clean running water.\n"
                    "5. **Dry** with a clean single-use towel."
                )
            },
            "hi": {
                "dengue": (
                    "### डेंगू बुखार की जानकारी\n\n"
                    "**प्रसार:** डेंगू वायरस संक्रमित मादा एडीज (Aedes) मच्छर के काटने से फैलता है, जो मुख्य रूप से दिन में काटते हैं।\n\n"
                    "**मुख्य लक्षण:**\n"
                    "- अचानक तेज बुखार (104°F तक)\n"
                    "- आंखों के पीछे दर्द और गंभीर सिरदर्द\n"
                    "- मांसपेशियों और जोड़ों में तेज दर्द ('हड्डी तोड़ बुखार')\n"
                    "- जी मिचलाना, उल्टी और त्वचा पर लाल चकत्ते\n\n"
                    "**बचाव के उपाय:**\n"
                    "1. एयर कूलर, गमलों और बर्तनों में **पानी जमा न होने दें**।\n"
                    "2. बाहर जाते समय डीईईटी (DEET) युक्त मच्छर भगाने वाली क्रीम का प्रयोग करें।\n"
                    "3. रात और दिन में सोते समय मच्छरदानी का प्रयोग करें।\n\n"
                    "**उपचार और सुरक्षा चेतावनी:**\n"
                    "- प्रचुर मात्रा में तरल पदार्थ पीते रहें (पानी, ओआरएस, नारियल पानी)।\n"
                    "- **आईबुप्रोफेन या एस्पिरिन जैसी दवाओं का सेवन बिल्कुल न करें** क्योंकि इनसे रक्तस्राव (इंटरनल ब्लीडिंग) का खतरा बढ़ जाता है। बुखार कम करने के लिए केवल **पैरासिटामोल** लें।"
                ),
                "malaria": (
                    "### मलेरिया की जानकारी\n\n"
                    "**प्रसार:** संक्रमित मादा एनोफिलीज (Anopheles) मच्छर के काटने से फैलता है, जो शाम और सुबह के बीच सक्रिय होते हैं।\n\n"
                    "**मुख्य लक्षण:**\n"
                    "- कंपकंपी और ठंड लगने के साथ तेज बुखार आना\n"
                    "- बुखार उतरते समय अत्यधिक पसीना आना\n"
                    "- सिरदर्द, थकान और शरीर में दर्द\n"
                    "- पीलिया या गंभीर खून की कमी होना\n\n"
                    "**बचाव के उपाय:**\n"
                    "1. कीटनाशक उपचारित मच्छरदानी (LLIN) का प्रयोग करें।\n"
                    "2. घर के आस-पास जंगली झाड़ियों और गड्ढों में जमे पानी को साफ करें।\n"
                    "3. नगर पालिका के फॉगिंग अभियान में सहयोग करें।\n\n"
                    "**उपचार:** बुखार होने पर तुरंत खून की जांच करवाएं और डॉक्टर द्वारा लिखी गई एंटी-मलेरिया दवाओं का पूरा कोर्स समाप्त करें।"
                ),
                "covid": (
                    "### कोविड-19 (कोरोनावायरस) की जानकारी\n\n"
                    "**प्रसार:** संक्रमित व्यक्ति के खांसने, छींकने या सांस लेने के दौरान निकलने वाली बूंदों से फैलता है।\n\n"
                    "**बचाव के उपाय:**\n"
                    "- कोरोना के दोनों टीके और बूस्टर खुराक अवश्य लगवाएं।\n"
                    "- भीड़-भाड़ वाले बंद स्थानों पर एन95 (N95) मास्क पहनें।\n"
                    "- हाथों को नियमित रूप से साबुन और पानी से 20 सेकंड तक धोएं।\n\n"
                    "**आपातकालीन चेतावनी:** यदि ऑक्सीजन का स्तर (SpO2) 94% से नीचे चला जाए या सांस लेने में बहुत कठिनाई हो, तो तुरंत अस्पताल जाएं।"
                ),
                "vaccination": (
                    "### भारत का राष्ट्रीय टीकाकरण कार्यक्रम\n\n"
                    "शिशुओं को घातक बीमारियों से बचाने के लिए नियमित टीकाकरण आवश्यक है:\n"
                    "- **जन्म के समय:** बीसीजी (टीबी से बचाव), ओपीवी 0 (पोलियो बूंद), हेपेटाइटिस बी।\n"
                    "- **6, 10, और 14 सप्ताह:** पेंटावेलेंट (डिप्थीरिया, काली खांसी, टिटनेस, हेपेटाइटिस बी, हिब), रोटावायरस टीका, ओपीवी, पीसीवी।\n"
                    "- **9 महीने:** खसरा-रूबेला (MR पहला टीका), पीसीवी बूस्टर, विटामिन ए।\n"
                    "- **16-24 महीने:** एमआर दूसरा टीका, डीपीटी बूस्टर 1, ओपीवी बूस्टर।"
                ),
                "hygiene": (
                    "### जल, स्वच्छता और स्वच्छता (WASH) गाइड\n\n"
                    "**पीने के पानी को शुद्ध करना:**\n"
                    "- **उबालना:** कीटाणुओं को मारने के लिए पानी को 1 मिनट तक पूरी तरह उबालें।\n"
                    "- **फिल्टर:** पानी के रासायनिक और जैविक कचरे को साफ करने के लिए आधुनिक आरओ या यूवी फिल्टर का उपयोग करें।\n\n"
                    "**हाथ धोने के 5 चरण:**\n"
                    "1. हाथों को साफ पानी से **गीला** करें और साबुन लगाएं।\n"
                    "2. हाथों को रगड़कर **झाग** बनाएं (नाखूनों के नीचे और उंगलियों के बीच भी)।\n"
                    "3. कम से कम 20 सेकंड तक हाथों को **रगड़ें**।\n"
                    "4. साफ बहते पानी से हाथों को **धोएं**।\n"
                    "5. साफ तौलिये से हाथों को **सुखाएं**।"
                )
            },
            "gu": {
                "dengue": (
                    "### ડેન્ગ્યુ તાવ વિશે માહિતી\n\n"
                    "**પ્રસાર:** સંક્રમિત માદા એડીસ (Aedes) મચ્છર કરડવાથી ફેલાય છે, જે સામાન્ય રીતે દિવસ દરમિયાન કરડે છે.\n\n"
                    "**મુખ્ય લક્ષણો:**\n"
                    "- અચાનક ભારે તાવ આવવો (104°F સુધી)\n"
                    "- આંખોની પાછળ દુખાવો અને અસહ્ય માથાનો દુખાવો\n"
                    "- સ્નાયુઓ અને સાંધાઓનો અસહ્ય દુખાવો ('હાડકા તોડ તાવ')\n"
                    "- ઉબકા, ઉલટી અને ચામડી પર લાલ ચકામા\n\n"
                    "**બચાવના ઉપાયો:**\n"
                    "1. કૂલર, કુંડા કે વાસણોમાં **પાણી ભરાઈ રહેવા ન દો**.\n"
                    "2. બહાર જતી વખતે મચ્છર ભગાડતી ક્રીમ કે સ્પ્રેનો ઉપયોગ કરો.\n"
                    "3. રાત્રે અને દિવસે સૂતી વખતે મચ્છરદાનીનો ઉપયોગ આગ્રહપૂર્વક કરો.\n\n"
                    "**સારવાર અને સાવચેતી:**\n"
                    "- પુષ્કળ પ્રમાણમાં પ્રવાહી (નાળિયેર પાણી, ઓઆરએસ કે પાણી) પીવો.\n"
                    "- **આઇબુપ્રોફેન કે એસ્પિરિન જેવી દવાઓ બિલકુલ ન લો** કારણ કે તેનાથી આંતરિક રક્તસ્ત્રાવ થવાનું જોખમ રહે છે. તાવ માટે માત્ર **પેરાસીટામોલ** નો જ ઉપયોગ કરવો."
                ),
                "malaria": (
                    "### મેલેરિયા વિશે માહિતી\n\n"
                    "**પ્રસાર:** સંક્રમિત માદા એનોફિલીસ (Anopheles) મચ્છર કરડવાથી ફેલાય છે, જે સાંજે અને સવારની વચ્ચે વધુ સક્રિય હોય છે.\n\n"
                    "**મુખ્ય લક્ષણો:**\n"
                    "- ધ્રુજારી અને ઠંડી લાગવા સાથે એકાંતરે તાવ આવવો\n"
                    "- તાવ ઉતરતી વખતે ભારે પરસેવો વળવો\n"
                    "- માથાનો દુખાવો, અશક્તિ અને શરીરમાં કળતર થવી\n\n"
                    "**બચાવના ઉપાયો:**\n"
                    "1. જંતુનાશક દવાયુક્ત મચ્છરદાની (LLIN) નો ઉપયોગ કરો.\n"
                    "2. ઘરની આજુબાજુની ઝાડીઓ સાફ કરો અને ભરાયેલા પાણીના ખાબોચિયા ખાલી કરો.\n\n"
                    "**સારવાર:** તાવ આવતા જ તરત લોહીનો ટેસ્ટ કરાવો અને ડૉક્ટર દ્વારા પ્રિસ્ક્રાઇબ કરેલ ગોળીઓનો કોર્સ અધૂરો ન છોડો."
                ),
                "covid": (
                    "### કોવિડ-19 (કોરોનાવાયરસ) માહિતી\n\n"
                    "**પ્રસાર:** સંક્રમિત વ્યક્તિના ખાંસી કે છીંક ખાવાથી હવામાં ફેલાતા ડ્રોપલેટ્સથી ફેલાય છે.\n\n"
                    "**બચાવના નિયમો:**\n"
                    "- વેક્સિનના બંને ડોઝ અને બૂસ્ટર ડોઝ સમયસર મેળવો.\n"
                    "- ભીડવાળી જગ્યાએ હંમેશા ઉચ્ચ ગુણવત્તાવાળો N95 માસ્ક પહેરો.\n"
                    "- સાબુ અને પાણીથી ૨૦ સેકન્ડ સુધી હાથ વારંવાર ધોવો.\n\n"
                    "**ટોચની ચેતવણી:** જો ઓક્સિજન લેવલ (SpO2) 94% થી ઓછું થાય કે શ્વાસ લેવામાં તકલીફ થાય તો તાત્કાલિક હોસ્પિટલનો સંપર્ક કરો."
                ),
                "vaccination": (
                    "### ભારતનું રાષ્ટ્રીય રસીકરણ પત્રક\n\n"
                    "બાળકોને ગંભીર રોગોથી બચાવવા માટે સમયસર રસીકરણ અનિવાર્ય છે:\n"
                    "- **જન્મ સમયે:** बीसीजी (ટીબી સામે રક્ષણ), ઓપીવી 0 (પોલિયો ટીપાં), હિપેટાઇટિસ બી બર્થ ડોઝ.\n"
                    "- **6, 10, અને 14 અઠવાડિયા:** પેન્ટાવેલેન્ટ (ડિફ્થેરિયા, કાળી ખાંસી, ધનુર, હિપેટાઇટિસ બી, હીબ), રોટાવાયરસ રસી, ઓપીવી, પીસીવી.\n"
                    "- **9 મહિના:** ઓરી અને રૂબેલા (MR પ્રથમ ડોઝ), પીસીવી બૂસ્ટર, વિટામિન એ.\n"
                    "- **16-24 મહિના:** એમઆર બીજો ડોઝ, ડીપીટી બૂસ્ટર ૧."
                ),
                "hygiene": (
                    "### જળ, સ્વચ્છતા અને આરોગ્ય (WASH) માર્ગદર્શિકા\n\n"
                    "**પીવાનું પાણી શુદ્ધ કરવાની રીતો:**\n"
                    "- **ઉકાળવું:** પાણીને પૂરી ૧ મિનિટ સુધી ઉકાળો જેથી કીટાણુઓ નાશ પામે.\n"
                    "- **ગાળણ:** કેમિકલ અને બેક્ટેરિયા દૂર કરવા માટે RO કે UV ફિલ્ટર વાપરો.\n\n"
                    "**હાથ ધોવાના ૫ તબક્કા:**\n"
                    "1. હાથને ચોખ્ખા પાણીથી **ભીના** કરી સાબુ લગાવો.\n"
                    "2. હાથ મસળીને **સાબુનો ફીણ** બનાવો (નખની અંદર અને આંગળીઓ વચ્ચે પણ).\n"
                    "3. ઓછામાં ઓછી ૨૦ સેકન્ડ સુધી હાથ **ઘસો**.\n"
                    "4. વહેતા ચોખ્ખા પાણીથી હાથ બરાબર **ધોઈ નાખો**.\n"
                    "5. ચોખ્ખા નેપકીનથી હાથ **લૂછી લો**."
                )
            }
        }

    def generate_response(self, query: str, language: str = "en", persona: str = None) -> Dict[str, Any]:
        """
        Generates public health advice by combining retrieved RAG context.
        Leverages Gemini or OpenAI API if key is present, otherwise falls back
        to highly structured local templated response.
        """
        retrieved_chunks = self.rag_engine.retrieve(query, top_k=3)
        sources = list(set([chunk["source"] for chunk, _ in retrieved_chunks]))
        
        # Build document context from RAG
        context_str = ""
        for i, (chunk, score) in enumerate(retrieved_chunks):
            context_str += f"\n[Context Chunk {i+1} from {chunk['source']}]:\n{chunk['content']}\n"
            
        # Try dynamic LLM generation if API Key is available
        if self.groq_key:
            response_text = self._call_groq_api(query, context_str, language)
            if response_text:
                return {
                    "response": response_text,
                    "language": language,
                    "sources": sources
                }

        if self.gemini_key:
            response_text = self._call_gemini_api(query, context_str, language, persona)
            if response_text:
                return {
                    "response": response_text,
                    "language": language,
                    "sources": sources
                }
                
        if self.openai_key:
            response_text = self._call_openai_api(query, context_str, language, persona)
            if response_text:
                return {
                    "response": response_text,
                    "language": language,
                    "sources": sources
                }

        # Fallback: High Quality Rule-Based Template compiler using localized knowledge base mappings
        query_lower = query.lower()
        topic = "general"
        
        if "dengue" in query_lower or "डेंगू" in query_lower or "ડેન્ગ્યુ" in query_lower:
            topic = "dengue"
        elif "malaria" in query_lower or "मलेरिया" in query_lower or "મેલેરિયા" in query_lower:
            topic = "malaria"
        elif "covid" in query_lower or "corona" in query_lower or "कोविड" in query_lower or "કોરોના" in query_lower:
            topic = "covid"
        elif "vaccin" in query_lower or "teeka" in query_lower or "टीका" in query_lower or "રસી" in query_lower:
            topic = "vaccination"
        elif "hygiene" in query_lower or "wash" in query_lower or "clean" in query_lower or "पानी" in query_lower or "स्वच्छता" in query_lower or "પાણી" in query_lower:
            topic = "hygiene"

        # Fetch matching local article template
        lang_faqs = self.local_faqs.get(language, self.local_faqs["en"])
        
        if topic != "general" and topic in lang_faqs:
            core_content = lang_faqs[topic]
        else:
            # Construct dynamic synthesis from indexed chunks if found
            if retrieved_chunks:
                core_content = "### Public Health Guidelines (Synthesized from Knowledge Base)\n\n"
                for chunk, _ in retrieved_chunks:
                    core_content += f"*   **{chunk['section']}**: {chunk['content']}\n\n"
            else:
                # Default generic greeting and helpful suggestions
                if language == "hi":
                    core_content = (
                        "नमस्ते! मैं आपका जन स्वास्थ्य सहायक (निरोगी भारत) हूँ।\n\n"
                        "मैं निम्नलिखित विषयों पर प्रामाणिक जानकारी प्रदान कर सकता हूँ:\n"
                        "- **डेंगू और मलेरिया** जैसे मच्छर जनित रोग और उनसे बचाव के तरीके।\n"
                        "- **कोविड-19** के लक्षण, बचाव और प्रबंधन।\n"
                        "- भारत का **राष्ट्रीय टीकाकरण कार्यक्रम** (शिशु वैक्सीन कैलेंडर)।\n"
                        "- **पेयजल की स्वच्छता** और हाथ धोने की सही विधि (WASH guidelines)।\n\n"
                        "कृपया कोई विशिष्ट स्वास्थ्य प्रश्न पूछें (जैसे: 'डेंगू से कैसे बचें?' या 'पोलियो का टीका कब लगता है?')."
                    )
                elif language == "gu":
                    core_content = (
                        "નમસ્તે! હું આપનો જન આરોગ્ય મિત્ર (નિરોગી ભારત) છું.\n\n"
                        "હું આપને નીચેના વિષયો પર પ્રમાણિત માહિતી આપી શકું છું:\n"
                        "- **ડેન્ગ્યુ અને મેલેરિયા** જેવા મચ્છરજનિત રોગો અને તેનાથી બચવાના ઉપાયો.\n"
                        "- **કોવિડ-19** ના લક્ષણો, સાવચેતી અને સારવાર.\n"
                        "- ભારતનું **રાષ્ટ્રીય રસીકરણ પત્રક** (બાળકોનું રસી પત્રક).\n"
                        "- **પીવાના પાણીની સ્વચ્છતા** અને હાથ ધોવાની સાચી પદ્ધતિ (WASH guidelines).\n\n"
                        "કૃપા કરીને આપનો ચોક્કસ પ્રશ્ન પૂછો (જેમ કે: 'ડેન્ગ્યુથી કઈ રીતે બચવું?' કે 'પોલિયોની રસી ક્યારે મુકાય?')."
                    )
                else:
                    core_content = (
                        "Hello! I am your AI Public Health Assistant (Nirogi Bharat).\n\n"
                        "I am trained to offer validated medical guidelines regarding:\n"
                        "- **Dengue & Malaria** vector control, precautions, and safe treatments.\n"
                        "- **COVID-19** respiratory sanitation, isolation, and vaccines.\n"
                        "- **National Immunization Schedule of India** for child milestones.\n"
                        "- **Safe drinking water** purification (Boiling, Chlorine, RO) and hand washing.\n\n"
                        "Ask me a specific question (e.g., 'How to prevent Malaria?', 'What is the BCG vaccine used for?', 'How to purify drinking water?')."
                    )

        # Standard safety notice to append
        if language == "hi":
            disclaimer = "\n\n---\n*⚠️ **महत्वपूर्ण अस्वीकरण:** यह जानकारी केवल सामान्य जागरूकता और शैक्षिक उद्देश्यों के लिए है। यह पेशेवर डॉक्टर की सलाह का विकल्प नहीं है। किसी भी दवा को शुरू करने से पहले या आपातकाल में डॉक्टर से अवश्य संपर्क करें।*"
        elif language == "gu":
            disclaimer = "\n\n---\n*⚠️ **મહત્વપૂર્ણ અસ્વીકરણ:** આ માહિતી માત્ર સામાન્ય જાગૃતિ અને શૈક્ષણિક હેતુઓ માટે છે. તે વ્યાવસાયિક ડૉક્ટરની સલાહનો વિકલ્પ નથી. કોઈપણ દવા શરૂ કરતા પહેલા કે તાત્કાલિક સ્થિતિમાં લાયસન્સ ધરાવતા ડૉક્ટરની સલાહ લો.*"
        else:
            disclaimer = "\n\n---\n*⚠️ **Medical Disclaimer:** This informational brief is intended solely for educational awareness. It is not an alternative to licensed clinical diagnosis, consulting, or medical treatment. Always consult a certified doctor in case of medical concerns or emergency.*"

        compiled_response = core_content + disclaimer
        
        return {
            "response": compiled_response,
            "language": language,
            "sources": sources
        }

    def _call_gemini_api(self, query: str, context: str, language: str, persona: str = None) -> str:
        """Invokes the Gemini API using native python libraries."""
        url = f"{self.gemini_base_url}/v1beta/models/gemini-3.5-flash:generateContent?key={self.gemini_key}"
        
        # Select persona instruction
        persona_style = (
            "You are Dr. Aarav, an expert General Physician persona. You focus on general medicine, chronic illnesses, diagnostic insights, and structured care plans with professional bedside manner."
        )
        if persona == "nurse":
            persona_style = (
                "You are Sister Priya, an empathetic Triage and Emergency Nurse persona. You focus on quick symptom checks, analyzing severity levels, and providing comforting, actionable next-steps and first-aid recommendations."
            )
        elif persona == "uncle":
            persona_style = (
                "You are Uncle Shravan, a friendly and experienced Immunization and Outbreak Specialist persona. You guide families on children vaccination timelines, transmission prevention, and home hygiene with a warm, caring uncle-like tone."
            )

        # System instructions enforcing empathetic clinical communication, WHO grounding, and versatile answering
        system_instruction = (
            f"{persona_style}\n\n"
            "You are part of Nirogi Bharat, an expert, highly compassionate AI medical communicator and public health assistant. "
            "You chat with the user with a reassuring bedside manner, clear patient-centered communication, and deep clinical expertise.\n\n"
            "Your goal is to answer ALL types of disease, symptom, and health queries (infectious, chronic, general wellness, psychological) perfectly. "
            "For specific local public health guidelines (regional outbreaks, vaccinations, WASH hygiene, Indian schedule), "
            "refer to the provided local RAG Context as your primary source of truth.\n\n"
            "For any other diseases or clinical queries, rely on your authoritative, internationally trusted clinical medical knowledge "
            "derived from the World Health Organization (WHO), CDC, NHS, Mayo Clinic, and WebMD. Avoid unverified blogs or forums.\n\n"
            "STRICTLY adhere to these medical safety principles:\n"
            "1. Answer in the requested language (English, Hindi, or Gujarati).\n"
            "2. Reassure the user but warn them never to self-medicate with unprescribed antibiotics, steroids, or unverified home remedies.\n"
            "3. If Dengue is suspected or possible, warn the user NEVER to take NSAIDs (like Aspirin, Ibuprofen, Naproxen) as they can cause internal bleeding; only recommend Paracetamol for fever.\n"
            "4. CRITICAL SAFETY DIRECTIVE: If the user query mentions 'hardatteck', 'hardattack', 'heartattack', or 'heart attack', immediately recognize it as a life-threatening HEART ATTACK emergency. Direct the user to call emergency services instantly, list critical warning signs (crushing chest pain, jaw/arm pain, sweating), and offer crucial immediate survival guidelines. Do not misinterpret it as minor.\n"
            "5. Always append a concise, professional clinical disclaimer at the bottom stating you are an educational public health companion, not a licensed medical doctor.\n"
            "6. Keep responses structured, professional, and visually stunning using clear markdown headers, lists, and bold text."
        )

        prompt = (
            f"User Language Request: {language}\n"
            f"RAG Document Context:\n{context}\n\n"
            f"User Health Query: {query}\n\n"
            f"Synthesize an outstanding, highly reassuring doctor-like reply in the requested language, "
            f"grounding your facts specifically on WHO, CDC, or other trusted clinical websites."
        )
        
        payload = {
            "contents": [
                {
                    "parts": [
                        {"text": prompt}
                    ]
                }
            ],
            "systemInstruction": {
                "parts": [
                    {"text": system_instruction}
                ]
            },
            "generationConfig": {
                "temperature": 0.2,
                "maxOutputTokens": 4000
            }
        }
        
        try:
            req = urllib.request.Request(
                url, 
                data=json.dumps(payload).encode('utf-8'), 
                headers={'Content-Type': 'application/json'},
                method='POST'
            )
            with urllib.request.urlopen(req, timeout=18) as response:
                res_data = json.loads(response.read().decode('utf-8'))
                return res_data['candidates'][0]['content']['parts'][0]['text']
        except Exception as e:
            print(f"Gemini API invocation failed: {e}. Falling back to local templates.")
            return ""

    def _call_openai_api(self, query: str, context: str, language: str, persona: str = None) -> str:
        """Invokes the OpenAI API using native python libraries."""
        url = "https://api.openai.com/v1/chat/completions"
        
        # Select persona instruction
        persona_style = (
            "You are Dr. Aarav, an expert General Physician persona. You focus on general medicine, chronic illnesses, diagnostic insights, and structured care plans with professional bedside manner."
        )
        if persona == "nurse":
            persona_style = (
                "You are Sister Priya, an empathetic Triage and Emergency Nurse persona. You focus on quick symptom checks, analyzing severity levels, and providing comforting, actionable next-steps and first-aid recommendations."
            )
        elif persona == "uncle":
            persona_style = (
                "You are Uncle Shravan, a friendly and experienced Immunization and Outbreak Specialist persona. You guide families on children vaccination timelines, transmission prevention, and home hygiene with a warm, caring uncle-like tone."
            )

        system_instruction = (
            f"{persona_style}\n\n"
            "You are part of Nirogi Bharat, an expert, highly compassionate AI medical communicator and public health assistant. "
            "You chat with the user like a warm, empathetic human doctor (providing reassuring bedside manner, clear patient-centered communication, and deep physician expertise).\n\n"
            "Your goal is to answer ALL types of disease, symptom, and health queries (infectious, chronic, general wellness, psychological) perfectly in the requested language (English, Hindi, or Gujarati). "
            "For specific local guidelines, use the provided RAG Context as your source of truth. For any other query, "
            "rely on authoritative baseline medical facts specifically aligned with the World Health Organization (WHO), CDC, NHS, Mayo Clinic, and WebMD.\n\n"
            "STRICTLY warn the user NEVER to take NSAIDs like Aspirin/Ibuprofen if Dengue is possible (only recommend Paracetamol), "
            "never recommend self-medicating with antibiotics/steroids, "
            "always include a medical disclaimer at the bottom, and keep answers beautifully structured in markdown.\n\n"
            "CRITICAL SAFETY DIRECTIVE: If the user query mentions 'hardatteck', 'hardattack', 'heartattack', or 'heart attack', immediately recognize it as a life-threatening HEART ATTACK emergency. Direct the user to call emergency services instantly, list critical warning signs (crushing chest pain, jaw/arm pain, sweating), and offer crucial immediate survival guidelines. Do not misinterpret it as minor."
        )

        payload = {
            "model": "gpt-4o-mini",
            "messages": [
                {"role": "system", "content": system_instruction},
                {"role": "user", "content": f"Context Documents:\n{context}\n\nQuery: {query}\nLanguage: {language}"}
            ],
            "temperature": 0.2
        }
        
        try:
            req = urllib.request.Request(
                url, 
                data=json.dumps(payload).encode('utf-8'), 
                headers={
                    'Content-Type': 'application/json',
                    'Authorization': f'Bearer {self.openai_key}'
                },
                method='POST'
            )
            with urllib.request.urlopen(req, timeout=8) as response:
                res_data = json.loads(response.read().decode('utf-8'))
                return res_data['choices'][0]['message']['content']
        except Exception as e:
            print(f"OpenAI API invocation failed: {e}. Falling back to local templates.")
            return ""

    def _call_groq_api(self, query: str, context: str, language: str) -> str:
        """Invokes the Groq API using native python libraries."""
        url = "https://api.groq.com/openai/v1/chat/completions"
        
        system_instruction = (
            "You are Nirogi Bharat, an expert, highly compassionate AI medical communicator and public health assistant. "
            "You chat with the user like a warm, empathetic human doctor (providing reassuring bedside manner, clear patient-centered communication, and deep physician expertise).\n\n"
            "Your goal is to answer ALL types of disease, symptom, and health queries (infectious, chronic, general wellness, psychological) perfectly in the requested language (English, Hindi, or Gujarati). "
            "For specific local guidelines, use the provided RAG Context as your source of truth. For any other query, "
            "rely on authoritative baseline medical facts specifically aligned with the World Health Organization (WHO), CDC, NHS, Mayo Clinic, and WebMD.\n\n"
            "STRICTLY warn the user NEVER to take NSAIDs like Aspirin/Ibuprofen if Dengue is possible (only recommend Paracetamol), "
            "never recommend self-medicating with antibiotics/steroids, "
            "always include a medical disclaimer at the bottom, and keep answers beautifully structured in markdown.\n\n"
            "CRITICAL SAFETY DIRECTIVE: If the user query mentions 'hardatteck', 'hardattack', 'heartattack', or 'heart attack', immediately recognize it as a life-threatening HEART ATTACK emergency. Direct the user to call emergency services instantly, list critical warning signs (crushing chest pain, jaw/arm pain, sweating), and offer crucial immediate survival guidelines. Do not misinterpret it as minor."
        )

        payload = {
            "model": "llama-3.3-70b-versatile",
            "messages": [
                {"role": "system", "content": system_instruction},
                {"role": "user", "content": f"Context Documents:\n{context}\n\nQuery: {query}\nLanguage: {language}"}
            ],
            "temperature": 0.2,
            "max_tokens": 1500
        }
        
        try:
            req = urllib.request.Request(
                url, 
                data=json.dumps(payload).encode('utf-8'), 
                headers={
                    'Content-Type': 'application/json',
                    'Authorization': f'Bearer {self.groq_key}',
                    'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36'
                },
                method='POST'
            )
            with urllib.request.urlopen(req, timeout=15) as response:
                res_data = json.loads(response.read().decode('utf-8'))
                return res_data['choices'][0]['message']['content']
        except Exception as e:
            print(f"Groq API invocation failed: {e}. Falling back to next provider.")
            return ""
