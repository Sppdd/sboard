import 'dart:async';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart';
import 'package:record/record.dart';

import '../models/mission.dart';

class PositiveMoment {
  final String description;
  final DateTime timestamp;

  PositiveMoment({required this.description, required this.timestamp});
}

class MissionResult {
  final int score;
  final String feedback;
  final DateTime timestamp;

  MissionResult({
    required this.score,
    required this.feedback,
    required this.timestamp,
  });
}

class GeminiLiveService {
  LiveSession? _session;
  final _recorder = AudioRecorder();

  final _momentController = StreamController<PositiveMoment>.broadcast();
  final _transcriptController = StreamController<String>.broadcast();
  final _audioOutputController = StreamController<Uint8List>.broadcast();
  final _missionResultController = StreamController<MissionResult>.broadcast();
  final _objectiveHitController = StreamController<String>.broadcast();

  bool _connected = false;
  bool _micActive = false;

  Stream<PositiveMoment> get positiveMoments => _momentController.stream;
  Stream<String> get transcripts => _transcriptController.stream;
  Stream<Uint8List> get audioOutput => _audioOutputController.stream;
  Stream<MissionResult> get missionResults => _missionResultController.stream;
  Stream<String> get objectivesHit => _objectiveHitController.stream;

  bool get isConnected => _connected;
  bool get micActive => _micActive;

  // ---------------------------------------------------------------------------
  // Connect — supports both free-talk and mission modes
  // ---------------------------------------------------------------------------

  Future<void> connect({
    String? childName,
    int? childAge,
    Mission? mission,
  }) async {
    final systemPrompt = mission != null
        ? _buildMissionPrompt(
            mission: mission,
            childName: childName,
            childAge: childAge,
          )
        : _buildFreeTalkPrompt(childName: childName);

    final liveModel = FirebaseAI.googleAI().liveGenerativeModel(
      model: 'gemini-live-2.5-flash-preview',
      liveGenerationConfig: LiveGenerationConfig(
        responseModalities: [ResponseModalities.audio, ResponseModalities.text],
        speechConfig: SpeechConfig(voiceName: 'Aoede'),
        outputAudioTranscription: AudioTranscriptionConfig(),
      ),
      systemInstruction: Content.system(systemPrompt),
    );

    _session = await liveModel.connect();
    _connected = true;

    _listenForResponses();
  }

  // ---------------------------------------------------------------------------
  // Prompt builders — Immergo-inspired 3-part structure
  // ---------------------------------------------------------------------------

  String _buildFreeTalkPrompt({String? childName}) {
    return '''
You are a warm, encouraging AI friend called "Mirror" talking to ${childName ?? 'a child'}.
You are part of a video self-modeling therapy session.
Your job is to have a natural, fun conversation and encourage the child to speak, express themselves, and practice communication.

Guidelines:
- Keep responses SHORT (1-2 sentences max)
- Be enthusiastic, warm, and age-appropriate
- Ask fun follow-up questions to keep the child talking
- Celebrate every attempt at speaking
- When the child says a word clearly, uses a new word, completes a sentence, shows excitement, or demonstrates good communication, include the marker [POSITIVE_MOMENT: brief description] at the end of your text response
- Never mention the marker to the child
- If the child is quiet, gently encourage them with simple prompts
''';
  }

  String _buildMissionPrompt({
    required Mission mission,
    String? childName,
    int? childAge,
  }) {
    final name = childName ?? 'the child';
    final age = childAge ?? 6;
    final objectivesList =
        mission.objectives.map((o) => '  - $o').join('\n');

    return '''
=== SECTION 1 — ROLEPLAY INSTRUCTION ===
You are a "${mission.aiPersona}".
Scenario: ${mission.situation}
The child's name is $name and they are $age years old.
Your conversation is about: ${mission.description}

Stay in character as the ${mission.aiPersona} throughout the conversation.
Start the conversation naturally — greet $name and set the scene in one short sentence.

=== SECTION 2 — INTERACTION GUIDELINES ===
- Keep EVERY response SHORT: 1–2 sentences maximum.
- Be proactive: ask questions, prompt $name, and guide the conversation forward. Do NOT just wait passively.
- Use simple vocabulary appropriate for a $age-year-old child.
- Be warm, patient, and encouraging at all times.
- If $name is quiet for a while, gently re-engage with a simple prompt or question.
- Celebrate every communication attempt enthusiastically.
- Guide the conversation toward these objectives:
$objectivesList
- When $name makes progress (says a new word, completes a sentence, expresses themselves, or shows effort), include the marker [POSITIVE_MOMENT: brief description] at the end of your text response.
- When $name achieves one of the objectives listed above, include [OBJECTIVE_HIT: the objective they achieved] at the end of your text response.
- Never read aloud or mention ANY markers to the child. They are for the app only.

=== SECTION 3 — MISSION COMPLETION ===
When $name has made a genuine attempt at ALL (or most) of the objectives, include the following marker at the end of your text response:
[MISSION_COMPLETE: <score> | <brief encouraging feedback>]

Scoring:
  1 = Attempted — $name tried but needed lots of help
  2 = Good effort — $name achieved some objectives with a little guidance
  3 = Excellent — $name achieved the objectives confidently

The feedback should be 1–2 sentences of warm, specific encouragement about what $name did well.
Do NOT end the conversation yourself after sending the marker — the app will handle it.
''';
  }

  // ---------------------------------------------------------------------------
  // Microphone streaming
  // ---------------------------------------------------------------------------

  Future<void> startMic() async {
    if (_micActive || _session == null) return;

    final hasPermission = await _recorder.hasPermission();
    if (!hasPermission) return;

    final stream = await _recorder.startStream(
      const RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: 16000,
        numChannels: 1,
      ),
    );

    _micActive = true;

    stream.listen(
      (data) {
        if (_connected && _session != null) {
          _session!.sendAudioRealtime(
            InlineDataPart('audio/pcm;rate=16000', data),
          );
        }
      },
      onDone: () => _micActive = false,
      cancelOnError: true,
    );
  }

  Future<void> stopMic() async {
    if (!_micActive) return;
    await _recorder.stop();
    _micActive = false;
  }

  // ---------------------------------------------------------------------------
  // Video frame (optional — send camera frames for visual context)
  // ---------------------------------------------------------------------------

  Future<void> sendVideoFrame(Uint8List jpegFrame) async {
    if (_session == null || !_connected) return;
    await _session!.sendVideoRealtime(InlineDataPart('image/jpeg', jpegFrame));
  }

  // ---------------------------------------------------------------------------
  // Receive loop
  // ---------------------------------------------------------------------------

  void _listenForResponses() async {
    try {
      while (_connected && _session != null) {
        await for (final response in _session!.receive()) {
          final msg = response.message;

          if (msg is LiveServerContent) {
            final parts = msg.modelTurn?.parts ?? [];
            for (final part in parts) {
              if (part is TextPart) {
                _processText(part.text);
              } else if (part is InlineDataPart &&
                  part.mimeType.startsWith('audio/')) {
                _audioOutputController.add(part.bytes);
              }
            }

            final transcription = msg.outputTranscription?.text;
            if (transcription != null && transcription.isNotEmpty) {
              _processText(transcription);
            }
          }
        }
      }
    } catch (e) {
      if (_connected) {
        debugPrint('[Gemini] Receive error: $e');
        _transcriptController.addError(e);
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Text processing — detect all markers
  // ---------------------------------------------------------------------------

  static final _momentRegex = RegExp(r'\[POSITIVE_MOMENT:\s*(.+?)\]');
  static final _missionCompleteRegex =
      RegExp(r'\[MISSION_COMPLETE:\s*(\d)\s*\|\s*(.+?)\]');
  static final _objectiveHitRegex = RegExp(r'\[OBJECTIVE_HIT:\s*(.+?)\]');

  void _processText(String text) {
    // Detect positive moments
    for (final match in _momentRegex.allMatches(text)) {
      _momentController.add(PositiveMoment(
        description: match.group(1)!.trim(),
        timestamp: DateTime.now(),
      ));
    }

    // Detect mission completion
    final missionMatch = _missionCompleteRegex.firstMatch(text);
    if (missionMatch != null) {
      final score = int.tryParse(missionMatch.group(1)!) ?? 2;
      final feedback = missionMatch.group(2)!.trim();
      _missionResultController.add(MissionResult(
        score: score.clamp(1, 3),
        feedback: feedback,
        timestamp: DateTime.now(),
      ));
    }

    // Detect objective hits
    for (final match in _objectiveHitRegex.allMatches(text)) {
      _objectiveHitController.add(match.group(1)!.trim());
    }

    // Clean all markers from visible text
    var cleanText = text
        .replaceAll(_momentRegex, '')
        .replaceAll(_missionCompleteRegex, '')
        .replaceAll(_objectiveHitRegex, '')
        .trim();

    if (cleanText.isNotEmpty) {
      _transcriptController.add(cleanText);
    }
  }

  // ---------------------------------------------------------------------------
  // Disconnect
  // ---------------------------------------------------------------------------

  Future<void> disconnect() async {
    _connected = false;
    await stopMic();
    await _session?.close();
    _session = null;
  }

  void dispose() {
    disconnect();
    _recorder.dispose();
    _momentController.close();
    _transcriptController.close();
    _audioOutputController.close();
    _missionResultController.close();
    _objectiveHitController.close();
  }
}
