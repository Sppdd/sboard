import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/child_profile.dart';
import '../services/child_service.dart';
import '../theme.dart';

class AddChildDialog extends StatefulWidget {
  const AddChildDialog({super.key});

  @override
  State<AddChildDialog> createState() => _AddChildDialogState();
}

class _AddChildDialogState extends State<AddChildDialog> {
  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  String _avatar = 'fox';
  bool _saving = false;

  static const avatars = ['fox', 'cat', 'dog', 'rabbit', 'bear', 'owl'];
  static const avatarEmojis = {
    'fox': '🦊',
    'cat': '🐱',
    'dog': '🐶',
    'rabbit': '🐰',
    'bear': '🐻',
    'owl': '🦉',
  };

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    final age = int.tryParse(_ageCtrl.text.trim());
    if (name.isEmpty || age == null) return;

    setState(() => _saving = true);
    final uid = FirebaseAuth.instance.currentUser!.uid;
    await ChildService().addChild(ChildProfile(
      id: '',
      name: name,
      age: age,
      avatarAsset: _avatar,
      parentUid: uid,
      createdAt: DateTime.now(),
    ));
    if (mounted) Navigator.pop(context, true);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Add Child',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(hintText: "Child's name"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _ageCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(hintText: 'Age'),
            ),
            const SizedBox(height: 16),
            Text('Choose an avatar',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: avatars.map((a) {
                final selected = _avatar == a;
                  return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _avatar = a);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: selected
                          ? SBoardTheme.primary.withValues(alpha: 0.15)
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(14),
                      border: selected
                          ? Border.all(color: SBoardTheme.primary, width: 2)
                          : null,
                    ),
                    child: Center(
                      child: Text(
                        avatarEmojis[a] ?? '🦊',
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator.adaptive(
                          strokeWidth: 2,
                        ),
                      )
                    : const Text('Add'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
