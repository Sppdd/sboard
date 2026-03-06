import 'package:cloud_firestore/cloud_firestore.dart';

class Clip {
  final String id;
  final String sessionId;
  final String childId;
  final String storageUrl;
  final String? thumbnailUrl;
  final Duration duration;
  final String title;
  final String category;
  final bool isFavorite;
  final DateTime createdAt;
  final String? missionId;

  Clip({
    required this.id,
    required this.sessionId,
    required this.childId,
    required this.storageUrl,
    this.thumbnailUrl,
    required this.duration,
    required this.title,
    this.category = 'all',
    this.isFavorite = false,
    required this.createdAt,
    this.missionId,
  });

  factory Clip.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return Clip(
      id: doc.id,
      sessionId: data['sessionId'] as String,
      childId: data['childId'] as String,
      storageUrl: data['storageUrl'] as String,
      thumbnailUrl: data['thumbnailUrl'] as String?,
      duration: Duration(milliseconds: data['durationMs'] as int),
      title: data['title'] as String,
      category: data['category'] as String? ?? 'all',
      isFavorite: data['isFavorite'] as bool? ?? false,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      missionId: data['missionId'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'sessionId': sessionId,
    'childId': childId,
    'storageUrl': storageUrl,
    'thumbnailUrl': thumbnailUrl,
    'durationMs': duration.inMilliseconds,
    'title': title,
    'category': category,
    'isFavorite': isFavorite,
    'createdAt': Timestamp.fromDate(createdAt),
    'missionId': missionId,
  };

  Clip copyWith({bool? isFavorite, String? category, String? title, String? missionId}) {
    return Clip(
      id: id,
      sessionId: sessionId,
      childId: childId,
      storageUrl: storageUrl,
      thumbnailUrl: thumbnailUrl,
      duration: duration,
      title: title ?? this.title,
      category: category ?? this.category,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt,
      missionId: missionId ?? this.missionId,
    );
  }
}
