import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/clip.dart';
import '../theme.dart';

class ClipCard extends StatelessWidget {
  final Clip clip;
  final VoidCallback onTap;
  final VoidCallback onFavorite;

  const ClipCard({
    super.key,
    required this.clip,
    required this.onTap,
    required this.onFavorite,
  });

  String _formatDuration(Duration d) {
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  String _relativeDate(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return '${date.month}/${date.day}';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Thumbnail
          AspectRatio(
            aspectRatio: 1,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: const Color(0xFFF1F5F9),
                border: Border.all(
                  color: Colors.transparent,
                  width: 4,
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: clip.thumbnailUrl != null
                        ? Image.network(clip.thumbnailUrl!, fit: BoxFit.cover)
                        : Container(
                            color: SBoardTheme.primaryLight
                                .withValues(alpha: 0.08),
                            child: const Icon(
                              Icons.play_circle_outline,
                              size: 40,
                              color: SBoardTheme.primary,
                            ),
                          ),
                  ),

                  // Duration badge
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _formatDuration(clip.duration),
                        style: GoogleFonts.splineSans(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 6),

          // Title + favorite
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        clip.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.splineSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                      Text(
                        _relativeDate(clip.createdAt),
                        style: GoogleFonts.splineSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF94A3B8),
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: onFavorite,
                  child: Icon(
                    clip.isFavorite ? Icons.favorite : Icons.favorite_border,
                    size: 20,
                    color: clip.isFavorite ? Colors.red : const Color(0xFFCBD5E1),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
