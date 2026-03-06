import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:video_player/video_player.dart';

import '../models/clip.dart';
import '../models/mission.dart';
import '../models/session.dart';
import '../services/clip_service.dart';
import '../theme.dart';
import '../widgets/clip_card.dart';
import '../widgets/clip_hero.dart';
import '../widgets/filter_pills.dart';
import '../widgets/share_parents_banner.dart';

class MemoriesScreen extends StatefulWidget {
  final String childId;

  const MemoriesScreen({super.key, required this.childId});

  @override
  State<MemoriesScreen> createState() => _MemoriesScreenState();
}

class _MemoriesScreenState extends State<MemoriesScreen> {
  final _clipService = ClipService();
  String _filter = 'all';

  Stream<List<Clip>> get _clipsStream {
    if (_filter == 'favorites') {
      return _clipService.favoritesForChild(widget.childId);
    }
    return _clipService.clipsForChild(
      widget.childId,
      category: _filter == 'all' ? null : _filter,
    );
  }

  Stream<List<ChatSession>> get _sessionsStream {
    Query<Map<String, dynamic>> query = FirebaseFirestore.instance
        .collection('sessions')
        .where('childId', isEqualTo: widget.childId)
        .orderBy('startTime', descending: true);

    if (_filter == 'missions') {
      query = FirebaseFirestore.instance
          .collection('sessions')
          .where('childId', isEqualTo: widget.childId)
          .where('missionId', isNull: false)
          .orderBy('startTime', descending: true);
    } else if (_filter == 'free_talk') {
      query = FirebaseFirestore.instance
          .collection('sessions')
          .where('childId', isEqualTo: widget.childId)
          .where('missionId', isNull: true)
          .orderBy('startTime', descending: true);
    }

    return query.snapshots().map(
      (snap) => snap.docs.map(ChatSession.fromFirestore).toList(),
    );
  }

  void _playClip(Clip clip) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => _ClipPlayerScreen(clip: clip)),
    );
  }

  void _toggleFavorite(Clip clip) {
    _clipService.toggleFavorite(clip.id, !clip.isFavorite);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  children: [
                    const Spacer(),
                    Text(
                      'My Memories',
                      style: GoogleFonts.splineSans(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1E293B),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: SBoardTheme.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.settings,
                        color: SBoardTheme.primary,
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Progress summary header
            SliverToBoxAdapter(
              child: _ProgressHeader(childId: widget.childId),
            ),

            // Filter pills
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 16),
                child: FilterPills(
                  selected: _filter,
                  onChanged: (f) => setState(() => _filter = f),
                ),
              ),
            ),

            // Session history
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(
                  'RECENT SESSIONS',
                  style: GoogleFonts.splineSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: Colors.grey.shade400,
                  ),
                ),
              ),
            ),

            StreamBuilder<List<ChatSession>>(
              stream: _sessionsStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(
                          child: CircularProgressIndicator.adaptive()),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  debugPrint('[Memories] Sessions error: ${snapshot.error}');
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 16),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.error_outline,
                                size: 32, color: Colors.orange.shade400),
                            const SizedBox(height: 8),
                            Text(
                              'Could not load sessions',
                              style: GoogleFonts.splineSans(
                                fontSize: 14,
                                color: Colors.grey.shade500,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: () => setState(() {}),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                final sessions = snapshot.data ?? [];

                if (sessions.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 16),
                      child: Center(
                        child: Text(
                          'No sessions yet — start a chat!',
                          style: GoogleFonts.splineSans(
                            fontSize: 14,
                            color: Colors.grey.shade400,
                          ),
                        ),
                      ),
                    ),
                  );
                }

                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 4),
                      child: _SessionCard(session: sessions[i]),
                    ),
                    childCount: sessions.length.clamp(0, 10),
                  ),
                );
              },
            ),

            // Clips section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Text(
                  'VIDEO CLIPS',
                  style: GoogleFonts.splineSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: Colors.grey.shade400,
                  ),
                ),
              ),
            ),

            StreamBuilder<List<Clip>>(
              stream: _clipsStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator.adaptive()),
                  );
                }

                if (snapshot.hasError) {
                  debugPrint('[Memories] Clips error: ${snapshot.error}');
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 32),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.error_outline,
                                size: 32, color: Colors.orange.shade400),
                            const SizedBox(height: 8),
                            Text(
                              'Could not load clips',
                              style: GoogleFonts.splineSans(
                                fontSize: 14,
                                color: Colors.grey.shade500,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: () => setState(() {}),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                final clips = snapshot.data ?? [];

                if (clips.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 32),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.movie_outlined,
                              size: 48,
                              color: Colors.grey.shade300,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No clips yet',
                              style: GoogleFonts.splineSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                return SliverList(
                  delegate: SliverChildListDelegate([
                    ClipHero(
                      clip: clips.first,
                      onPlay: () => _playClip(clips.first),
                      onFavorite: () => _toggleFavorite(clips.first),
                    ),
                    const SizedBox(height: 20),
                    if (clips.length > 1)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: 0.72,
                          ),
                          itemCount: clips.length - 1,
                          itemBuilder: (_, i) {
                            final clip = clips[i + 1];
                            return ClipCard(
                              clip: clip,
                              onTap: () => _playClip(clip),
                              onFavorite: () => _toggleFavorite(clip),
                            );
                          },
                        ),
                      ),
                    const SizedBox(height: 24),
                    ShareParentsBanner(onAskParents: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Sharing coming soon!')),
                      );
                    }),
                    const SizedBox(height: 100),
                  ]),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Progress summary header
// ---------------------------------------------------------------------------

class _ProgressHeader extends StatelessWidget {
  final String childId;

  const _ProgressHeader({required this.childId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('sessions')
          .where('childId', isEqualTo: childId)
          .snapshots(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) return const SizedBox.shrink();

        var totalSessions = docs.length;
        var missionsCompleted = 0;
        var totalPositiveMoments = 0;
        final sessionDates = <String>{};

        for (final doc in docs) {
          final data = doc.data()! as Map<String, dynamic>;
          if (data['missionCompleted'] == true) missionsCompleted++;
          totalPositiveMoments +=
              (data['positiveMomentsCount'] as int?) ?? 0;
          final startTime = data['startTime'] as Timestamp?;
          if (startTime != null) {
            final d = startTime.toDate();
            sessionDates.add('${d.year}-${d.month}-${d.day}');
          }
        }

        // Streak: count consecutive days ending today
        var streak = 0;
        var checkDate = DateTime.now();
        while (true) {
          final key =
              '${checkDate.year}-${checkDate.month}-${checkDate.day}';
          if (sessionDates.contains(key)) {
            streak++;
            checkDate = checkDate.subtract(const Duration(days: 1));
          } else {
            break;
          }
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
          child: Row(
            children: [
              _ProgressStat(
                icon: Icons.chat_outlined,
                value: '$totalSessions',
                label: 'Sessions',
              ),
              const SizedBox(width: 8),
              _ProgressStat(
                icon: Icons.flag_outlined,
                value: '$missionsCompleted',
                label: 'Missions',
              ),
              const SizedBox(width: 8),
              _ProgressStat(
                icon: Icons.star_outline,
                value: '$totalPositiveMoments',
                label: 'Moments',
              ),
              const SizedBox(width: 8),
              _ProgressStat(
                icon: Icons.local_fire_department_outlined,
                value: '$streak',
                label: 'Streak',
                highlight: streak > 0,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProgressStat extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final bool highlight;

  const _ProgressStat({
    required this.icon,
    required this.value,
    required this.label,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: highlight
              ? Colors.orange.withValues(alpha: 0.08)
              : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(14),
          border: highlight
              ? Border.all(color: Colors.orange.withValues(alpha: 0.3))
              : null,
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 18,
              color: highlight ? Colors.orange : SBoardTheme.primary,
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: GoogleFonts.splineSans(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1E293B),
              ),
            ),
            Text(
              label,
              style: GoogleFonts.splineSans(
                fontSize: 10,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Session card
// ---------------------------------------------------------------------------

class _SessionCard extends StatelessWidget {
  final ChatSession session;

  const _SessionCard({required this.session});

  String _formatDuration(Duration d) {
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  String _relativeDate(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${date.month}/${date.day}';
  }

  @override
  Widget build(BuildContext context) {
    final mission =
        session.missionId != null ? Mission.byId(session.missionId!) : null;
    final isMission = mission != null;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isMission
                  ? SBoardTheme.primary.withValues(alpha: 0.1)
                  : Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: isMission
                  ? Text(mission.emoji, style: const TextStyle(fontSize: 22))
                  : const Icon(Icons.chat_bubble_outline,
                      size: 20, color: Color(0xFF94A3B8)),
            ),
          ),
          const SizedBox(width: 12),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isMission ? mission.title : 'Free Talk',
                  style: GoogleFonts.splineSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      _relativeDate(session.startTime),
                      style: GoogleFonts.splineSans(
                        fontSize: 11,
                        color: Colors.grey.shade500,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(Icons.timer_outlined,
                        size: 12, color: Colors.grey.shade400),
                    const SizedBox(width: 2),
                    Text(
                      _formatDuration(session.duration),
                      style: GoogleFonts.splineSans(
                        fontSize: 11,
                        color: Colors.grey.shade500,
                      ),
                    ),
                    if (session.positiveMomentsCount > 0) ...[
                      const SizedBox(width: 8),
                      Icon(Icons.star_rounded,
                          size: 12, color: Colors.amber.shade600),
                      const SizedBox(width: 2),
                      Text(
                        '${session.positiveMomentsCount}',
                        style: GoogleFonts.splineSans(
                          fontSize: 11,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),

          // Score stars (for completed missions)
          if (isMission && session.score != null)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(
                3,
                (i) => Icon(
                  Icons.star_rounded,
                  size: 18,
                  color: i < session.score!
                      ? Colors.amber
                      : Colors.grey.shade300,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Clip player
// ---------------------------------------------------------------------------

class _ClipPlayerScreen extends StatefulWidget {
  final Clip clip;
  const _ClipPlayerScreen({required this.clip});

  @override
  State<_ClipPlayerScreen> createState() => _ClipPlayerScreenState();
}

class _ClipPlayerScreenState extends State<_ClipPlayerScreen> {
  late VideoPlayerController _controller;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(
      Uri.parse(widget.clip.storageUrl),
    )..initialize().then((_) {
        setState(() => _initialized = true);
        _controller.play();
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(widget.clip.title),
      ),
      body: Center(
        child: _initialized
            ? AspectRatio(
                aspectRatio: _controller.value.aspectRatio,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    VideoPlayer(_controller),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _controller.value.isPlaying
                              ? _controller.pause()
                              : _controller.play();
                        });
                      },
                      child: AnimatedOpacity(
                        opacity: _controller.value.isPlaying ? 0 : 1,
                        duration: const Duration(milliseconds: 200),
                        child: const Icon(
                          Icons.play_circle_fill,
                          size: 64,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : const CircularProgressIndicator.adaptive(),
      ),
    );
  }
}
