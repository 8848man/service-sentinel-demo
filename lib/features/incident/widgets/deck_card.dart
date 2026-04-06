import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/models/resolve_deck.dart';
import '../../../core/providers/checklist_provider.dart';
import '../../../core/providers/incident_provider.dart';
import '../../../ui/theme/sentinel_theme.dart';

class DeckCard extends ConsumerStatefulWidget {
  final ResolveDeck deck;

  const DeckCard({super.key, required this.deck});

  @override
  ConsumerState<DeckCard> createState() => _DeckCardState();
}

class _DeckCardState extends ConsumerState<DeckCard> {
  bool _hovered = false;

  void _onTap() {
    ref.read(selectedDeckProvider.notifier).state = widget.deck;
    ref.read(checklistPanelOpenProvider.notifier).state = true;
    ref.read(checklistProgressProvider.notifier).loadDeck(widget.deck);
  }

  @override
  Widget build(BuildContext context) {
    final selected = ref.watch(selectedDeckProvider)?.id == widget.deck.id;
    final allProgress = ref.watch(checklistProgressProvider);
    final incident = ref.watch(selectedIncidentProvider);

    // Highest priority: this deck was used to resolve the incident
    final isResolvedDeck = incident?.resolvedByDeckId == widget.deck.id;

    final isDone = ref
        .read(checklistProgressProvider.notifier)
        .isDeckComplete(widget.deck.id);

    final deckState = allProgress[widget.deck.id];
    final hasProgress = deckState != null && deckState.values.any((v) => v);

    final completedCount = deckState?.values.where((v) => v).length ?? 0;
    final totalCount = widget.deck.steps.length;

    // State priority: resolvedDeck > selected > allDone > hasProgress > default
    Color borderColor;
    Color bgColor;
    Color iconColor;
    Color titleColor;

    if (isResolvedDeck) {
      borderColor = SentinelColors.success.withValues(alpha: 0.40);
      bgColor = SentinelColors.success.withValues(alpha: 0.08);
      iconColor = SentinelColors.success;
      titleColor = SentinelColors.success;
    } else if (selected) {
      borderColor = SentinelColors.primary.withValues(alpha: 0.40);
      bgColor = SentinelColors.primary.withValues(alpha: 0.12);
      iconColor = SentinelColors.primary;
      titleColor = SentinelColors.primary;
    } else if (isDone) {
      borderColor = SentinelColors.success.withValues(alpha: 0.30);
      bgColor = SentinelColors.success.withValues(alpha: 0.06);
      iconColor = SentinelColors.success;
      titleColor = SentinelColors.success;
    } else if (hasProgress) {
      borderColor = SentinelColors.warning.withValues(alpha: 0.30);
      bgColor = SentinelColors.warning.withValues(alpha: 0.05);
      iconColor = SentinelColors.warning;
      titleColor = SentinelColors.textSecondary;
    } else {
      borderColor = SentinelColors.border;
      bgColor = _hovered ? const Color(0xFF1A2436) : const Color(0xFF0D1520);
      iconColor = SentinelColors.textTertiary;
      titleColor = SentinelColors.textSecondary;
    }

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: _onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              Icon(
                isResolvedDeck
                    ? Icons.task_alt
                    : isDone
                        ? Icons.check_circle_outline
                        : Icons.layers_outlined,
                size: 15,
                color: iconColor,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  widget.deck.title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: titleColor,
                  ),
                ),
              ),
              if (isResolvedDeck)
                Text(
                  'Resolved',
                  style: GoogleFonts.ibmPlexMono(
                    fontSize: 11,
                    color: SentinelColors.success,
                    fontWeight: FontWeight.w600,
                  ),
                )
              else if (isDone)
                Text(
                  'All done',
                  style: GoogleFonts.ibmPlexMono(
                    fontSize: 11,
                    color: SentinelColors.success,
                  ),
                )
              else if (hasProgress)
                Text(
                  '$completedCount/$totalCount',
                  style: GoogleFonts.ibmPlexMono(
                    fontSize: 11,
                    color: SentinelColors.warning,
                  ),
                )
              else
                Text(
                  '$totalCount steps',
                  style: GoogleFonts.ibmPlexMono(
                    fontSize: 11,
                    color: SentinelColors.textTertiary,
                  ),
                ),
              const SizedBox(width: 6),
              Icon(
                Icons.chevron_right,
                size: 16,
                color: iconColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
