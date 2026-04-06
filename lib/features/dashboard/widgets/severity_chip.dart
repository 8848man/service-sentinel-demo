import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/models/incident.dart';
import '../../../ui/theme/sentinel_theme.dart';

class SeverityChip extends StatelessWidget {
  final IncidentSeverity severity;

  const SeverityChip({super.key, required this.severity});

  Color get _color {
    return switch (severity) {
      IncidentSeverity.critical => SentinelColors.danger,
      IncidentSeverity.major => SentinelColors.warning,
      IncidentSeverity.minor => SentinelColors.textTertiary,
    };
  }

  String get _label {
    return switch (severity) {
      IncidentSeverity.critical => 'CRITICAL',
      IncidentSeverity.major => 'MAJOR',
      IncidentSeverity.minor => 'MINOR',
    };
  }

  @override
  Widget build(BuildContext context) {
    final color = _color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.20)),
      ),
      child: Text(
        _label,
        style: GoogleFonts.ibmPlexMono(
          fontSize: 11,
          color: color,
          letterSpacing: 0.5,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
