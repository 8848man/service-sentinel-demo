import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/models/incident.dart';
import '../../../core/providers/incident_provider.dart';
import '../../../core/providers/checklist_provider.dart';
import '../../../ui/theme/sentinel_theme.dart';
import 'severity_chip.dart';

class IncidentCard extends ConsumerStatefulWidget {
  final Incident incident;

  const IncidentCard({super.key, required this.incident});

  @override
  ConsumerState<IncidentCard> createState() => _IncidentCardState();
}

class _IncidentCardState extends ConsumerState<IncidentCard> {
  bool _hovered = false;

  Color get _severityColor {
    return switch (widget.incident.severity) {
      IncidentSeverity.critical => SentinelColors.danger,
      IncidentSeverity.major => SentinelColors.warning,
      IncidentSeverity.minor => SentinelColors.textTertiary,
    };
  }

  void _onTap() {
    // Viewing an open incident with resolve decks implicitly starts work on it.
    if (widget.incident.status == IncidentStatus.open &&
        widget.incident.decks.isNotEmpty) {
      ref.read(incidentListProvider.notifier).updateStatus(
            widget.incident.id,
            IncidentStatus.inProgress,
          );
      // Use the freshly updated object so the panel shows the correct status.
      final updated = ref
          .read(incidentListProvider)
          .firstWhere((i) => i.id == widget.incident.id);
      ref.read(selectedIncidentProvider.notifier).state = updated;
    } else {
      ref.read(selectedIncidentProvider.notifier).state = widget.incident;
    }
    ref.read(incidentPanelOpenProvider.notifier).state = true;
    ref.read(selectedDeckProvider.notifier).state = null;
    ref.read(checklistPanelOpenProvider.notifier).state = false;
    // Checklist progress intentionally preserved across open/close
  }

  @override
  Widget build(BuildContext context) {
    final selected =
        ref.watch(selectedIncidentProvider)?.id == widget.incident.id;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: _onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.only(bottom: 8),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: selected
                ? SentinelColors.primary.withValues(alpha: 0.06)
                : _hovered
                    ? const Color(0xFF1C2535)
                    : SentinelColors.panel,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: SentinelColors.border),
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 4,
                  color: selected ? SentinelColors.primary : _severityColor,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.incident.title,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? SentinelColors.primary
                                : SentinelColors.textPrimary,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.incident.summary,
                          style: const TextStyle(
                            fontSize: 11,
                            color: SentinelColors.textSecondary,
                            height: 1.4,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            SeverityChip(severity: widget.incident.severity),
                            const Spacer(),
                            Text(
                              widget.incident.timestamp,
                              style: GoogleFonts.ibmPlexMono(
                                fontSize: 10,
                                color: SentinelColors.textTertiary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
