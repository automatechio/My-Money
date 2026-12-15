import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasid/application/providers/app_database_provider.dart';
import 'package:rasid/data/database/daos/entry_budget_dao.dart';
import 'package:rasid/domain/engine/purchase_preview.dart';

final entryBudgets = StreamProvider.autoDispose
    .family<Map<String, EntryBudget>, BudgetSelection>((ref, selection) {
      final db = ref.watch(appDatabaseProvider);
      return watchEntryBudgets(db, selection);
    });
