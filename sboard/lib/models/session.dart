import 'package:cloud_firestore/cloud_firestore.dart';

class ChatSession {
  final String id;
  final String childId;
  final DateTime startTime;
  final DateTime? endTime;
  final int clipCount;

  // Mission-related fields
  final String? missionId;
  final bool missionCompleted;
  final int? score;
  final String? feedback;
  final int positiveMomentsCount;
  final List<String> objectivesHit;

  ChatSession({
    required this.id,
    required this.childId,
    required this.startTime,
    this.endTime,
    this.clipCount = 0,
    this.missionId,
    this.missionCompleted = false,
    this.score,
    this.feedback,
    this.positiveMomentsCount = 0,
    this.objectivesHit = const [],
  });

  Duration get duration =>
      (endTime ?? DateTime.now()).difference(startTime);

  bool get isFreeTalk => missionId == null;

  factory ChatSession.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return ChatSession(
      id: doc.id,
      childId: data['childId'] as String,
      startTime: (data['startTime'] as Timestamp).toDate(),
      endTime: data['endTime'] != null
          ? (data['endTime'] as Timestamp).toDate()
          : null,
      clipCount: data['clipCount'] as int? ?? 0,
      missionId: data['missionId'] as String?,
      missionCompleted: data['missionCompleted'] as bool? ?? false,
      score: data['score'] as int?,
      feedback: data['feedback'] as String?,
      positiveMomentsCount: data['positiveMomentsCount'] as int? ?? 0,
      objectivesHit: (data['objectivesHit'] as List<dynamic>?)
              ?.cast<String>() ??
          const [],
    );
  }

  Map<String, dynamic> toFirestore() => {
    'childId': childId,
    'startTime': Timestamp.fromDate(startTime),
    'endTime': endTime != null ? Timestamp.fromDate(endTime!) : null,
    'clipCount': clipCount,
    'missionId': missionId,
    'missionCompleted': missionCompleted,
    'score': score,
    'feedback': feedback,
    'positiveMomentsCount': positiveMomentsCount,
    'objectivesHit': objectivesHit,
  };
}
