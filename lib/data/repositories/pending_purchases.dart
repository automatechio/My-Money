import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/domain/repositories/entry_repository.dart';

/// No ledger entry or donor authorization until the user reviews again.
class PendingPurchases {
  const PendingPurchases([this.storage = const FlutterSecureStorage()]);
  final FlutterSecureStorage storage;
  static const prefix = 'rasid.unposted.';
  Future<void> save(EntryDraft draft) => storage.write(
    key: '$prefix${draft.requestId!}',
    value: jsonEncode({
      'wallet': draft.containerId,
      'amount': draft.amount.value,
      'title': draft.title,
      'note': draft.note,
      'date': draft.occurredAt.toUtc().toIso8601String(),
      'branch': draft.branchId,
    }),
  );
  Future<void> remove(String id) => storage.delete(key: '$prefix$id');
  Future<List<EntryDraft>> load() async {
    final result = <EntryDraft>[];
    for (final e in (await storage.readAll()).entries.where(
      (e) => e.key.startsWith(prefix),
    )) {
      final m = jsonDecode(e.value) as Map<String, Object?>;
      result.add(
        EntryDraft(
          requestId: e.key.substring(prefix.length),
          containerId: m['wallet']! as String,
          amount: Money.piastres(m['amount']! as int),
          title: m['title']! as String,
          note: m['note'] as String?,
          occurredAt: DateTime.parse(m['date']! as String),
          branchId: m['branch'] as String?,
        ),
      );
    }
    return result;
  }
}
