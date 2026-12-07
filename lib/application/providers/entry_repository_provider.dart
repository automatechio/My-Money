import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasid/application/providers/app_database_provider.dart';
import 'package:rasid/data/repositories/drift_entry_repository.dart';
import 'package:rasid/domain/repositories/entry_repository.dart';

/// Entry operations use the same connection as the container repository.
final entryRepositoryProvider = Provider<EntryRepository>(
  (ref) => DriftEntryRepository(ref.watch(appDatabaseProvider)),
);
