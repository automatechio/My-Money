import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasid/application/providers/app_database_provider.dart';
import 'package:rasid/data/repositories/drift_container_repository.dart';
import 'package:rasid/domain/repositories/container_repository.dart';

/// Container operations share the application's database connection.
final containerRepositoryProvider = Provider<ContainerRepository>(
  (ref) => DriftContainerRepository(ref.watch(appDatabaseProvider)),
);
