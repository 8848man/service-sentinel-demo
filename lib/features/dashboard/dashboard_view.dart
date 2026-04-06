import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/models/incident.dart';
import '../../core/providers/incident_provider.dart';
import '../../ui/theme/sentinel_theme.dart';
import 'widgets/incident_card.dart';

class DashboardView extends ConsumerWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final incidents = ref.watch(incidentListProvider);

    final bySeverity = {
      for (final sev in IncidentSeverity.values)
        sev: incidents.where((i) => i.severity == sev).toList(),
    };

    return Container(
      color: SentinelColors.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _DashboardHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final sev in IncidentSeverity.values)
                    if (bySeverity[sev]!.isNotEmpty)
                      _SeveritySection(
                        severity: sev,
                        incidents: bySeverity[sev]!,
                      ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Severity section ────────────────────────────────────────────────────────

class _SeveritySection extends StatelessWidget {
  final IncidentSeverity severity;
  final List<Incident> incidents;

  const _SeveritySection({
    required this.severity,
    required this.incidents,
  });

  @override
  Widget build(BuildContext context) {
    final open =
        incidents.where((i) => i.status == IncidentStatus.open).toList();
    final inProgress =
        incidents.where((i) => i.status == IncidentStatus.inProgress).toList();
    final resolved =
        incidents.where((i) => i.status == IncidentStatus.resolved).toList();

    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SeverityHeader(severity: severity, total: incidents.length),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _StatusColumn(
                  status: IncidentStatus.open,
                  incidents: open,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatusColumn(
                  status: IncidentStatus.inProgress,
                  incidents: inProgress,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatusColumn(
                  status: IncidentStatus.resolved,
                  incidents: resolved,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SeverityHeader extends StatelessWidget {
  final IncidentSeverity severity;
  final int total;

  const _SeverityHeader({required this.severity, required this.total});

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
    return Row(
      children: [
        Container(
          width: 3,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          _label,
          style: GoogleFonts.ibmPlexMono(
            fontSize: 11,
            color: color,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            '$total',
            style: GoogleFonts.ibmPlexMono(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

// ── Status column ────────────────────────────────────────────────────────────

class _StatusColumn extends StatelessWidget {
  final IncidentStatus status;
  final List<Incident> incidents;

  const _StatusColumn({required this.status, required this.incidents});

  Color get _color {
    return switch (status) {
      IncidentStatus.open => SentinelColors.primary,
      IncidentStatus.inProgress => SentinelColors.warning,
      IncidentStatus.resolved => SentinelColors.success,
    };
  }

  String get _label {
    return switch (status) {
      IncidentStatus.open => 'Open',
      IncidentStatus.inProgress => 'In Progress',
      IncidentStatus.resolved => 'Resolved',
    };
  }

  @override
  Widget build(BuildContext context) {
    final color = _color;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StatusColumnHeader(label: _label, color: color, count: incidents.length),
        const SizedBox(height: 8),
        if (incidents.isEmpty)
          _EmptyColumnPlaceholder(color: color)
        else
          ...incidents.map((i) => IncidentCard(incident: i)),
      ],
    );
  }
}

class _StatusColumnHeader extends StatelessWidget {
  final String label;
  final Color color;
  final int count;

  const _StatusColumnHeader({
    required this.label,
    required this.color,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: count > 0 ? color : color.withValues(alpha: 0.30),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: count > 0 ? color : color.withValues(alpha: 0.40),
            ),
          ),
          const Spacer(),
          if (count > 0)
            Text(
              '$count',
              style: GoogleFonts.ibmPlexMono(
                fontSize: 11,
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyColumnPlaceholder extends StatelessWidget {
  final Color color;

  const _EmptyColumnPlaceholder({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: SentinelColors.border,
          style: BorderStyle.solid,
        ),
      ),
      child: Center(
        child: Text(
          '—',
          style: TextStyle(
            fontSize: 16,
            color: SentinelColors.textTertiary.withValues(alpha: 0.40),
          ),
        ),
      ),
    );
  }
}

// ── Dashboard header ─────────────────────────────────────────────────────────

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 20),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: SentinelColors.border)),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: SentinelColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Sentinel',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: SentinelColors.textPrimary,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              const Text(
                'Incident Command Center',
                style: TextStyle(
                  fontSize: 13,
                  color: SentinelColors.textSecondary,
                ),
              ),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: SentinelColors.border,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: SentinelColors.border),
            ),
            child: Text(
              '14:32 UTC',
              style: GoogleFonts.ibmPlexMono(
                fontSize: 12,
                color: SentinelColors.textTertiary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
