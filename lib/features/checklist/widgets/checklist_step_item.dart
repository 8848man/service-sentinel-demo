import 'package:flutter/material.dart';
import '../../../core/models/checklist_step.dart';
import '../../../ui/theme/sentinel_theme.dart';

class ChecklistStepItem extends StatelessWidget {
  final ChecklistStep step;
  final bool checked;
  final bool isActive;
  final VoidCallback onToggle;

  const ChecklistStepItem({
    super.key,
    required this.step,
    required this.checked,
    required this.isActive,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onToggle,
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.transparent,
            border: Border(
              left: BorderSide(
                color: isActive
                    ? SentinelColors.primary
                    : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: checked ? SentinelColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(3),
                  border: Border.all(
                    color: checked
                        ? SentinelColors.primary
                        : const Color(0x33FFFFFF),
                  ),
                ),
                child: checked
                    ? const Icon(
                        Icons.check,
                        size: 10,
                        color: Colors.white,
                      )
                    : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step.title,
                      style: TextStyle(
                        fontSize: 13,
                        color: checked
                            ? SentinelColors.textTertiary
                            : isActive
                                ? SentinelColors.textPrimary
                                : SentinelColors.textSecondary,
                        decoration: checked
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                        fontWeight: isActive && !checked
                            ? FontWeight.w500
                            : FontWeight.normal,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      step.reason,
                      style: const TextStyle(
                        fontSize: 11,
                        color: SentinelColors.textTertiary,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
