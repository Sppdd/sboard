import 'dart:io';

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

/// Manages runtime permissions for camera and microphone.
///
/// On iOS the system will show the native prompt automatically on first access,
/// but we still request explicitly so we can detect permanent denial.
/// On Android (API 23+) we must request at runtime before using the camera.
class PermissionsService {
  PermissionsService._();
  static final PermissionsService instance = PermissionsService._();

  /// Returns `true` when both camera and microphone are granted.
  Future<bool> hasCameraAndMicPermissions() async {
    final camera = await Permission.camera.status;
    final mic = await Permission.microphone.status;
    return camera.isGranted && mic.isGranted;
  }

  /// Requests camera + microphone. Returns `true` if both are granted.
  Future<bool> requestCameraAndMic() async {
    final statuses = await [
      Permission.camera,
      Permission.microphone,
    ].request();

    return statuses[Permission.camera]!.isGranted &&
        statuses[Permission.microphone]!.isGranted;
  }

  /// Shows an explanation dialog then opens Settings if permissions are
  /// permanently denied (user tapped "Don't ask again" on Android or
  /// manually revoked on iOS).
  Future<bool> requestWithFallback(BuildContext context) async {
    final granted = await requestCameraAndMic();
    if (granted) return true;

    final camera = await Permission.camera.status;
    final mic = await Permission.microphone.status;
    final isPermanentlyDenied =
        camera.isPermanentlyDenied || mic.isPermanentlyDenied;

    if (isPermanentlyDenied && context.mounted) {
      final openSettings = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text('Camera & Microphone Required'),
          content: Text(
            Platform.isIOS
                ? 'SBoard needs camera and microphone access to run AI Mirror sessions.\n\nPlease enable them in Settings → Privacy.'
                : 'SBoard needs camera and microphone access to run AI Mirror sessions.\n\nPlease enable them in App Settings.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Open Settings'),
            ),
          ],
        ),
      );

      if (openSettings == true) {
        await openAppSettings();
      }
    }

    return false;
  }
}
