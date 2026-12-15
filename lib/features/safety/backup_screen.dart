// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasid/application/services/backup_service.dart';
import 'package:rasid/core/strings/safety_strings.dart';
import 'package:rasid/core/theme/app_tokens.dart';
import 'package:rasid/shared/presentation/widgets/app_states.dart';

class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});
  @override
  ConsumerState<BackupScreen> createState() => _Backup();
}

class _Backup extends ConsumerState<BackupScreen> {
  bool busy = false;
  String? message;
  Future<void> run(bool restore) async {
    if (busy) return;
    setState(() {
      busy = true;
      message = null;
    });
    final service = ref.read(backupServiceProvider);
    try {
      if (!restore) {
        if (await service.export()) message = SafetyStrings.done;
        return;
      }
      final raw = await service.importFile();
      if (raw == null || !mounted) return;
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          content: const Text(SafetyStrings.replaceWarning),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text(SafetyStrings.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text(SafetyStrings.replace),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return;
      await service.restore(raw);
      message = SafetyStrings.restored;
    } on Object {
      message = restore ? SafetyStrings.invalid : SafetyStrings.error;
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AppScaffold(
    title: SafetyStrings.backup,
    children: [
      const Text(SafetyStrings.sensitive),
      SizedBox(height: Theme.of(context).extension<AppTokens>()!.space.md),
      FilledButton(
        onPressed: busy ? null : () => run(false),
        child: const Text(SafetyStrings.export),
      ),
      OutlinedButton(
        onPressed: busy ? null : () => run(true),
        child: const Text(SafetyStrings.restore),
      ),
      if (busy) const LinearProgressIndicator(),
      if (message != null) Text(message!),
    ],
  );
}
