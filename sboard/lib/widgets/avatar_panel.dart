import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/mission.dart';
import '../theme.dart';
import 'mission_hud.dart';

class AvatarPanel extends StatelessWidget {
  final String avatarAsset;
  final String? speechText;
  final Duration elapsed;
  final VoidCallback onEndSession;

  /// When non-null the panel switches to mission mode —
  /// shows persona name, mission emoji, and the objectives HUD.
  final Mission? mission;
  final Set<String> completedObjectives;

  const AvatarPanel({
    super.key,
    required this.avatarAsset,
    this.speechText,
    required this.elapsed,
    required this.onEndSession,
    this.mission,
    this.completedObjectives = const {},
  });

  static const _avatarEmojis = {
    'fox': '🦊',
    'cat': '🐱',
    'dog': '🐶',
    'rabbit': '🐰',
    'bear': '🐻',
    'owl': '🦉',
  };

  static const _avatarColors = {
    'fox': Color(0xFFFF6B35),
    'cat': Color(0xFF9B59B6),
    'dog': Color(0xFF3498DB),
    'rabbit': Color(0xFFE91E63),
    'bear': Color(0xFF795548),
    'owl': Color(0xFF607D8B),
  };

  String _formatDuration(Duration d) {
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final isMission = mission != null;
    final emoji = isMission
        ? mission!.emoji
        : (_avatarEmojis[avatarAsset] ?? '🦊');
    final bgColor = _avatarColors[avatarAsset] ?? const Color(0xFFFF6B35);
    final tagLabel = isMission ? mission!.aiPersona : 'AI MIRROR';

    return ClipRRect(
      borderRadius: BorderRadius.circular(40),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              bgColor.withValues(alpha: 0.8),
              bgColor.withValues(alpha: 0.95),
            ],
          ),
        ),
        child: Stack(
          children: [
            // Avatar
            Center(
              child: Text(emoji, style: const TextStyle(fontSize: 120)),
            ),

            // Persona / mode tag
            Positioned(
              top: 20,
              left: 20,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 160),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: SBoardTheme.primary.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Text(
                  tagLabel.toUpperCase(),
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.splineSans(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ),

            // Timer
            Positioned(
              top: 20,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _formatDuration(elapsed),
                        style: GoogleFonts.splineSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // End session button
            Positioned(
              top: 16,
              right: 16,
              child: GestureDetector(
                onTap: onEndSession,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.red.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.call_end,
                    color: Colors.red.shade600,
                    size: 22,
                  ),
                ),
              ),
            ),

            // Mission objectives HUD (above the speech bubble)
            if (isMission)
              Positioned(
                bottom: speechText != null && speechText!.isNotEmpty ? 90 : 20,
                left: 16,
                right: 16,
                child: MissionHud(
                  mission: mission!,
                  completedObjectives: completedObjectives,
                ),
              ),

            // Speech bubble
            if (speechText != null && speechText!.isNotEmpty)
              Positioned(
                bottom: 20,
                left: 20,
                right: 20,
                child: Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 320),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Text(
                      '"${speechText!}"',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.splineSans(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1E293B),
                        height: 1.3,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
