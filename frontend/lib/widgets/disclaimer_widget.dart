import 'package:flutter/material.dart';
import '../core/constants.dart';

class DisclaimerWidget extends StatelessWidget {
  final String language;

  const DisclaimerWidget({
    super.key,
    required this.language,
  });

  @override
  Widget build(BuildContext context) {
    final title = AppConstants.get('disclaimer_title', language);
    final body = AppConstants.get('disclaimer_body', language);

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppConstants.warningColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppConstants.warningColor.withValues(alpha: 0.3), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.shield_outlined,
            color: AppConstants.warningColor,
            size: 28,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: AppConstants.warningColor.withDarker(), // Custom extension or standard color
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  body,
                  style: TextStyle(
                    color: Colors.black87.withValues(alpha: 0.7),
                    height: 1.4,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Simple color helper extension to guarantee a darker shade on different Flutter environments
extension ColorDarken on Color {
  Color withDarker() {
    return const Color(0xFFD97706); // Dark Amber 600
  }
}
