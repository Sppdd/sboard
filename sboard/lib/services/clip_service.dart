import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/clip.dart';

class ClipService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _clips =>
      _db.collection('clips');

  Stream<List<Clip>> clipsForChild(String childId, {String? category}) {
    Query<Map<String, dynamic>> query =
        _clips.where('childId', isEqualTo: childId);
    if (category != null && category != 'all') {
      query = query.where('category', isEqualTo: category);
    }
    return query
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(Clip.fromFirestore).toList());
  }

  Stream<List<Clip>> favoritesForChild(String childId) {
    return _clips
        .where('childId', isEqualTo: childId)
        .where('isFavorite', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(Clip.fromFirestore).toList());
  }

  Future<Clip> createClip(Clip clip) async {
    final ref = await _clips.add(clip.toFirestore());
    return Clip.fromFirestore(await ref.get());
  }

  Future<void> toggleFavorite(String clipId, bool isFavorite) {
    return _clips.doc(clipId).update({'isFavorite': isFavorite});
  }

  Future<void> updateCategory(String clipId, String category) {
    return _clips.doc(clipId).update({'category': category});
  }

  Future<void> deleteClip(String clipId) {
    return _clips.doc(clipId).delete();
  }
}
