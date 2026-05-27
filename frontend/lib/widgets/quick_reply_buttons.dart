import 'package:flutter/material.dart';
import '../core/constants.dart';

class QuickReplyButtons extends StatelessWidget {
  final String language;
  final ValueChanged<String> onSelected;

  const QuickReplyButtons({
    super.key,
    required this.language,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    // English recommendations
    final List<String> enSuggestions = [
      "How to prevent Dengue?",
      "What are Malaria symptoms?",
      "BCG Vaccine benefits?",
      "WASH Handwashing guide",
      "COVID-19 prevention steps"
    ];

    // Hindi recommendations
    final List<String> hiSuggestions = [
      "डेंगू से कैसे बचें?",
      "मलेरिया के क्या लक्षण हैं?",
      "बीसीजी (BCG) टीका कब लगता है?",
      "हाथ धोने का सही तरीका क्या है?",
      "कोविड-19 से बचाव के उपाय"
    ];

    // Gujarati recommendations
    final List<String> guSuggestions = [
      "ડેન્ગ્યુથી કઈ રીતે બચવું?",
      "મેલેરિયાના લક્ષણો શું છે?",
      "બીસીજી (BCG) રસી ક્યારે અપાય?",
      "હાથ ધોવાની સાચી રીત કઈ છે?",
      "કોરોનાથી કઈ રીતે બચવું?"
    ];

    List<String> activeSuggestions = enSuggestions;
    if (language == "hi") {
      activeSuggestions = hiSuggestions;
    } else if (language == "gu") {
      activeSuggestions = guSuggestions;
    }

    final headerText = AppConstants.get('quick_ask_title', language);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Text(
            headerText,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: Colors.black54,
            ),
          ),
        ),
        SizedBox(
          height: 48,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: activeSuggestions.length,
            itemBuilder: (context, index) {
              final query = activeSuggestions[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                child: ActionChip(
                  label: Text(query),
                  elevation: 2,
                  pressElevation: 4,
                  backgroundColor: Colors.white,
                  surfaceTintColor: Colors.white,
                  shadowColor: Colors.black12,
                  labelStyle: const TextStyle(
                    color: AppConstants.primaryDarkColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                  side: BorderSide(
                    color: AppConstants.primaryColor.withValues(alpha: 0.3),
                    width: 1,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  onPressed: () => onSelected(query),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
