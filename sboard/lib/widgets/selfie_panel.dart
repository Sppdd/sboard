import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../theme.dart';

class SelfiePanel extends StatelessWidget {
  final CameraController? cameraController;
  final bool isListening;
  final VoidCallback onMicTap;
  final VoidCallback onFlipCamera;
  final VoidCallback onSaveClip;

  const SelfiePanel({
    super.key,
    required this.cameraController,
    required this.isListening,
    required this.onMicTap,
    required this.onFlipCamera,
    required this.onSaveClip,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(40),
      child: Container(
        color: const Color(0xFF1E293B),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Camera preview
            if (cameraController != null &&
                cameraController!.value.isInitialized)
              FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: cameraController!.value.previewSize!.height,
                  height: cameraController!.value.previewSize!.width,
                  child: CameraPreview(cameraController!),
                ),
              )
            else
              const Center(
                child: Icon(
                  Icons.videocam_off,
                  color: Colors.white38,
                  size: 48,
                ),
              ),

            // Gradient overlay for controls
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.4),
                    ],
                    stops: const [0.5, 1.0],
                  ),
                ),
              ),
            ),

            // "You" tag
            Positioned(
              top: 16,
              left: 20,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: const Text(
                  'You',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),

            // Controls bar
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Save clip button
                  _CircleButton(
                    icon: Icons.bookmark_add_outlined,
                    onTap: onSaveClip,
                  ),

                  // Mic button (pulsing when listening)
                  _MicButton(
                    isListening: isListening,
                    onTap: onMicTap,
                  ),

                  // Camera flip button
                  _CircleButton(
                    icon: Icons.flip_camera_ios,
                    onTap: onFlipCamera,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.3),
          ),
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}

class _MicButton extends StatefulWidget {
  final bool isListening;
  final VoidCallback onTap;

  const _MicButton({required this.isListening, required this.onTap});

  @override
  State<_MicButton> createState() => _MicButtonState();
}

class _MicButtonState extends State<_MicButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: SizedBox(
        width: 80,
        height: 80,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (widget.isListening)
              AnimatedBuilder(
                animation: _pulseCtrl,
                builder: (_, _) {
                  return Container(
                    width: 80 + (_pulseCtrl.value * 20),
                    height: 80 + (_pulseCtrl.value * 20),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: SBoardTheme.primary
                          .withValues(alpha: 0.3 * (1 - _pulseCtrl.value)),
                    ),
                  );
                },
              ),
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: SBoardTheme.primary,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.2),
                  width: 4,
                ),
                boxShadow: [
                  BoxShadow(
                    color: SBoardTheme.primary.withValues(alpha: 0.4),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                widget.isListening ? Icons.mic : Icons.mic_off,
                color: Colors.white,
                size: 30,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
