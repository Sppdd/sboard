import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/mission.dart';
import '../theme.dart';

const _categoryColors = {
  'greetings': Color(0xFF4CAF50),
  'feelings': Color(0xFFE91E63),
  'requests': Color(0xFFFF9800),
  'routines': Color(0xFF2196F3),
  'social': Color(0xFF9C27B0),
};

const _difficultyStars = {
  'Easy': 1,
  'Medium': 2,
  'Hard': 3,
};

/// Shows a bottom sheet for mission selection. Returns the chosen [Mission]
/// or `null` for free-talk mode.
Future<Mission?> showMissionPicker(BuildContext context) async {
  return showModalBottomSheet<Mission?>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _MissionPickerContent(),
  );
}

class _MissionPickerContent extends StatelessWidget {
  const _MissionPickerContent();

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Choose a Mission',
            style: GoogleFonts.splineSans(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Pick a scenario to practice, or just free talk',
            style: GoogleFonts.splineSans(
              fontSize: 13,
              color: Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 16),

          // Free Talk card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _FreeTalkCard(
              onTap: () => Navigator.pop(context, null),
            ),
          ),
          const SizedBox(height: 16),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'MISSIONS',
                style: GoogleFonts.splineSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: Colors.grey.shade400,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Mission grid
          Flexible(
            child: GridView.builder(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomPadding),
              shrinkWrap: true,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.92,
              ),
              itemCount: Mission.all.length,
              itemBuilder: (_, i) {
                final mission = Mission.all[i];
                return _MissionCard(
                  mission: mission,
                  onTap: () => Navigator.pop(context, mission),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FreeTalkCard extends StatelessWidget {
  final VoidCallback onTap;
  const _FreeTalkCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [SBoardTheme.primary, SBoardTheme.primaryLight],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Text('💬', style: TextStyle(fontSize: 24)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Free Talk',
                    style: GoogleFonts.splineSans(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    'Open conversation — talk about anything!',
                    style: GoogleFonts.splineSans(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 16),
          ],
        ),
      ),
    );
  }
}

class _MissionCard extends StatelessWidget {
  final Mission mission;
  final VoidCallback onTap;

  const _MissionCard({required this.mission, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final catColor = _categoryColors[mission.category] ?? SBoardTheme.primary;
    final stars = _difficultyStars[mission.difficulty] ?? 1;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: catColor.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: catColor.withValues(alpha: 0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(mission.emoji, style: const TextStyle(fontSize: 32)),
                Row(
                  children: List.generate(
                    3,
                    (i) => Icon(
                      Icons.star_rounded,
                      size: 16,
                      color: i < stars
                          ? catColor
                          : catColor.withValues(alpha: 0.2),
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              mission.title,
              style: GoogleFonts.splineSans(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              mission.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.splineSans(
                fontSize: 11,
                color: Colors.grey.shade500,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: catColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                mission.category.toUpperCase(),
                style: GoogleFonts.splineSans(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: catColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
