import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants.dart';
import '../core/api_service.dart';

class VaccinationScreen extends StatefulWidget {
  final String language;

  const VaccinationScreen({
    super.key,
    required this.language,
  });

  @override
  State<VaccinationScreen> createState() => _VaccinationScreenState();
}

class _VaccinationScreenState extends State<VaccinationScreen> {
  DateTime? _selectedDate;
  List<dynamic> _schedule = [];
  bool _isLoading = false;
  
  // Track checked vaccines locally and in SharedPreferences
  Map<String, bool> _completedVaccines = {};

  @override
  void initState() {
    super.initState();
    _loadTrackerState();
  }

  @override
  void didUpdateWidget(covariant VaccinationScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.language != widget.language && _selectedDate != null) {
      _generateSchedule();
    }
  }

  Future<void> _loadTrackerState() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys();
    final Map<String, bool> completed = {};
    for (var key in keys) {
      if (key.startsWith('vac_')) {
        completed[key.replaceFirst('vac_', '')] = prefs.getBool(key) ?? false;
      }
    }
    setState(() {
      _completedVaccines = completed;
    });
  }

  Future<void> _toggleVaccine(String vacName, bool? value) async {
    final newValue = value ?? false;
    setState(() {
      _completedVaccines[vacName] = newValue;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('vac_$vacName', newValue);
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2010),
      lastDate: DateTime(2035),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppConstants.primaryColor,
              onPrimary: Colors.white,
              onSurface: AppConstants.darkBgColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      _generateSchedule();
    }
  }

  Future<void> _generateSchedule() async {
    if (_selectedDate == null) return;
    setState(() => _isLoading = true);

    final dobStr = "${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}";
    try {
      final res = await ApiService.getVaccinationSchedule(dobStr, widget.language);
      setState(() {
        _schedule = res['schedule'] ?? [];
        _isLoading = false;
      });
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = AppConstants.get('vaccine_scheduler_title', widget.language);
    final subtitle = AppConstants.get('vaccine_scheduler_subtitle', widget.language);
    final prompt = AppConstants.get('vaccine_dob_prompt', widget.language);
    final timelineHeader = AppConstants.get('vaccine_timeline_header', widget.language);
    final preventsLabel = AppConstants.get('vaccine_prevents', widget.language);
    final dosageLabel = AppConstants.get('vaccine_dosage', widget.language);

    return Scaffold(
      backgroundColor: AppConstants.lightBgColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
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

            // Date of birth configuration card
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ],
                border: Border.all(color: Colors.black12.withValues(alpha: 0.04)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          prompt,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _selectedDate == null
                              ? (widget.language == 'hi'
                                  ? 'तिथि चुनें...'
                                  : widget.language == 'gu'
                                      ? 'તારીખ પસંદ કરો...'
                                      : 'No date selected...')
                              : "${_selectedDate!.day.toString().padLeft(2, '0')}/${_selectedDate!.month.toString().padLeft(2, '0')}/${_selectedDate!.year}",
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppConstants.primaryDarkColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () => _selectDate(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppConstants.primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    child: Text(
                      _selectedDate == null
                          ? (widget.language == 'hi'
                              ? 'चुनें'
                              : widget.language == 'gu'
                                  ? 'પસંદ કરો'
                                  : 'Select')
                          : (widget.language == 'hi'
                              ? 'बदलें'
                              : widget.language == 'gu'
                                  ? 'બદલો'
                                  : 'Change'),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),

            // Immunization Timeline
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: AppConstants.primaryColor))
                  : _schedule.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.calendar_month_outlined,
                                size: 54,
                                color: AppConstants.primaryColor.withValues(alpha: 0.2),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                widget.language == 'hi'
                                    ? 'टीकाकरण कार्यक्रम देखने के लिए जन्म तिथि चुनें।'
                                    : widget.language == 'gu'
                                        ? 'રસીકરણ સમયરેખા જોવા માટે જન્મ તારીખ પસંદ કરો.'
                                        : 'Please select child birthdate to view timeline planner.',
                                style: const TextStyle(color: Colors.black38, fontSize: 12, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                              child: Text(
                                timelineHeader,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: AppConstants.primaryDarkColor,
                                ),
                              ),
                            ),
                            Expanded(
                              child: ListView.builder(
                                padding: const EdgeInsets.only(left: 16, right: 16, bottom: 20),
                                itemCount: _schedule.length,
                                itemBuilder: (context, index) {
                                  final item = _schedule[index];
                                  final isChecked = _completedVaccines[item['name']] ?? false;

                                  return Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Custom Timeline node indicator
                                      Column(
                                        children: [
                                          AnimatedContainer(
                                            duration: const Duration(milliseconds: 200),
                                            width: 24,
                                            height: 24,
                                            decoration: BoxDecoration(
                                              color: isChecked ? AppConstants.secondaryColor : Colors.white,
                                              border: Border.all(
                                                color: isChecked ? AppConstants.secondaryColor : AppConstants.primaryColor,
                                                width: 2,
                                              ),
                                              shape: BoxShape.circle,
                                            ),
                                            child: isChecked
                                                ? const Icon(Icons.check, size: 14, color: Colors.white)
                                                : null,
                                          ),
                                          if (index < _schedule.length - 1)
                                            Container(
                                              width: 2,
                                              height: 94,
                                              color: isChecked
                                                  ? AppConstants.secondaryColor.withValues(alpha: 0.5)
                                                  : AppConstants.primaryColor.withValues(alpha: 0.2),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(width: 14),
                                      // Timeline Node Info details card
                                      Expanded(
                                        child: Container(
                                          margin: const EdgeInsets.only(bottom: 12),
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(16),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withValues(alpha: 0.015),
                                                blurRadius: 8,
                                                offset: const Offset(0, 3),
                                              )
                                            ],
                                            border: Border.all(color: Colors.black12.withValues(alpha: 0.04)),
                                          ),
                                          child: Row(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Row(
                                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                      children: [
                                                        Text(
                                                          item['name'] ?? '',
                                                          style: TextStyle(
                                                            fontWeight: FontWeight.bold,
                                                            fontSize: 14,
                                                            color: isChecked ? Colors.grey : AppConstants.darkBgColor,
                                                          ),
                                                        ),
                                                        Text(
                                                          item['due_date'] ?? '',
                                                          style: TextStyle(
                                                            fontSize: 11,
                                                            fontWeight: FontWeight.bold,
                                                            color: isChecked ? Colors.grey : AppConstants.primaryColor,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    const SizedBox(height: 2),
                                                    Text(
                                                      item['due_age'] ?? '',
                                                      style: const TextStyle(
                                                        fontSize: 11,
                                                        color: Colors.black45,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                    const Divider(height: 12),
                                                    Text(
                                                      "$preventsLabel ${item['prevents'] ?? ''}",
                                                      style: TextStyle(
                                                        fontSize: 11,
                                                        color: isChecked ? Colors.grey : Colors.black87,
                                                        fontWeight: FontWeight.w500,
                                                      ),
                                                    ),
                                                    if (item['dosage_route'] != null && item['dosage_route'].isNotEmpty) ...[
                                                      const SizedBox(height: 2),
                                                      Text(
                                                        "$dosageLabel ${item['dosage_route'] ?? ''}",
                                                        style: const TextStyle(
                                                          fontSize: 10,
                                                          color: Colors.black45,
                                                          fontWeight: FontWeight.w500,
                                                        ),
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Checkbox(
                                                value: isChecked,
                                                activeColor: AppConstants.secondaryColor,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(6),
                                                ),
                                                onChanged: (val) => _toggleVaccine(item['name'] ?? '', val),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
