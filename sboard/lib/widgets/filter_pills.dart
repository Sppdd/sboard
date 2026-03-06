import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme.dart';

class FilterPills extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;

  const FilterPills({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  static const _filters = [
    ('all', 'All', null),
    ('missions', 'Missions', Icons.flag_outlined),
    ('free_talk', 'Free Talk', Icons.chat_bubble_outline),
    ('favorites', 'Favorites', Icons.favorite),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _filters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final (id, label, icon) = _filters[i];
          final active = selected == id;
          return GestureDetector(
            onTap: () => onChanged(id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: active ? SBoardTheme.primary : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(9999),
                boxShadow: active
                    ? [
                        BoxShadow(
                          color: SBoardTheme.primary.withValues(alpha: 0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                children: [
                  if (icon != null) ...[
                    Icon(
                      icon,
                      size: 18,
                      color: active
                          ? Colors.white
                          : id == 'favorites'
                              ? Colors.red
                              : const Color(0xFF64748B),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    label,
                    style: GoogleFonts.splineSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: active ? Colors.white : const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
