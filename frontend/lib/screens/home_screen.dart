import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/constants.dart';
import '../core/api_service.dart';
import '../widgets/language_selector.dart';

class HomeScreen extends StatefulWidget {
  final String language;
  final ValueChanged<String> onLanguageChanged;
  final Function(int) onNavigate;

  const HomeScreen({
    super.key,
    required this.language,
    required this.onLanguageChanged,
    required this.onNavigate,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<dynamic> _alerts = [];
  bool _isLoadingAlerts = true;

  @override
  void initState() {
    super.initState();
    ApiService.forceOfflineNotifier.addListener(_onForceOfflineChanged);
    _fetchAlerts();
  }

  @override
  void dispose() {
    ApiService.forceOfflineNotifier.removeListener(_onForceOfflineChanged);
    super.dispose();
  }

  void _onForceOfflineChanged() {
    _fetchAlerts();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.language != widget.language) {
      _fetchAlerts();
    }
  }

  Future<void> _fetchAlerts() async {
    setState(() => _isLoadingAlerts = true);
    try {
      final res = await ApiService.getOutbreakAlerts(widget.language);
      setState(() {
        _alerts = res['alerts'] ?? [];
        _isLoadingAlerts = false;
      });
    } catch (_) {
      setState(() => _isLoadingAlerts = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = AppConstants.get('welcome_title', widget.language);
    final subtitle = AppConstants.get('welcome_subtitle', widget.language);
    final shortcutsHeader = AppConstants.get(
      'quick_shortcuts',
      widget.language,
    );
    final alertsHeader = AppConstants.get(
      'active_alerts_header',
      widget.language,
    );

    return Scaffold(
      backgroundColor: AppConstants.lightBgColor,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gorgeous Top Welcome Hero Banner
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppConstants.primaryDarkColor,
                    AppConstants.primaryColor,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                image: DecorationImage(
                  image: AssetImage('assets/images/home_hero_bg.png'),
                  fit: BoxFit.cover,
                  opacity: 0.15,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
              ),
              padding: const EdgeInsets.only(
                top: 60,
                bottom: 30,
                left: 24,
                right: 24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 10,
                                  spreadRadius: 2,
                                )
                              ],
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.25),
                                width: 2,
                              ),
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                'assets/images/app_logo.jpg',
                                width: 48,
                                height: 48,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 22,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                subtitle,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontWeight: FontWeight.w500,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Align(
                    alignment: Alignment.center,
                    child: LanguageSelector(
                      selectedLanguage: widget.language,
                      onLanguageChanged: widget.onLanguageChanged,
                    ),
                  ),
                ],
              ),
            ),

            // Premium Emergency Call Ambulance Banner
            Padding(
              padding: const EdgeInsets.only(left: 20, right: 20, top: 16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.red[700]!, Colors.orange[800]!],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.red.withValues(alpha: 0.25),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    )
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: Colors.white24,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.emergency_share,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.language == "hi" 
                                ? "आपातकालीन एम्बुलेंस" 
                                : widget.language == "gu" 
                                    ? "ઇમરજન્સી એમ્બ્યુલન્સ" 
                                    : "EMERGENCY AMBULANCE",
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: Colors.white,
                              letterSpacing: 1.0,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.language == "hi"
                                ? "तत्काल चिकित्सा सहायता के लिए कॉल करें"
                                : widget.language == "gu"
                                    ? "તાત્કાલિક તબીબી સહાય માટે કૉલ કરો"
                                    : "Tap to place a direct emergency medical call",
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.white70,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _launchAmbulanceCall(context),
                      icon: const Icon(Icons.phone_in_talk, size: 16, color: Colors.red),
                      label: Text(
                        widget.language == "hi" 
                            ? "कॉल 108" 
                            : widget.language == "gu" 
                                ? "કૉલ 108" 
                                : "CALL 108",
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        elevation: 4,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Dynamic Engine Status Banner Card
            ValueListenableBuilder<bool>(
              valueListenable: ApiService.forceOfflineNotifier,
              builder: (context, forceOffline, _) {
                final isHi = widget.language == "hi";
                final isGu = widget.language == "gu";

                return Padding(
                  padding: const EdgeInsets.only(left: 20, right: 20, top: 16),
                  child: InkWell(
                    onTap: () => _showEngineSelectorBottomSheet(context),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: forceOffline
                            ? Colors.orange.withValues(alpha: 0.06)
                            : Colors.green.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: forceOffline
                              ? Colors.orange.withValues(alpha: 0.25)
                              : Colors.green.withValues(alpha: 0.25),
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: forceOffline
                                  ? Colors.orange.withValues(alpha: 0.12)
                                  : Colors.green.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              forceOffline ? Icons.cloud_off : Icons.bolt,
                              color: forceOffline ? Colors.orange[800] : Colors.green[800],
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      forceOffline
                                          ? (isHi ? "ऑफ़लाइन मित्रा इंजन सक्रिय" : isGu ? "ઓફલાઇન મિત્રા એન્જિન સક્રિય" : "Offline Mitra Engine")
                                          : (isHi ? "ऑनलाइन लाइव एआई सक्रिय" : isGu ? "ઓનલાઇન લાઇવ એઆઈ સક્રિય" : "Online Live AI Engine"),
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: forceOffline ? Colors.orange[900] : Colors.green[900],
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: forceOffline ? Colors.orange : Colors.green,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  forceOffline
                                      ? (isHi
                                          ? "100% इंटरनेट मुक्त, स्थानीय A-Z चिकित्सा निर्देशिका डेटाबेस सक्रिय है"
                                          : isGu
                                              ? "100% ઇન્ટરનેટ મુક્ત, સ્થાનિક A-Z તબીબી ડેટાબેઝ સક્રિય છે"
                                              : "Using local A-to-Z disease database with zero internet usage.")
                                      : (isHi
                                          ? "क्लीनिकल RAG और लाइव जेमिनी एआई मॉडल सक्रिय हैं"
                                          : isGu
                                              ? "ક્લિનિકલ RAG અને લાઇવ જેમિની એઆઈ સક્રિય છે"
                                              : "Connected to cloud RAG retrieval with neural Gemini-3.5 models."),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: forceOffline ? Colors.orange[850] : Colors.green[850],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios,
                            size: 14,
                            color: forceOffline ? Colors.orange[700] : Colors.green[700],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),

            // Live Alert Tracker Carousel List
            Padding(
              padding: const EdgeInsets.only(left: 20, right: 20, top: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    alertsHeader,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: AppConstants.darkBgColor,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () =>
                        widget.onNavigate(3), // Navigate to Outbreaks Tab
                    icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                    label: const Text(
                      "View All",
                      style: TextStyle(fontSize: 12),
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: AppConstants.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
            _isLoadingAlerts
                ? const SizedBox(
                    height: 120,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppConstants.primaryColor,
                      ),
                    ),
                  )
                : _alerts.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    child: Text(
                      "No active outbreak warnings currently reported.",
                    ),
                  )
                : SizedBox(
                    height: 140,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _alerts.length,
                      itemBuilder: (context, index) {
                        final alert = _alerts[index];
                        final isHigh = alert['risk_level'] == 'High';
                        return Container(
                          width: 280,
                          margin: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 8,
                          ),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isHigh
                                  ? AppConstants.dangerColor.withValues(
                                      alpha: 0.3,
                                    )
                                  : AppConstants.warningColor.withValues(
                                      alpha: 0.3,
                                    ),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      alert['disease'] ?? '',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: AppConstants.darkBgColor,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isHigh
                                          ? AppConstants.dangerColor.withValues(
                                              alpha: 0.12,
                                            )
                                          : AppConstants.warningColor
                                                .withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      alert['risk_level'] ?? '',
                                      style: TextStyle(
                                        color: isHigh
                                            ? AppConstants.dangerColor
                                            : AppConstants.warningColor,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                alert['headline'] ?? '',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                alert['state'] ?? '',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.black54,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

            // Services Shortcuts Grid
            Padding(
              padding: const EdgeInsets.only(
                left: 20,
                right: 20,
                top: 24,
                bottom: 8,
              ),
              child: Text(
                shortcutsHeader,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppConstants.darkBgColor,
                ),
              ),
            ),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.82,
              children: [
                _buildServiceCard(
                  title: AppConstants.get('chat_tab', widget.language),
                  desc: "Consult AI health Mitra",
                  imagePath: "assets/images/shortcut_chat.png",
                  color: AppConstants.primaryColor,
                  onTap: () => widget.onNavigate(1),
                ),
                _buildServiceCard(
                  title: AppConstants.get('triage_tab', widget.language),
                  desc: "Check active symptoms",
                  imagePath: "assets/images/shortcut_triage.png",
                  color: AppConstants.accentColor,
                  onTap: () => widget.onNavigate(4),
                ),
                _buildServiceCard(
                  title: AppConstants.get('vaccine_tab', widget.language),
                  desc: "Milestones timeline planner",
                  imagePath: "assets/images/shortcut_vaccine.png",
                  color: AppConstants.secondaryColor,
                  onTap: () => widget.onNavigate(2),
                ),
                _buildServiceCard(
                  title: AppConstants.get('outbreak_tab', widget.language),
                  desc: "Regional threat maps",
                  imagePath: "assets/images/shortcut_outbreak.png",
                  color: AppConstants.warningColor,
                  onTap: () => widget.onNavigate(3),
                ),
              ],
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceCard({
    required String title,
    required String desc,
    required String imagePath,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Ink(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: Colors.black12.withValues(alpha: 0.05)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(imagePath, fit: BoxFit.contain),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: AppConstants.darkBgColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    desc,
                    style: const TextStyle(
                      fontSize: 9.5,
                      color: Colors.black54,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showEngineSelectorBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return ValueListenableBuilder<bool>(
          valueListenable: ApiService.forceOfflineNotifier,
          builder: (context, forceOffline, _) {
            final isHi = widget.language == "hi";
            final isGu = widget.language == "gu";

            final title = isHi 
                ? "सक्रिय मित्रा इंजन चुनें" 
                : isGu 
                    ? "સક્રિય મિત્રા એન્જિન પસંદ કરો" 
                    : "Select Active AI Engine";

            final sub = isHi 
                ? "ऐप्लिकेशन किस मोड में काम करेगी" 
                : isGu 
                    ? "એપ્લિકેશન કયા મોડમાં કામ કરશે" 
                    : "Configure how Swasthya Mitra processes clinical queries";

            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    sub,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Online Engine Card
                  InkWell(
                    onTap: () {
                      ApiService.forceOffline = false;
                      _fetchAlerts();
                      Navigator.pop(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: !forceOffline
                            ? Colors.green.withValues(alpha: 0.05)
                            : Colors.grey[50],
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: !forceOffline
                              ? Colors.green.withValues(alpha: 0.3)
                              : Colors.grey[200]!,
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: !forceOffline ? Colors.green[100] : Colors.grey[200],
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.bolt,
                              color: !forceOffline ? Colors.green[800] : Colors.grey[600],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      isHi 
                                          ? "ऑनलाइन लाइव एआई" 
                                          : isGu 
                                              ? "ઓનલાઇન લાઇવ એઆઈ" 
                                              : "Online Live AI Engine",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: !forceOffline ? Colors.green[950] : Colors.black87,
                                      ),
                                    ),
                                    const Spacer(),
                                    if (!forceOffline)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: Colors.green[800],
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          isHi ? "सक्रिय" : isGu ? "સક્રિય" : "ACTIVE",
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  isHi 
                                      ? "क्लीनिकल RAG और लाइव जेमिनी एआई... (ऑनलाइन मोड)"
                                      : isGu 
                                          ? "ક્લિનિકલ RAG અને લાઇવ જેમિની એઆઈ... (ઓનલાઇન મોડ)"
                                          : "Leverages cloud RAG retrieval with neural Gemini-3.5 models",
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Offline Engine Card
                  InkWell(
                    onTap: () {
                      ApiService.forceOffline = true;
                      _fetchAlerts();
                      Navigator.pop(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: forceOffline
                            ? Colors.orange.withValues(alpha: 0.05)
                            : Colors.grey[50],
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: forceOffline
                              ? Colors.orange.withValues(alpha: 0.3)
                              : Colors.grey[200]!,
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: forceOffline ? Colors.orange[100] : Colors.grey[200],
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.cloud_off,
                              color: forceOffline ? Colors.orange[800] : Colors.grey[600],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      isHi 
                                          ? "ऑफ़लाइन मित्रा इंजन" 
                                          : isGu 
                                              ? "ઓફલાઇન મિત્રા એન્જિન" 
                                              : "Offline Mitra Engine",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: forceOffline ? Colors.orange[950] : Colors.black87,
                                      ),
                                    ),
                                    const Spacer(),
                                    if (forceOffline)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: Colors.orange[800],
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          isHi ? "सक्रिय" : isGu ? "સક્રિય" : "ACTIVE",
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  isHi 
                                      ? "100% इंटरनेट मुक्त, स्थानीय A-Z चिकित्सा निर्देशिका डेटाबेस (4-पार्ट रिप्लाई)"
                                      : isGu 
                                          ? "100% ઇન્ટરનેટ મુક્ત, સ્થાનિક A-Z તબીબી ડેટાબેઝ માર્ગદર્શન (4-પાર્ટ રિપ્લાય)"
                                          : "100% internet-free, runs locally using embedded A-to-Z disease database",
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _launchAmbulanceCall(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final isHi = widget.language == "hi";
        final isGu = widget.language == "gu";
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Colors.red),
              const SizedBox(width: 8),
              Text(
                isHi ? "एम्बुलेंस कॉल पुष्टि" : isGu ? "એમ્બ્યુલન્સ કૉલ કન્ફર્મેશન" : "Confirm Emergency Call",
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
          content: Text(
            isHi
                ? "क्या आप आपातकालीन चिकित्सा एम्बुलेंस (108) पर कॉल करना चाहते हैं?"
                : isGu
                    ? "શું તમે તાત્કાલિક એમ્બ્યુલન્સ સેવા (108) કૉલ કરવા માંગો છો?"
                    : "Are you sure you want to dial emergency medical ambulance services (108/102)?",
            style: const TextStyle(fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(isHi ? "नहीं" : isGu ? "ના" : "Cancel", style: const TextStyle(color: Colors.black54)),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                final Uri telUri = Uri.parse('tel:108');
                try {
                  if (await canLaunchUrl(telUri)) {
                    await launchUrl(telUri);
                  } else {
                    // Fallback to direct launch to handle modern security restrictions or emulators
                    await launchUrl(telUri);
                  }
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: Colors.red[850],
                      content: Text(
                        isHi 
                            ? "कॉल शुरू करने में असमर्थ। डायल करें: 108" 
                            : isGu 
                                ? "કૉલ શરૂ કરવામાં અસમર્થ. ડાયલ કરો: ૧૦૮" 
                                : "Failed to start dialer. Please call: 108",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: Text(isHi ? "कॉल करें" : isGu ? "કૉલ કરો" : "Call Now", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }
}

