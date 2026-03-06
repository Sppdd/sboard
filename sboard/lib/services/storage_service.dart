import 'dart:io';
import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:path/path.dart' as p;

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadClip({
    required String childId,
    required String sessionId,
    required String clipId,
    required File file,
  }) async {
    final ext = p.extension(file.path);
    final ref = _storage.ref('clips/$childId/$sessionId/$clipId$ext');
    await ref.putFile(file, SettableMetadata(contentType: 'video/mp4'));
    return ref.getDownloadURL();
  }

  Future<String> uploadThumbnail({
    required String childId,
    required String clipId,
    required Uint8List data,
  }) async {
    final ref = _storage.ref('thumbnails/$childId/$clipId.jpg');
    await ref.putData(data, SettableMetadata(contentType: 'image/jpeg'));
    return ref.getDownloadURL();
  }

  Future<void> deleteClipFiles({
    required String childId,
    required String sessionId,
    required String clipId,
  }) async {
    try {
      await _storage.ref('clips/$childId/$sessionId/$clipId.mp4').delete();
    } catch (_) {}
    try {
      await _storage.ref('thumbnails/$childId/$clipId.jpg').delete();
    } catch (_) {}
  }
}
