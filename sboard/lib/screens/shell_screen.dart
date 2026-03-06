import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/child_profile.dart';
import '../services/child_service.dart';
import '../theme.dart';
import '../widgets/add_child_dialog.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/mission_picker_sheet.dart';
import 'ai_mirror_screen.dart';
import 'memories_screen.dart';
import 'profile_screen.dart';

class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key});

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _currentIndex = 1;
  ChildProfile? _selectedChild;
  final _childService = ChildService();

  void _onNavTap(int index) {
    if (index == 0) {
      _startChat();
      return;
    }
    setState(() => _currentIndex = index);
  }

  Future<void> _startChat() async {
    if (_selectedChild == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please add and select a child first'),
          action: SnackBarAction(
            label: 'Profile',
            onPressed: () => setState(() => _currentIndex = 2),
          ),
        ),
      );
      return;
    }

    // Show mission picker — returns a Mission or null (free talk).
    // A special _dismissed sentinel distinguishes "picked free talk" from
    // "dismissed the sheet without choosing".
    final picked = await showMissionPicker(context);

    // The sheet was dismissed by swiping down / tapping scrim — do nothing.
    // showMissionPicker returns null for free talk, so we can't distinguish
    // dismissal from free talk here. That's fine: null == free talk.
    if (!mounted) return;

    final route = Theme.of(context).platform == TargetPlatform.iOS
        ? CupertinoPageRoute<void>(
            builder: (_) => AiMirrorScreen(
              child: _selectedChild!,
              mission: picked,
            ),
          )
        : MaterialPageRoute<void>(
            builder: (_) => AiMirrorScreen(
              child: _selectedChild!,
              mission: picked,
            ),
          );
    Navigator.push(context, route);
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return const SizedBox.shrink();

    return StreamBuilder<List<ChildProfile>>(
      stream: _childService.childrenForParent(uid),
      builder: (context, snapshot) {
        final children = snapshot.data ?? [];

        // Auto-select first child if none selected
        if (_selectedChild == null && children.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) setState(() => _selectedChild = children.first);
          });
        }

        // No children yet — onboarding
        if (children.isEmpty && snapshot.connectionState != ConnectionState.waiting) {
          return _NoChildrenView(onAdd: () async {
            final added = await showDialog<bool>(
              context: context,
              builder: (_) => const AddChildDialog(),
            );
            if (added == true) {
              // Will auto-select via stream
            }
          });
        }

        return Scaffold(
          body: IndexedStack(
            index: _currentIndex - 1, // 0=chat (push), 1=memories, 2=profile
            children: [
              _selectedChild != null
                  ? MemoriesScreen(childId: _selectedChild!.id)
                  : const Center(child: CircularProgressIndicator.adaptive()),
              ProfileScreen(
                selectedChild: _selectedChild,
                onChildChanged: (child) =>
                    setState(() => _selectedChild = child),
              ),
            ],
          ),
          bottomNavigationBar: SBoardBottomNav(
            currentIndex: _currentIndex,
            onTap: _onNavTap,
          ),
        );
      },
    );
  }
}

class _NoChildrenView extends StatelessWidget {
  final VoidCallback onAdd;

  const _NoChildrenView({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: SBoardTheme.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Text('🦊', style: TextStyle(fontSize: 48)),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Welcome to SBoard!',
                  style: GoogleFonts.splineSans(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Let's add your child to get started with AI Mirror sessions.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.splineSans(
                    fontSize: 15,
                    color: Colors.grey.shade500,
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: onAdd,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Your Child'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
