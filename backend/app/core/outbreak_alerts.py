from typing import List, Dict, Any

class OutbreakAlerts:
    # Baseline regional outbreaks in India with full multi-language localization
    ALERTS_DATA = [
        {
            "id": "outbreak_001",
            "state": {
                "en": "Delhi & NCR",
                "hi": "दिल्ली और एनसीआर",
                "gu": "દિલ્હી અને એનસીઆર"
            },
            "disease": {
                "en": "Dengue Surge",
                "hi": "डेंगू का बढ़ता प्रकोप",
                "gu": "ડેન્ગ્યુનો વધતો પ્રકોપ"
            },
            "risk_level": "High",
            "headline": {
                "en": "Spike in Dengue Cases Reported across Municipal Divisions",
                "hi": "नगर निगम प्रभागों में डेंगू के मामलों में भारी उछाल दर्ज",
                "gu": "મ્યુનિસિપલ ડિવિઝનોમાં ડેન્ગ્યુના કેસોમાં મોટો ઉછાળો"
            },
            "description": {
                "en": "Following intermittent monsoon showers, local vector control teams report an exponential increase in Aedes mosquito breeding sites. Residential pockets are advised to exercise extreme caution.",
                "hi": "रुक-रुक कर होने वाली मानसूनी बारिश के बाद, स्थानीय कीट नियंत्रण टीमों ने एडीज मच्छरों के प्रजनन स्थलों में भारी वृद्धि दर्ज की है। आवासीय क्षेत्रों को अत्यधिक सावधानी बरतने की सलाह दी जाती है।",
                "gu": "વચ્ચે-વચ્ચે પડતા ચોમાસાના વરસાદને કારણે, સ્થાનિક મચ્છર નિયંત્રણ ટીમો એડીસ મચ્છરોના ઉત્પત્તિ સ્થાનોમાં ભારે વધારો નોંધાવી રહી છે. રહેણાંક વિસ્તારોને અત્યંત સાવધાની રાખવાની સલાહ છે."
            },
            "precautions": {
                "en": [
                    "Empty all stagnant water from air coolers, flower pots, and open drums weekly.",
                    "Apply insect repellent containing DEET or Picaridin before stepping outdoors.",
                    "Ensure child safety by wearing full-sleeve clothes in school."
                ],
                "hi": [
                    "एयर कूलर, गमलों और खुले बर्तनों से हर हफ्ते जमा पानी खाली करें।",
                    "बाहर जाने से पहले डीईईटी (DEET) युक्त मच्छर भगाने वाली क्रीम का प्रयोग करें।",
                    "स्कूल में बच्चों को पूरी आस्तीन के कपड़े पहनाएं।"
                ],
                "gu": [
                    "એર કૂલર, કુંડા અને ખુલ્લા વાસણોમાંથી દર અઠવાડિયે ભરાયેલું પાણી ખાલી કરો.",
                    "બહાર જતા પહેલાં ડીઇઇટી (DEET) યુક્ત મચ્છર ભગાડવાની ક્રીમનો ઉપયોગ કરો.",
                    "શાળામાં બાળકોને પૂરી બાયના કપડાં પહેરાવી સુરક્ષા સુનિશ્ચિત કરો."
                ]
            }
        },
        {
            "id": "outbreak_002",
            "state": {
                "en": "Maharashtra",
                "hi": "महाराष्ट्र",
                "gu": "મહારાષ્ટ્ર"
            },
            "disease": {
                "en": "Malaria Advisory",
                "hi": "मलेरिया चेतावनी",
                "gu": "મેલેરિયા ચેતવણી"
            },
            "risk_level": "Moderate",
            "headline": {
                "en": "Pre-Monsoon Malaria Watch Activated in Coastal Areas",
                "hi": "तटीय क्षेत्रों में मानसून-पूर्व मलेरिया निगरानी सक्रिय की गई",
                "gu": "દરિયાકાંઠાના વિસ્તારોમાં ચોમાસા પહેલાની મેલેરિયા દેખરેખ સક્રિય"
            },
            "description": {
                "en": "Water stagnation in coastal construction pockets has triggered an uptick in Anopheles mosquito counts. Early fever diagnostics are being made available free of cost at local primary health clinics.",
                "hi": "तटीय निर्माण क्षेत्रों में जलभराव के कारण एनाफिलीज मच्छरों की संख्या में वृद्धि हुई है। स्थानीय प्राथमिक स्वास्थ्य केंद्रों पर बुखार की शुरुआती जांच मुफ्त में उपलब्ध कराई जा रही है।",
                "gu": "દરિયાકાંઠાના બાંધકામ વિસ્તારોમાં પાણી ભરાવાને કારણે એનોફિલીસ મચ્છરોની સંખ્યામાં વધારો થયો છે. સ્થાનિક પ્રાથમિક આરોગ્ય કેન્દ્રો પર તાવના વહેલા નિદાનની સુવિધા મફત પૂરી પાડવામાં આવી રહી છે."
            },
            "precautions": {
                "en": [
                    "Sleep under insecticide-treated bed nets (LLINs) at all times.",
                    "Immediately report cyclic high fever accompanied by chills to a health center.",
                    "Support municipal sanitary workers during door-to-door fogging operations."
                ],
                "hi": [
                    "हमेशा कीटनाशक उपचारित मच्छरदानी (LLIN) के नीचे सोएं।",
                    "कंपकंपी के साथ आने वाले बुखार की तुरंत स्वास्थ्य केंद्र में रिपोर्ट करें।",
                    "घर-घर फॉगिंग अभियान के दौरान नगर पालिका स्वच्छता कर्मियों का सहयोग करें।"
                ],
                "gu": [
                    "હંમેશા જંતુનાશક દવાયુક્ત મચ્છરદાની (LLIN) નીચે જ સુવો.",
                    "ધ્રુજારી સાથે આવતા તાવની તાત્કાલિક આરોગ્ય કેન્દ્રમાં જાણ કરો.",
                    "ઘર-ઘર ફોગીંગ કામગીરી દરમિયાન નગરપાલિકાના સફાઈ કર્મચારીઓને સહકાર આપો."
                ]
            }
        },
        {
            "id": "outbreak_003",
            "state": {
                "en": "Bihar & West Bengal",
                "hi": "बिहार और पश्चिम बंगाल",
                "gu": "બિહાર અને પશ્ચિમ બંગાળ"
            },
            "disease": {
                "en": "Waterborne Diarrhea Alert",
                "hi": "जलजनित दस्त (डायरिया) अलर्ट",
                "gu": "પાણીજન્ય ઝાડા (ડાયેરિયા) એલર્ટ"
            },
            "risk_level": "Moderate",
            "headline": {
                "en": "Water Quality Advisory Issued Post Flooding Incident",
                "hi": "बाढ़ की घटना के बाद जल गुणवत्ता परामर्श जारी",
                "gu": "પૂર હોનારત બાદ પાણીની ગુણવત્તા અંગે એડવાઇઝરી જાહેર"
            },
            "description": {
                "en": "Flooding of local water distribution channels has compromised drinking pipelines. Health officials urge communities to consume only boiled or purified water to prevent outbreaks of Gastroenteritis and Cholera.",
                "hi": "स्थानीय जल वितरण चैनलों में बाढ़ का पानी घुसने से पेयजल पाइपलाइनों को नुकसान पहुंचा है। स्वास्थ्य अधिकारी गैस्ट्रोएंटेराइटिस और हैजा के प्रकोप को रोकने के लिए केवल उबला हुआ या शुद्ध पानी पीने का आग्रह कर रहे हैं।",
                "gu": "સ્થાનિક જળ વિતરણ ચેનલોમાં પૂરના પાણી ઘૂસી જવાથી પીવાના પાણીની પાઈપલાઈનો દૂષિત થઈ છે. આરોગ્ય અધિકારીઓ ગેસ્ટ્રોએન્ટેરાઈટીસ અને કોલેરા ફેલાતો અટકાવવા માટે માત્ર ઉકાળેલું અથવા શુદ્ધ પાણી પીવા વિનંતી કરે છે."
            },
            "precautions": {
                "en": [
                    "Boil drinking water for at least 1-3 minutes before consumption.",
                    "Wash hands vigorously with soap for 20 seconds before food handling.",
                    "Avoid street vendor foods, raw salads, and cut fruits exposed to flies."
                ],
                "hi": [
                    "पीने के पानी को इस्तेमाल से पहले कम से कम 1-3 मिनट तक उबालें।",
                    "खाना बनाने और खाने से पहले हाथों को साबुन से अच्छी तरह 20 सेकंड तक धोएं।",
                    "मक्खियों के संपर्क में आने वाले सड़क किनारे के भोजन, कच्चे सलाद और कटे फलों से बचें।"
                ],
                "gu": [
                    "પીવાના પાણીને વાપરતા પહેલા ઓછામાં ઓછી ૧ થી ૩ મિનિટ સુધી ઉકાળો.",
                    "ખોરાક લેતા કે બનાવતા પહેલા સાબુથી ૨૦ સેકન્ડ સુધી હાથ બરાબર ધોવો.",
                    "માખીઓ બેસતી હોય તેવો શેરી વિક્રેતાઓનો ખોરાક, કાચા સલાડ અને કાપેલા ફળો ખાવાનું ટાળો."
                ]
            }
        }
    ]

    @classmethod
    def get_alerts(cls, language: str = "en") -> List[Dict[str, Any]]:
        """
        Retrieves active regional outbreak alerts, filtering/rendering text
        based on the user's language selection ('en', 'hi', 'gu').
        """
        localized_alerts = []

        for item in cls.ALERTS_DATA:
            # Safely fetch localized text or default to English
            state = item["state"].get(language, item["state"]["en"])
            disease = item["disease"].get(language, item["disease"]["en"])
            headline = item["headline"].get(language, item["headline"]["en"])
            description = item["description"].get(language, item["description"]["en"])
            
            # Fetch localized array of precautions
            precautions = item["precautions"].get(language, item["precautions"]["en"])

            localized_alerts.append({
                "id": item["id"],
                "state": state,
                "disease": disease,
                "risk_level": item["risk_level"],
                "headline": headline,
                "description": description,
                "precautions": precautions
            })

        return localized_alerts
