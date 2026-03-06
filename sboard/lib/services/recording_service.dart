import 'dart:io';

import 'package:camera/camera.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import 'permissions_service.dart';

class ClipTimestamp {
  final Duration offset;
  final String description;

  ClipTimestamp({required this.offset, required this.description});
}

class RecordingService {
  CameraController? _controller;
  final List<ClipTimestamp> _bookmarks = [];
  DateTime? _recordingStart;
  bool _isRecording = false;

  List<ClipTimestamp> get bookmarks => List.unmodifiable(_bookmarks);
  bool get isRecording => _isRecording;

  /// Initialises the front camera. Throws [PermissionDeniedException] if
  /// camera/mic permissions are not granted.
  Future<CameraController> initCamera() async {
    final granted =
        await PermissionsService.instance.hasCameraAndMicPermissions();
    if (!granted) {
      throw PermissionDeniedException(
        'Camera and microphone permissions are required.',
      );
    }

    final cameras = await availableCameras();
    final front = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );

    _controller = CameraController(
      front,
      ResolutionPreset.medium,
      enableAudio: true,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );
    await _controller!.initialize();
    return _controller!;
  }

  CameraController? get controller => _controller;

  Future<void> startRecording() async {
    if (_controller == null || _isRecording) return;
    await _controller!.startVideoRecording();
    _recordingStart = DateTime.now();
    _bookmarks.clear();
    _isRecording = true;
  }

  void addBookmark(String description) {
    if (!_isRecording || _recordingStart == null) return;
    _bookmarks.add(ClipTimestamp(
      offset: DateTime.now().difference(_recordingStart!),
      description: description,
    ));
  }

  Future<File?> stopRecording() async {
    if (_controller == null || !_isRecording) return null;
    final xfile = await _controller!.stopVideoRecording();
    _isRecording = false;

    final dir = await getApplicationDocumentsDirectory();
    final id = const Uuid().v4();
    final dest = File('${dir.path}/session_$id.mp4');
    await File(xfile.path).copy(dest.path);
    return dest;
  }

  Future<File?> saveManualClip() async {
    if (_controller == null || !_isRecording) return null;
    final xfile = await _controller!.stopVideoRecording();
    _isRecording = false;

    final dir = await getApplicationDocumentsDirectory();
    final id = const Uuid().v4();
    final dest = File('${dir.path}/clip_$id.mp4');
    await File(xfile.path).copy(dest.path);

    await _controller!.startVideoRecording();
    _recordingStart = DateTime.now();
    _bookmarks.clear();
    _isRecording = true;

    return dest;
  }

  void dispose() {
    _controller?.dispose();
    _controller = null;
  }
}

class PermissionDeniedException implements Exception {
  final String message;
  const PermissionDeniedException(this.message);

  @override
  String toString() => message;
}
