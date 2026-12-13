import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasid/application/providers/container_repository_provider.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/domain/repositories/container_repository.dart';

final homeContainersProvider = StreamProvider<List<MoneyContainer>>(
  (ref) => ref.watch(containerRepositoryProvider).watchActive(),
);
final homeTotalsProvider = StreamProvider<Map<String, Money>>(
  (ref) => ref.watch(containerRepositoryProvider).watchNetWorth(),
);

final homeReorderProvider =
    AsyncNotifierProvider.autoDispose<HomeReorderController, Result<void>?>(
      HomeReorderController.new,
    );

class HomeReorderController extends AsyncNotifier<Result<void>?> {
  @override
  Result<void>? build() => null;

  Future<void> reorder(List<String> ids) async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => ref.read(containerRepositoryProvider).reorder(ids),
    );
    if (ref.mounted) state = result;
  }
}
