import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/models/incident.dart';
import '../../../ui/theme/sentinel_theme.dart';

class StatusChip extends StatelessWidget {
  final IncidentStatus status;

  const StatusChip({super.key, required this.status});

  Color get _color {
    return switch (status) {
      IncidentStatus.open => SentinelColors.primary,
      IncidentStatus.inProgress => SentinelColors.warning,
      IncidentStatus.resolved => SentinelColors.success,
    };
  }

  String get _label {
    return switch (status) {
      IncidentStatus.open => 'OPEN',
      IncidentStatus.inProgress => 'IN PROGRESS',
      IncidentStatus.resolved => 'RESOLVED',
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
