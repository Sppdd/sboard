import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../models/child_profile.dart';
import '../models/clip.dart';
import '../models/mission.dart';
import '../services/gemini_live_service.dart';
import '../services/permissions_service.dart';
import '../services/recording_service.dart';
import '../services/clip_service.dart';
import '../services/storage_service.dart';
import '../theme.dart';
import '../widgets/avatar_panel.dart';
import '../widgets/selfie_panel.dart';
import '../widgets/session_summary_sheet.dart';

class AiMirrorScreen extends StatefulWidget {
  final ChildProfile child;
  final Mission? mission;

  const AiMirrorScreen({super.key, required this.child, this.mission});

  @override
  State<AiMirrorScreen> createState() => _AiMirrorScreenState();
}

class _AiMirrorScreenState extends State<AiMirrorScreen>
    with WidgetsBindingObserver {
  final _gemini = GeminiLiveService();
  final _recorder = RecordingService();
  final _clipService = ClipService();
  final _storageService = StorageService();

  CameraController? _camera;
  bool _sessionActive = false;
  bool _connecting = true;
  bool _isListening = false;
  String? _currentSpeech;
  Duration _elapsed = Duration.zero;
  Timer? _timer;
  String? _sessionId;
  bool _isOffline = false;

  // Mission state
  final Set<String> _completedObjectives = {};
  int _positiveMomentsCount = 0;
  MissionResult? _missionResult;
  bool _summaryShown = false;

  StreamSubscription? _transcriptSub;
  StreamSubscription? _momentSub;
  StreamSubscription? _connectivitySub;
  StreamSubscription? _missionResultSub;
  StreamSubscription? _objectiveHitSub;

  bool get _hasMission => widget.mission != null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _monitorConnectivity();
    _initSession();
  }

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      WakelockPlus.disable();
    } else if (state == AppLifecycleState.resumed && _sessionActive) {
      WakelockPlus.enable();
    }
  }

  // ---------------------------------------------------------------------------
  // Connectivity monitoring
  // ---------------------------------------------------------------------------

  void _monitorConnectivity() {
    _connectivitySub = Connectivity()
        .onConnectivityChanged
        .listen((List<ConnectivityResult> results) {
      final offline = results.isEmpty ||
          results.every((r) => r == ConnectivityResult.none);
      if (mounted && offline != _isOffline) {
        setState(() => _isOffline = offline);
        if (offline && _sessionActive) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Row(
                children: [
                  Icon(Icons.wifi_off, color: Colors.white, size: 18),
                  SizedBox(width: 8),
                  Text('No internet connection'),
                ],
              ),
              backgroundColor: Colors.orange.shade700,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              duration: const Duration(seconds: 4),
            ),
          );
        }
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Session initialisation
  // ---------------------------------------------------------------------------

  Future<void> _initSession() async {
    final granted =
        await PermissionsService.instance.requestWithFallback(context);
    if (!granted) {
      if (mounted) Navigator.pop(context);
      return;
    }

    try {
      _camera = await _recorder.initCamera();
      if (mounted) setState(() {});
    } on PermissionDeniedException {
      if (mounted) Navigator.pop(context);
      return;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Camera error: $e')),
        );
        Navigator.pop(context);
      }
      return;
    }

    await _startSession();
  }

  Future<void> _startSession() async {
    try {
      await _gemini.connect(
        childName: widget.child.name,
        childAge: widget.child.age,
        mission: widget.mission,
      );

      final sessionData = <String, dynamic>{
        'childId': widget.child.id,
        'startTime': Timestamp.now(),
        'clipCount': 0,
        'missionId': widget.mission?.id,
        'missionCompleted': false,
        'score': null,
        'feedback': null,
        'positiveMomentsCount': 0,
        'objectivesHit': <String>[],
      };

      final sessionRef =
          await FirebaseFirestore.instance.collection('sessions').add(
                sessionData,
              );
      _sessionId = sessionRef.id;

      await _recorder.startRecording();
      await WakelockPlus.enable();

      _transcriptSub = _gemini.transcripts.listen((text) {
        if (mounted) setState(() => _currentSpeech = text);
        Future.delayed(const Duration(seconds: 5), () {
          if (mounted && _currentSpeech == text) {
            setState(() => _currentSpeech = null);
          }
        });
      });

      _momentSub = _gemini.positiveMoments.listen((moment) {
        _positiveMomentsCount++;
        _recorder.addBookmark(moment.description);
        _showPositiveToast(moment.description);
      });

      // Mission-specific listeners
      if (_hasMission) {
        _objectiveHitSub = _gemini.objectivesHit.listen((objective) {
          if (mounted) {
            setState(() => _completedObjectives.add(objective));
          }
        });

        _missionResultSub = _gemini.missionResults.listen((result) {
          _missionResult = result;
          _showMissionSummary(result);
        });
      }

      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _elapsed += const Duration(seconds: 1));
      });

      if (mounted) {
        setState(() {
          _sessionActive = true;
          _connecting = false;
        });
      }

      // Auto-start the mic so the child can talk to the AI immediately.
      await _gemini.startMic();
      if (mounted) setState(() => _isListening = _gemini.micActive);
    } catch (e) {
      await WakelockPlus.disable();
      if (mounted) {
        setState(() => _connecting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not start session: $e'),
            duration: const Duration(seconds: 5),
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  void _showPositiveToast(String description) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.star, color: Colors.amber, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text('Great! $description')),
          ],
        ),
        backgroundColor: SBoardTheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Mission completion
  // ---------------------------------------------------------------------------

  Future<void> _showMissionSummary(MissionResult result) async {
    if (_summaryShown || !mounted) return;
    _summaryShown = true;

    final action = await showModalBottomSheet<SessionSummaryAction>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (_) => SessionSummarySheet(
        mission: widget.mission!,
        result: result,
        elapsed: _elapsed,
        completedObjectives: _completedObjectives,
        positiveMomentsCount: _positiveMomentsCount,
      ),
    );

    if (action == SessionSummaryAction.retry) {
      await _finishSession(saveClip: true);
      if (mounted) {
        // Re-enter the same screen with the same mission
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => AiMirrorScreen(
              child: widget.child,
              mission: widget.mission,
            ),
          ),
        );
      }
    } else {
      await _finishSession(saveClip: true);
      if (mounted) Navigator.pop(context);
    }
  }

  // ---------------------------------------------------------------------------
  // Clip saving
  // ---------------------------------------------------------------------------

  Future<void> _saveClipManually() async {
    if (!_sessionActive) return;

    final clipFile = await _recorder.saveManualClip();
    if (clipFile == null) return;

    await _uploadClip(clipFile, 'Saved Moment');
  }

  Future<void> _uploadClip(File file, String title) async {
    if (_sessionId == null) return;

    final clipId = DateTime.now().millisecondsSinceEpoch.toString();

    try {
      final url = await _storageService.uploadClip(
        childId: widget.child.id,
        sessionId: _sessionId!,
        clipId: clipId,
        file: file,
      );

      await _clipService.createClip(Clip(
        id: '',
        sessionId: _sessionId!,
        childId: widget.child.id,
        storageUrl: url,
        duration: _elapsed,
        title: title,
        createdAt: DateTime.now(),
        missionId: widget.mission?.id,
      ));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Clip saved to Memories!'),
            backgroundColor: Colors.green.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save clip: $e')),
        );
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Mic toggle
  // ---------------------------------------------------------------------------

  Future<void> _toggleMic() async {
    if (_gemini.micActive) {
      await _gemini.stopMic();
    } else {
      await _gemini.startMic();
    }
    setState(() => _isListening = _gemini.micActive);
  }

  // ---------------------------------------------------------------------------
  // End session
  // ---------------------------------------------------------------------------

  Future<void> _endSession() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('End Session?'),
        content: const Text('Would you like to end this chat session?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Continue'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('End'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await _finishSession(saveClip: true);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _finishSession({bool saveClip = false}) async {
    _timer?.cancel();
    _transcriptSub?.cancel();
    _momentSub?.cancel();
    _missionResultSub?.cancel();
    _objectiveHitSub?.cancel();

    final file = await _recorder.stopRecording();
    await _gemini.disconnect();
    if (mounted) setState(() => _isListening = false);

    await WakelockPlus.disable();

    // Update session document with final data
    if (_sessionId != null) {
      final updateData = <String, dynamic>{
        'endTime': Timestamp.now(),
        'positiveMomentsCount': _positiveMomentsCount,
        'objectivesHit': _completedObjectives.toList(),
      };

      if (_missionResult != null) {
        updateData['missionCompleted'] = true;
        updateData['score'] = _missionResult!.score;
        updateData['feedback'] = _missionResult!.feedback;
      }

      await FirebaseFirestore.instance
          .collection('sessions')
          .doc(_sessionId)
          .update(updateData);
    }

    if (mounted) setState(() => _sessionActive = false);

    if (saveClip && file != null && _elapsed.inSeconds > 5) {
      await _uploadClip(file, _hasMission ? widget.mission!.title : 'Full Session');
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _transcriptSub?.cancel();
    _momentSub?.cancel();
    _missionResultSub?.cancel();
    _objectiveHitSub?.cancel();
    _connectivitySub?.cancel();
    _gemini.dispose();
    _recorder.dispose();
    WakelockPlus.disable();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SBoardTheme.backgroundLight,
      body: SafeArea(
        child: _connecting
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator.adaptive(),
                    const SizedBox(height: 20),
                    Text(
                      'Setting up AI Mirror...',
                      style: GoogleFonts.splineSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              )
            : Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              // Offline banner
              if (_isOffline)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade700,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.wifi_off, color: Colors.white, size: 16),
                      SizedBox(width: 8),
                      Text(
                        'No internet — session may be interrupted',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ],
                  ),
                ),

              // AI Avatar panel (top half)
              Expanded(
                child: AvatarPanel(
                  avatarAsset: widget.child.avatarAsset,
                  speechText: _currentSpeech,
                  elapsed: _elapsed,
                  onEndSession: _endSession,
                  mission: widget.mission,
                  completedObjectives: _completedObjectives,
                ),
              ),

              // Connector bar
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Container(
                  width: 80,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                ),
              ),

              // Selfie camera panel (bottom half)
              Expanded(
                child: SelfiePanel(
                  cameraController: _camera,
                  isListening: _isListening,
                  onMicTap: _toggleMic,
                  onFlipCamera: () {},
                  onSaveClip: _saveClipManually,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

