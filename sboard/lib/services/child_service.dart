import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/child_profile.dart';

class ChildService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _children =>
      _db.collection('children');

  Stream<List<ChildProfile>> childrenForParent(String parentUid) {
    return _children
        .where('parentUid', isEqualTo: parentUid)
        .orderBy('createdAt')
        .snapshots()
        .map((snap) => snap.docs.map(ChildProfile.fromFirestore).toList());
  }

  Future<ChildProfile> addChild(ChildProfile child) async {
    final ref = await _children.add(child.toFirestore());
    return ChildProfile.fromFirestore(await ref.get());
  }

  Future<void> updateChild(ChildProfile child) {
    return _children.doc(child.id).update(child.toFirestore());
  }

  Future<void> deleteChild(String childId) {
    return _children.doc(childId).delete();
  }
}
