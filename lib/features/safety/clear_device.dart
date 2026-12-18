// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rasid/core/strings/locale.dart';

class ClearDeviceTile extends StatelessWidget {
  const ClearDeviceTile({super.key});
  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(
      Icons.delete_forever_outlined,
      color: Theme.of(context).colorScheme.error,
    ),
    title: Text('Erase app data'.tr),
    subtitle: Text('Start over on this device'.tr),
    onTap: () async {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          scrollable: true,
          title: Text('Erase app data'.tr),
          content: Text(
            'All wallets, transactions, plans, templates, settings and app locks will be erased. Export a backup first. Files already exported outside the app will remain.'
                .tr,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: Text('Cancel'.tr),
            ),
            TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text('Continue'.tr),
            ),
          ],
        ),
      );
      if (proceed != true || !context.mounted) return;
      final word = Language.arabic ? 'حذف' : 'DELETE';
      var entered = '';
      final confirmed = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (c) => StatefulBuilder(
          builder: (c, refresh) => AlertDialog(
            scrollable: true,
            title: Text('This cannot be undone. The app will close.'.tr),
            content: TextField(
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(
                labelText: "${'Type to confirm'.tr} $word",
              ),
              onChanged: (v) => refresh(() => entered = v),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c),
                child: Text('Cancel'.tr),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(c).colorScheme.error,
                ),
                onPressed: entered == word
                    ? () => Navigator.pop(c, true)
                    : null,
                child: Text('Erase permanently'.tr),
              ),
            ],
          ),
        ),
      );
      if (confirmed != true || !context.mounted) return;
      try {
        if (await const MethodChannel('rasid/storage')
                .invokeMethod<bool>('clearAppData') ==
            true) {
          return;
        }
      } on PlatformException {
        /* Report below. */
      } on MissingPluginException {
        /* Report below. */
      }
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not erase app data.'.tr)));
      }
    },
  );
}
