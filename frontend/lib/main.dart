import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/constants.dart';
import 'screens/home_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/vaccination_screen.dart';
import 'screens/outbreak_screen.dart';
import 'screens/symptom_checker_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NirogiBharatApp());
}

class NirogiBharatApp extends StatelessWidget {
  const NirogiBharatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nirogi Bharat',
      debugShowCheckedModeBanner: false,
      // Curated Theme System with Outfit Typography
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: AppConstants.primaryColor,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppConstants.primaryColor,
          primary: AppConstants.primaryColor,
          secondary: AppConstants.secondaryColor,
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: AppConstants.lightBgColor,
        textTheme: GoogleFonts.outfitTextTheme(
          Theme.of(context).textTheme,
        ),
        dividerTheme: DividerThemeData(
          color: Colors.black12.withValues(alpha: 0.04),
          thickness: 1,
        ),
      ),
      home: const MainNavigationShell(),
    );
  }
}

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _currentIndex = 0;
  String _activeLanguage = 'en';

  void _handleLanguageChange(String newLang) {
    setState(() {
      _activeLanguage = newLang;
    });
  }


  void _handleNavigation(int newIndex) {
    setState(() {
      _currentIndex = newIndex;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Navigation pages array matching bottom tabs
    final List<Widget> pages = [
      HomeScreen(
        language: _activeLanguage,
        onLanguageChanged: _handleLanguageChange,
        onNavigate: _handleNavigation,
      ),
      ChatScreen(
        language: _activeLanguage,
      ),
      VaccinationScreen(
        language: _activeLanguage,
      ),
      OutbreakScreen(
        language: _activeLanguage,
      ),
      SymptomCheckerScreen(
        language: _activeLanguage,
      ),
    ];

    // Localized bottom navigation tab titles
    final homeLabel = AppConstants.get('home_tab', _activeLanguage);
    final chatLabel = AppConstants.get('chat_tab', _activeLanguage);
    final vaccineLabel = AppConstants.get('vaccine_tab', _activeLanguage);
    final outbreakLabel = AppConstants.get('outbreak_tab', _activeLanguage);
    final triageLabel = AppConstants.get('triage_tab', _activeLanguage);

    return Scaffold(
      body: pages[_currentIndex],
      // Bottom navigation shell with curated shadows and rounded outlines
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 16,
              offset: const Offset(0, -2),
            )
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _handleNavigation,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: AppConstants.primaryColor,
          unselectedItemColor: Colors.black38,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 10),
          elevation: 0,
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home_outlined),
              activeIcon: const Icon(Icons.home_rounded),
              label: homeLabel,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.chat_bubble_outline_rounded),
              activeIcon: const Icon(Icons.chat_bubble_rounded),
              label: chatLabel,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.calendar_month_outlined),
              activeIcon: const Icon(Icons.calendar_month_rounded),
              label: vaccineLabel,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.gpp_maybe_outlined),
              activeIcon: const Icon(Icons.gpp_maybe_rounded),
              label: outbreakLabel,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.assignment_turned_in_outlined),
              activeIcon: const Icon(Icons.assignment_turned_in_rounded),
              label: triageLabel,
            ),
          ],
        ),
      ),
    );
  }
}
