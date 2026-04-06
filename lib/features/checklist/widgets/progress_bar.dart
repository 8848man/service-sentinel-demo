import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../ui/theme/sentinel_theme.dart';

class ProgressBar extends StatelessWidget {
  final int completed;
  final int total;

  const ProgressBar({super.key, required this.completed, required this.total});

  @override
  Widget build(BuildContext context) {
    final fraction = total == 0 ? 0.0 : completed / total;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '$completed / $total completed',
              style: GoogleFonts.ibmPlexMono(
                fontSize: 11,
                color: SentinelColors.textTertiary,
              ),
            ),
            Text(
              '${(fraction * 100).round()}%',
              style: GoogleFonts.ibmPlexMono(
                fontSize: 11,
                color: SentinelColors.textTertiary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          height: 3,
          width: double.infinity,
          decoration: BoxDecoration(
            color: SentinelColors.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(2),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    width: constraints.maxWidth * fraction,
                    decoration: BoxDecoration(
                      color: completed == total && total > 0
                          ? SentinelColors.success
                          : SentinelColors.primary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
