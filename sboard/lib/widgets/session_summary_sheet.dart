import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/mission.dart';
import '../services/gemini_live_service.dart';
import '../theme.dart';

enum SessionSummaryAction { exit, retry }

class SessionSummarySheet extends StatelessWidget {
  final Mission mission;
  final MissionResult result;
  final Duration elapsed;
  final Set<String> completedObjectives;
  final int positiveMomentsCount;

  const SessionSummarySheet({
    super.key,
    required this.mission,
    required this.result,
    required this.elapsed,
    required this.completedObjectives,
    required this.positiveMomentsCount,
  });

  String _formatDuration(Duration d) {
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;
    final score = result.score;

    return Container(
      padding: EdgeInsets.fromLTRB(24, 20, 24, 20 + bottomPadding),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),

          // Mission emoji
          Text(mission.emoji, style: const TextStyle(fontSize: 48)),
          const SizedBox(height: 12),

          Text(
            'Mission Complete!',
            style: GoogleFonts.splineSans(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            mission.title,
            style: GoogleFonts.splineSans(
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 20),

          // Stars
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (i) {
              return TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: i < score ? 1.0 : 0.0),
                duration: Duration(milliseconds: 400 + (i * 200)),
                curve: Curves.elasticOut,
                builder: (_, value, child) {
                  return Transform.scale(
                    scale: 0.5 + (value * 0.5),
                    child: Opacity(
                      opacity: 0.3 + (value * 0.7),
                      child: child,
                    ),
                  );
                },
                child: Icon(
                  Icons.star_rounded,
                  size: 48,
                  color: i < score
                      ? Colors.amber
                      : Colors.grey.shade300,
                ),
              );
            }),
          ),
          const SizedBox(height: 16),

          // Feedback
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: SBoardTheme.primary.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              result.feedback,
              textAlign: TextAlign.center,
              style: GoogleFonts.splineSans(
                fontSize: 14,
                color: const Color(0xFF1E293B),
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Stats row
          Row(
            children: [
              _StatChip(
                icon: Icons.timer_outlined,
                label: _formatDuration(elapsed),
              ),
              const SizedBox(width: 8),
              _StatChip(
                icon: Icons.check_circle_outline,
                label:
                    '${completedObjectives.length}/${mission.objectives.length}',
              ),
              const SizedBox(width: 8),
              _StatChip(
                icon: Icons.star_outline,
                label: '$positiveMomentsCount',
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Objectives
          ...mission.objectives.map((obj) {
            final hit = completedObjectives.contains(obj);
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Icon(
                    hit
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked,
                    color: hit ? Colors.green : Colors.grey.shade300,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      obj,
                      style: GoogleFonts.splineSans(
                        fontSize: 13,
                        color: hit
                            ? const Color(0xFF1E293B)
                            : Colors.grey.shade400,
                        fontWeight: hit ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 20),

          // Actions
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pop(
                      context, SessionSummaryAction.retry),
                  icon: const Icon(Icons.replay, size: 18),
                  label: const Text('Try Again'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => Navigator.pop(
                      context, SessionSummaryAction.exit),
                  icon: const Icon(Icons.check, size: 18),
                  label: const Text('Done'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _StatChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: Colors.grey.shade500),
            const SizedBox(width: 4),
            Text(
              label,
              style: GoogleFonts.splineSans(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1E293B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
