import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/models/incident.dart';
import '../../../ui/theme/sentinel_theme.dart';

class LogEntryItem extends StatelessWidget {
  final LogEntry entry;

  const LogEntryItem({super.key, required this.entry});

  Color get _dotColor {
    return switch (entry.level) {
      LogLevel.error => SentinelColors.danger,
      LogLevel.warn => SentinelColors.warning,
      LogLevel.info => SentinelColors.primary,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            entry.timestamp,
            style: GoogleFonts.ibmPlexMono(
              fontSize: 11,
              color: SentinelColors.textTertiary,
            ),
          ),
          const SizedBox(width: 10),
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: _dotColor,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              entry.message,
              style: const TextStyle(
                fontSize: 12,
                color: SentinelColors.textSecondary,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
