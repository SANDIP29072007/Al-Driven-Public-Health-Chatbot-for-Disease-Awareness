import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../core/api_service.dart';

class OutbreakScreen extends StatefulWidget {
  final String language;

  const OutbreakScreen({
    super.key,
    required this.language,
  });

  @override
  State<OutbreakScreen> createState() => _OutbreakScreenState();
}

class _OutbreakScreenState extends State<OutbreakScreen> {
  List<dynamic> _alerts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchAlerts();
  }

  @override
  void didUpdateWidget(covariant OutbreakScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.language != widget.language) {
      _fetchAlerts();
    }
  }

  Future<void> _fetchAlerts() async {
    setState(() => _isLoading = true);
    try {
      final res = await ApiService.getOutbreakAlerts(widget.language);
      setState(() {
        _alerts = res['alerts'] ?? [];
        _isLoading = false;
      });
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = AppConstants.get('outbreak_tracker_title', widget.language);
    final subtitle = AppConstants.get('outbreak_tracker_subtitle', widget.language);
    final riskLabel = AppConstants.get('outbreak_risk', widget.language);
    final precautionsHeader = AppConstants.get('outbreak_precautions', widget.language);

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

            // Live Alert Tracker cards list
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: AppConstants.primaryColor))
                  : _alerts.isEmpty
                      ? Center(
                          child: Text(
                            widget.language == 'hi'
                                ? 'कोई सक्रिय महामारी चेतावनी नहीं मिली।'
                                : widget.language == 'gu'
                                    ? 'કોઈ સક્રિય રોગચાળાની ચેતવણી મળી નથી.'
                                    : 'No active health advisories reported.',
                            style: const TextStyle(color: Colors.black38, fontSize: 13),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          itemCount: _alerts.length,
                          itemBuilder: (context, index) {
                            final alert = _alerts[index];
                            final isHigh = alert['risk_level'] == 'High';
                            final List<dynamic> precautions = alert['precautions'] ?? [];

                            return Container(
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: isHigh
                                      ? AppConstants.dangerColor.withValues(alpha: 0.2)
                                      : AppConstants.warningColor.withValues(alpha: 0.2),
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.02),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  )
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // State Location and threat tag
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(Icons.location_on_outlined,
                                              color: AppConstants.primaryColor, size: 18),
                                          const SizedBox(width: 4),
                                          Text(
                                            alert['state'] ?? '',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                              color: AppConstants.darkBgColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: isHigh
                                              ? AppConstants.dangerColor.withValues(alpha: 0.12)
                                              : AppConstants.warningColor.withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          "$riskLabel ${alert['risk_level'] ?? ''}",
                                          style: TextStyle(
                                            color: isHigh ? AppConstants.dangerColor : AppConstants.warningColor,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  // Disease & Headline
                                  Text(
                                    alert['disease'] ?? '',
                                    style: TextStyle(
                                      color: isHigh ? AppConstants.dangerColor : AppConstants.warningColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    alert['headline'] ?? '',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  // Detailed explanation brief
                                  Text(
                                    alert['description'] ?? '',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.black54,
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  // Bullet precautionary items list
                                  const Divider(),
                                  const SizedBox(height: 4),
                                  Text(
                                    precautionsHeader,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      color: AppConstants.primaryDarkColor,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  ...precautions.map((precaution) {
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 3),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text("• ",
                                              style: TextStyle(
                                                  color: AppConstants.primaryColor,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 14)),
                                          Expanded(
                                            child: Text(
                                              precaution.toString(),
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                color: Colors.black87,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
