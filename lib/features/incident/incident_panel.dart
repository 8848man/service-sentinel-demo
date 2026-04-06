import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/models/incident.dart';
import '../../core/providers/incident_provider.dart';
import '../../core/providers/checklist_provider.dart';
import '../../core/mock/mock_data.dart';
import '../../ui/theme/sentinel_theme.dart';
import '../dashboard/widgets/severity_chip.dart';
import '../dashboard/widgets/status_chip.dart';
import 'widgets/log_entry_item.dart';
import 'widgets/deck_card.dart';

class IncidentPanel extends ConsumerWidget {
  const IncidentPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOpen = ref.watch(incidentPanelOpenProvider);
    final incident = ref.watch(selectedIncidentProvider);
    final w = MediaQuery.of(context).size.width * 0.42;

    return AnimatedPositioned(
      duration: Duration(milliseconds: isOpen ? 220 : 180),
      curve: isOpen ? Curves.easeOutCubic : Curves.easeInCubic,
      right: isOpen ? 0 : -w,
      top: 0,
      bottom: 0,
      width: w,
      child: _PanelContent(incident: incident),
    );
  }
}

class _PanelContent extends ConsumerWidget {
  final Incident? incident;

  const _PanelContent({required this.incident});

  void _closeAll(WidgetRef ref) {
    ref.read(incidentPanelOpenProvider.notifier).state = false;
    ref.read(checklistPanelOpenProvider.notifier).state = false;
    ref.read(selectedIncidentProvider.notifier).state = null;
    ref.read(selectedDeckProvider.notifier).state = null;
    // Checklist progress intentionally preserved across open/close
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        color: SentinelColors.panel,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          bottomLeft: Radius.circular(16),
        ),
        border: Border.all(color: SentinelColors.border),
        boxShadow: const [
          BoxShadow(blurRadius: 40, spreadRadius: -8, color: Colors.black54),
        ],
      ),
      child: incident == null
          ? const SizedBox.shrink()
          : _IncidentPanelBody(
              // Key on incident ID so _analyzeMoreExpanded resets when switching incidents
              key: ValueKey(incident!.id),
              incident: incident!,
              onClose: () => _closeAll(ref),
            ),
    );
  }
}

// ── Panel body ────────────────────────────────────────────────────────────────

class _IncidentPanelBody extends ConsumerStatefulWidget {
  final Incident incident;
  final VoidCallback onClose;

  const _IncidentPanelBody({
    super.key,
    required this.incident,
    required this.onClose,
  });

  @override
  ConsumerState<_IncidentPanelBody> createState() => _IncidentPanelBodyState();
}

class _IncidentPanelBodyState extends ConsumerState<_IncidentPanelBody> {
  bool _analyzeMoreExpanded = false;

  Color get _severityColor {
    return switch (widget.incident.severity) {
      IncidentSeverity.critical => SentinelColors.danger,
      IncidentSeverity.major => SentinelColors.warning,
      IncidentSeverity.minor => SentinelColors.textTertiary,
    };
  }

  @override
  Widget build(BuildContext context) {
    final incident = widget.incident;

    final decks = incident.decks;

    // Templates not yet assigned to this incident — surfaced by "Analyze More".
    // Extract template ID from scoped deck ID (format: "${incidentId}__${templateId}").
    final usedTemplateIds =
        incident.decks.map((d) => d.id.split('__').last).toSet();
    final extraDecks = allDecks.entries
        .where((e) => !usedTemplateIds.contains(e.key))
        .map((e) => e.value.forIncident(incident.id))
        .toList();

    // True when every assigned deck has all steps checked and incident is still open.
    final allProgress = ref.watch(checklistProgressProvider);
    final allDecksDone = incident.status != IncidentStatus.resolved &&
        incident.decks.isNotEmpty &&
        incident.decks.every((deck) {
          final steps = allProgress[deck.id];
          return steps != null &&
              steps.isNotEmpty &&
              steps.values.every((v) => v);
        });

    final showAnalyzeMore = allDecksDone && extraDecks.isNotEmpty;

    return GestureDetector(
      onTap: () => ref.read(checklistPanelOpenProvider.notifier).state = false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PanelHeader(title: incident.title, onClose: widget.onClose),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                // ── Status row ──────────────────────────────────────────────
                Row(
                  children: [
                    SeverityChip(severity: incident.severity),
                    const SizedBox(width: 6),
                    StatusChip(status: incident.status),
                    const SizedBox(width: 10),
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: _severityColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      incident.timestamp,
                      style: GoogleFonts.ibmPlexMono(
                        fontSize: 11,
                        color: SentinelColors.textTertiary,
                      ),
                    ),
                  ],
                ),
                // ── Summary ─────────────────────────────────────────────────
                const SizedBox(height: 16),
                const _SectionLabel(label: 'Summary'),
                const SizedBox(height: 8),
                Text(
                  incident.summary,
                  style: const TextStyle(
                    fontSize: 13,
                    color: SentinelColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                // ── Event log ───────────────────────────────────────────────
                const SizedBox(height: 20),
                _Divider(),
                const SizedBox(height: 16),
                const _SectionLabel(label: 'Event Log'),
                const SizedBox(height: 8),
                ...incident.logs.map((e) => LogEntryItem(entry: e)),
                // ── Resolve decks ────────────────────────────────────────────
                const SizedBox(height: 20),
                _Divider(),
                const SizedBox(height: 16),
                const _SectionLabel(label: 'Resolve Decks'),
                const SizedBox(height: 8),
                ...decks.map((deck) => DeckCard(deck: deck)),
                // ── Analyze More / Escalation paths ──────────────────────────
                if (showAnalyzeMore) ...[
                  const SizedBox(height: 8),
                  if (!_analyzeMoreExpanded)
                    _AnalyzeMoreButton(
                      extraCount: extraDecks.length,
                      onTap: () =>
                          setState(() => _analyzeMoreExpanded = true),
                    )
                  else ...[
                    _Divider(),
                    const SizedBox(height: 16),
                    const _SectionLabel(label: 'Escalation Paths'),
                    const SizedBox(height: 8),
                    ...extraDecks.map((deck) => DeckCard(deck: deck)),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Analyze More button ───────────────────────────────────────────────────────

class _AnalyzeMoreButton extends StatefulWidget {
  final int extraCount;
  final VoidCallback onTap;

  const _AnalyzeMoreButton({required this.extraCount, required this.onTap});

  @override
  State<_AnalyzeMoreButton> createState() => _AnalyzeMoreButtonState();
}

class _AnalyzeMoreButtonState extends State<_AnalyzeMoreButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final color =
        _hovered ? SentinelColors.primary : SentinelColors.textTertiary;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: _hovered
                ? SentinelColors.primary.withValues(alpha: 0.05)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: _hovered
                  ? SentinelColors.primary.withValues(alpha: 0.25)
                  : SentinelColors.border,
            ),
          ),
          child: Row(
            children: [
              Icon(Icons.manage_search, size: 14, color: color),
              const SizedBox(width: 8),
              Text(
                'Analyze More',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: color,
                ),
              ),
              const Spacer(),
              Text(
                '${widget.extraCount} more '
                'path${widget.extraCount == 1 ? '' : 's'}',
                style: GoogleFonts.ibmPlexMono(fontSize: 11, color: color),
              ),
              const SizedBox(width: 6),
              Icon(Icons.add, size: 14, color: color),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Shared chrome ─────────────────────────────────────────────────────────────

class _PanelHeader extends StatelessWidget {
  final String title;
  final VoidCallback onClose;

  const _PanelHeader({required this.title, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: SentinelColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: SentinelColors.textPrimary,
                letterSpacing: -0.2,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          _CloseButton(onTap: onClose),
        ],
      ),
    );
  }
}

class _CloseButton extends StatefulWidget {
  final VoidCallback onTap;

  const _CloseButton({required this.onTap});

  @override
  State<_CloseButton> createState() => _CloseButtonState();
}

class _CloseButtonState extends State<_CloseButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: _hovered
                ? SentinelColors.textTertiary.withValues(alpha: 0.15)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: const Icon(
            Icons.close,
            size: 16,
            color: SentinelColors.textTertiary,
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;

  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: GoogleFonts.ibmPlexMono(
        fontSize: 10,
        color: SentinelColors.textTertiary,
        letterSpacing: 1.2,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(height: 1, color: SentinelColors.border);
  }
}
