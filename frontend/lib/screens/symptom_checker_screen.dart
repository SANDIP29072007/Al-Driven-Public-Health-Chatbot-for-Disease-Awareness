import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../core/api_service.dart';

class SymptomCheckerScreen extends StatefulWidget {
  final String language;

  const SymptomCheckerScreen({
    super.key,
    required this.language,
  });

  @override
  State<SymptomCheckerScreen> createState() => _SymptomCheckerScreenState();
}

class _SymptomCheckerScreenState extends State<SymptomCheckerScreen> {
  // Symptom configurations
  final Map<String, String> _symptomLabelsEn = {
    "fever": "Fever / Pyrexia",
    "cough": "Dry Cough",
    "shortness_of_breath": "Shortness of Breath / Breathing Difficulty",
    "chills": "Shaking Chills / Shivering",
    "joint_pain": "Severe Joint and Muscle Pains",
    "vomiting": "Nausea / Vomiting",
    "bleeding": "Bleeding from Gums or Nose",
  };

  final Map<String, String> _symptomLabelsHi = {
    "fever": "बुखार",
    "cough": "सूखी खांसी",
    "shortness_of_breath": "सांस लेने में कठिनाई",
    "chills": "ठंड या कंपकंपी",
    "joint_pain": "जोड़ों और मांसपेशियों में तेज दर्द",
    "vomiting": "उल्टी या जी मिचलाना",
    "bleeding": "मसूड़ों या नाक से खून बहना",
  };

  final Map<String, String> _symptomLabelsGu = {
    "fever": "તાવ",
    "cough": "સૂકી ખાંસી",
    "shortness_of_breath": "શ્વાસ લેવામાં તકલીફ",
    "chills": "ધ્રુજારી અથવા ઠંડી લાગવી",
    "joint_pain": "સાંધા અને સ્નાયુઓનો અસહ્ય દુખાવો",
    "vomiting": "ઉલટી અથવા ઉબકા",
    "bleeding": "પેઢા કે નાકમાંથી લોહી વહેવું",
  };

  // State maps
  final Map<String, bool> _selectedSymptoms = {};
  final Map<String, int> _symptomSeverities = {};
  int _durationDays = 1;

  bool _isLoading = false;
  Map<String, dynamic>? _result;

  @override
  void initState() {
    super.initState();
    _resetStates();
  }

  void _resetStates() {
    _selectedSymptoms.clear();
    _symptomSeverities.clear();
    for (var key in _symptomLabelsEn.keys) {
      _selectedSymptoms[key] = false;
      _symptomSeverities[key] = 1;
    }
    setState(() {
      _durationDays = 1;
      _result = null;
      _isLoading = false;
    });
  }

  Future<void> _analyzeSymptoms() async {
    setState(() => _isLoading = true);

    try {
      final res = await ApiService.checkSymptoms(
        symptoms: _selectedSymptoms,
        severity: _symptomSeverities,
        durationDays: _durationDays,
        language: widget.language,
      );

      setState(() {
        _result = res;
        _isLoading = false;
      });
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final labels = widget.language == "hi"
        ? _symptomLabelsHi
        : widget.language == "gu"
            ? _symptomLabelsGu
            : _symptomLabelsEn;

    final title = AppConstants.get('symptom_checker_title', widget.language);
    final subtitle = AppConstants.get('symptom_checker_subtitle', widget.language);
    final prompt = AppConstants.get('symptom_prompt', widget.language);
    final severityPrompt = AppConstants.get('symptom_severity_prompt', widget.language);
    final durationPrompt = AppConstants.get('symptom_duration_prompt', widget.language);
    final btnSubmit = AppConstants.get('symptom_submit', widget.language);

    return Scaffold(
      backgroundColor: AppConstants.lightBgColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Screen Header details
            Padding(
              padding: const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: AppConstants.darkBgColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black45,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: AppConstants.primaryColor))
                  : _result != null
                      ? _buildTriageResultCard()
                      : SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Symptoms Checklist Selection Card
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: Colors.black12.withValues(alpha: 0.04)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      prompt,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                        color: AppConstants.primaryDarkColor,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    ...labels.entries.map((entry) {
                                      final isChecked = _selectedSymptoms[entry.key] ?? false;
                                      return CheckboxListTile(
                                        title: Text(
                                          entry.value,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: isChecked ? FontWeight.bold : FontWeight.w500,
                                            color: AppConstants.darkBgColor,
                                          ),
                                        ),
                                        value: isChecked,
                                        activeColor: AppConstants.primaryColor,
                                        contentPadding: EdgeInsets.zero,
                                        controlAffinity: ListTileControlAffinity.leading,
                                        onChanged: (val) {
                                          setState(() {
                                            _selectedSymptoms[entry.key] = val ?? false;
                                          });
                                        },
                                      );
                                    }),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 16),

                              // Active Symptom Severity Sliders
                              if (_selectedSymptoms.values.any((element) => element == true)) ...[
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: Colors.black12.withValues(alpha: 0.04)),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        severityPrompt,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                          color: AppConstants.primaryDarkColor,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      ..._selectedSymptoms.entries
                                          .where((entry) => entry.value == true)
                                          .map((entry) {
                                        final key = entry.key;
                                        final severityVal = _symptomSeverities[key] ?? 1;

                                        return Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              labels[key] ?? key,
                                              style: const TextStyle(
                                                  fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87),
                                            ),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Slider(
                                                    value: severityVal.toDouble(),
                                                    min: 1,
                                                    max: 5,
                                                    divisions: 4,
                                                    activeColor: AppConstants.primaryColor,
                                                    inactiveColor: AppConstants.primaryColor.withValues(alpha: 0.12),
                                                    label: severityVal.toString(),
                                                    onChanged: (val) {
                                                      setState(() {
                                                        _symptomSeverities[key] = val.toInt();
                                                      });
                                                    },
                                                  ),
                                                ),
                                                Text(
                                                  severityVal.toString(),
                                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 8),
                                          ],
                                        );
                                      }),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),
                              ],

                              // Duration Selection Card
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: Colors.black12.withValues(alpha: 0.04)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          durationPrompt,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                            color: AppConstants.primaryDarkColor,
                                          ),
                                        ),
                                        Text(
                                          "$_durationDays Days",
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                            color: AppConstants.primaryColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Slider(
                                      value: _durationDays.toDouble(),
                                      min: 1,
                                      max: 14,
                                      divisions: 13,
                                      activeColor: AppConstants.primaryColor,
                                      inactiveColor: AppConstants.primaryColor.withValues(alpha: 0.12),
                                      label: "$_durationDays Days",
                                      onChanged: (val) {
                                        setState(() {
                                          _durationDays = val.toInt();
                                        });
                                      },
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 24),

                              // Submit/Analyze Button
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: _analyzeSymptoms,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppConstants.primaryColor,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    elevation: 0,
                                  ),
                                  child: Text(
                                    btnSubmit,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 40),
                            ],
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTriageResultCard() {
    if (_result == null) return const SizedBox.shrink();

    final risk = _result!['risk_level'] ?? 'Low Risk';
    final assessment = _result!['assessment'] ?? '';
    final List<dynamic> advice = _result!['advice'] ?? [];
    final disclaimer = _result!['disclaimer'] ?? '';

    // Choose styling based on risk level
    Color riskColor = AppConstants.secondaryColor; // Low
    if (risk == 'High Risk') {
      riskColor = AppConstants.dangerColor;
    } else if (risk == 'Medium Risk') {
      riskColor = AppConstants.warningColor;
    }

    final resultTitle = AppConstants.get('triage_result_title', widget.language);
    final riskHeader = AppConstants.get('triage_risk', widget.language);
    final assessmentHeader = AppConstants.get('triage_assessment', widget.language);
    final adviceHeader = AppConstants.get('triage_advice', widget.language);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Appraisal Title Banner Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: riskColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: riskColor.withValues(alpha: 0.3), width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  resultTitle,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: AppConstants.darkBgColor,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      riskHeader,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black54),
                    ),
                    const SizedBox(width: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: riskColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        risk,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Clinical Assessment
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.black12.withValues(alpha: 0.04)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  assessmentHeader,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: AppConstants.primaryDarkColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  assessment,
                  style: const TextStyle(fontSize: 13, color: Colors.black87, height: 1.45),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Actionable safety guidelines checklist
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.black12.withValues(alpha: 0.04)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  adviceHeader,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: AppConstants.primaryDarkColor,
                  ),
                ),
                const SizedBox(height: 10),
                ...advice.map((item) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.health_and_safety_outlined, size: 16, color: riskColor),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            item.toString(),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black87,
                              fontWeight: FontWeight.w500,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Core Disclaimer Warning
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              disclaimer,
              style: const TextStyle(
                fontSize: 10.5,
                color: Colors.black45,
                fontWeight: FontWeight.w500,
                fontStyle: FontStyle.italic,
                height: 1.4,
              ),
            ),
          ),

          const SizedBox(height: 30),

          // Reset Triage button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _resetStates,
              icon: const Icon(Icons.refresh),
              label: Text(
                widget.language == 'hi'
                    ? 'पुनः जांच करें'
                    : widget.language == 'gu'
                        ? 'ફરી તપાસ કરો'
                        : 'Re-analyze Symptoms',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppConstants.primaryColor,
                side: const BorderSide(color: AppConstants.primaryColor, width: 1.5),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}
