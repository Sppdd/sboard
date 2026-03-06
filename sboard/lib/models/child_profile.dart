import 'package:cloud_firestore/cloud_firestore.dart';

class ChildProfile {
  final String id;
  final String name;
  final int age;
  final String avatarAsset;
  final String parentUid;
  final DateTime createdAt;

  ChildProfile({
    required this.id,
    required this.name,
    required this.age,
    required this.avatarAsset,
    required this.parentUid,
    required this.createdAt,
  });

  factory ChildProfile.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return ChildProfile(
      id: doc.id,
      name: data['name'] as String,
      age: data['age'] as int,
      avatarAsset: data['avatarAsset'] as String? ?? 'fox',
      parentUid: data['parentUid'] as String,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'name': name,
    'age': age,
    'avatarAsset': avatarAsset,
    'parentUid': parentUid,
    'createdAt': Timestamp.fromDate(createdAt),
  };

  ChildProfile copyWith({
    String? name,
    int? age,
    String? avatarAsset,
  }) {
    return ChildProfile(
      id: id,
      name: name ?? this.name,
      age: age ?? this.age,
      avatarAsset: avatarAsset ?? this.avatarAsset,
      parentUid: parentUid,
      createdAt: createdAt,
    );
  }
}
