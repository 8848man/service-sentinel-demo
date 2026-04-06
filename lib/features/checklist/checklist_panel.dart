import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/incident_provider.dart';
import '../../core/providers/checklist_provider.dart';
import '../../ui/theme/sentinel_theme.dart';
import 'widgets/checklist_step_item.dart';
import 'widgets/progress_bar.dart';

class ChecklistPanel extends ConsumerWidget {
  const ChecklistPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOpen = ref.watch(checklistPanelOpenProvider);
    final w = MediaQuery.of(context).size.width * 0.32;
    return AnimatedPositioned(
      duration: Duration(milliseconds: isOpen ? 220 : 180),
      curve: isOpen ? Curves.easeOutCubic : Curves.easeInCubic,
      right: isOpen ? 0 : -w,
      top: 0,
      bottom: 0,
      width: w,
      child: const _ChecklistPanelContent(),
    );
  }
}

class _ChecklistPanelContent extends ConsumerWidget {
  const _ChecklistPanelContent();

  void _closeDeck(WidgetRef ref) {
    ref.read(checklistPanelOpenProvider.notifier).state = false;
    ref.read(selectedDeckProvider.notifier).state = null;
    // Checklist progress is intentionally preserved
  }

  void _resolveAndClose(WidgetRef ref, String incidentId, String deckId) {
    ref.read(incidentListProvider.notifier).resolve(incidentId, deckId);
    ref.read(checklistProgressProvider.notifier).reset();
    ref.read(incidentPanelOpenProvider.notifier).state = false;
    ref.read(checklistPanelOpenProvider.notifier).state = false;
    ref.read(selectedIncidentProvider.notifier).state = null;
    ref.read(selectedDeckProvider.notifier).state = null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deck = ref.watch(selectedDeckProvider);
    final allProgress = ref.watch(checklistProgressProvider);
    final incident = ref.watch(selectedIncidentProvider);

    final progress =
        deck != null ? (allProgress[deck.id] ?? {}) : <String, bool>{};
    final completed = progress.values.where((v) => v).length;
    final total = progress.length;
    final allDone = total > 0 && completed == total;

    int? firstUncheckedIndex;
    if (deck != null) {
      for (int i = 0; i < deck.steps.length; i++) {
        if (!(progress[deck.steps[i].id] ?? false)) {
          firstUncheckedIndex = i;
          break;
        }
      }
    }

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: SentinelColors.panelDeep,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          bottomLeft: Radius.circular(16),
        ),
        border: Border.all(color: SentinelColors.border),
        boxShadow: const [
          BoxShadow(blurRadius: 40, spreadRadius: -8, color: Colors.black54),
        ],
      ),
      child: deck == null
          ? const SizedBox.shrink()
          : Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(width: 1, color: SentinelColors.primary),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ChecklistHeader(
                        title: deck.title,
                        onClose: () => _closeDeck(ref),
                      ),
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                          children: [
                            ProgressBar(completed: completed, total: total),
                            const SizedBox(height: 16),
                            Container(height: 1, color: SentinelColors.border),
                            const SizedBox(height: 12),
                            ...deck.steps.asMap().entries.map((entry) {
                              final i = entry.key;
                              final step = entry.value;
                              final isChecked = progress[step.id] ?? false;
                              final isActive = firstUncheckedIndex == i;
                              return ChecklistStepItem(
                                step: step,
                                checked: isChecked,
                                isActive: isActive,
                                onToggle: () => ref
                                    .read(checklistProgressProvider.notifier)
                                    .toggleStep(deck.id, step.id),
                              );
                            }),
                          ],
                        ),
                      ),
                      _ResolveButton(
                        enabled: allDone,
                        onTap: incident != null
                            ? () => _resolveAndClose(
                                ref, incident.id, deck.id)
                            : () {},
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _ChecklistHeader extends StatelessWidget {
  final String title;
  final VoidCallback onClose;

  const _ChecklistHeader({required this.title, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 10, 16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: SentinelColors.border)),
      ),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: SentinelColors.primary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: SentinelColors.textPrimary,
                letterSpacing: -0.1,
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
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: _hovered
                ? SentinelColors.textTertiary.withValues(alpha: 0.15)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: const Icon(
            Icons.close,
            size: 14,
            color: SentinelColors.textTertiary,
          ),
        ),
      ),
    );
  }
}

class _ResolveButton extends StatefulWidget {
  final bool enabled;
  final VoidCallback onTap;

  const _ResolveButton({required this.enabled, required this.onTap});

  @override
  State<_ResolveButton> createState() => _ResolveButtonState();
}

class _ResolveButtonState extends State<_ResolveButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: SentinelColors.border)),
      ),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        cursor: widget.enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        child: GestureDetector(
          onTap: widget.enabled ? widget.onTap : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: widget.enabled
                  ? _hovered
                        ? SentinelColors.primary.withValues(alpha: 0.85)
                        : SentinelColors.primary
                  : SentinelColors.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: widget.enabled
                    ? Colors.transparent
                    : SentinelColors.primary.withValues(alpha: 0.20),
              ),
            ),
            child: Center(
              child: Text(
                'Mark as Resolved',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: widget.enabled
                      ? Colors.white
                      : SentinelColors.primary.withValues(alpha: 0.35),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
