import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/mission.dart';

class MissionHud extends StatefulWidget {
  final Mission mission;
  final Set<String> completedObjectives;

  const MissionHud({
    super.key,
    required this.mission,
    required this.completedObjectives,
  });

  @override
  State<MissionHud> createState() => _MissionHudState();
}

class _MissionHudState extends State<MissionHud> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final total = widget.mission.objectives.length;
    final done = widget.completedObjectives.length;

    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.15),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text(
                  widget.mission.emoji,
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.mission.title,
                    style: GoogleFonts.splineSans(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: done == total
                        ? Colors.green.withValues(alpha: 0.3)
                        : Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '$done/$total',
                    style: GoogleFonts.splineSans(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  _expanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: Colors.white54,
                  size: 20,
                ),
              ],
            ),
            if (_expanded) ...[
              const SizedBox(height: 8),
              ...widget.mission.objectives.map((obj) {
                final hit = widget.completedObjectives.contains(obj);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      Icon(
                        hit
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked,
                        color: hit ? Colors.greenAccent : Colors.white38,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          obj,
                          style: GoogleFonts.splineSans(
                            color: hit ? Colors.white : Colors.white70,
                            fontSize: 12,
                            fontWeight:
                                hit ? FontWeight.w600 : FontWeight.w400,
                            decoration:
                                hit ? TextDecoration.lineThrough : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }
}
