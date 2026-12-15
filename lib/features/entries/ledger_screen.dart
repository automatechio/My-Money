// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rasid/core/constants/app_constants.dart';
import 'package:rasid/core/strings/app_strings.dart';
import 'package:rasid/core/strings/ledger_strings.dart';
import 'package:rasid/core/theme/app_tokens.dart';
import 'package:rasid/data/repositories/activity_repository.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/container_repository.dart';
import 'package:rasid/features/entries/entry_controller.dart';
import 'package:rasid/features/entries/ledger_controller.dart';
import 'package:rasid/features/entries/ledger_detail.dart';
import 'package:rasid/features/home/presentation/home_controller.dart';
import 'package:rasid/features/reconciliation/due_badge.dart';
import 'package:rasid/shared/presentation/widgets/app_states.dart';
import 'package:rasid/shared/presentation/widgets/money_text.dart';

export 'package:rasid/features/entries/ledger_detail.dart'
    show ArchivedContainers, EntryDetail;

class LedgerScreen extends ConsumerStatefulWidget {
  const LedgerScreen({this.containerId, this.controller, super.key});
  final String? containerId;
  final ScrollController? controller;
  @override
  ConsumerState<LedgerScreen> createState() => _LedgerState();
}

class _LedgerState extends ConsumerState<LedgerScreen> {
  final search = LedgerSearch();
  final input = TextEditingController();
  late final scroll = widget.controller ?? ScrollController();
  String? wallet, category;
  EntryKind? kind;
  bool? incoming;
  String term = '';
  DateTimeRange? range;
  int limit = AppConstants.defaultPageSize;
  List<ActivityItem> previous = const [];
  @override
  void initState() {
    super.initState();
    scroll.addListener(loadMore);
  }

  @override
  void dispose() {
    scroll.removeListener(loadMore);
    if (widget.controller == null) scroll.dispose();
    search.dispose();
    input.dispose();
    super.dispose();
  }

  void loadMore() {
    if (scroll.hasClients &&
        scroll.position.extentAfter < scroll.position.viewportDimension / 2 &&
        previous.length == limit) {
      setState(() => limit += AppConstants.defaultPageSize);
    }
  }

  void change(VoidCallback update) {
    if (scroll.hasClients) scroll.jumpTo(0);
    setState(() {
      update();
      limit = AppConstants.defaultPageSize;
      previous = const [];
    });
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.containerId;
    final account = id == null ? null : ref.watch(walletProvider(id));
    final last = range?.end;
    final ActivityQuery query = (
      containerId: id ?? wallet,
      categoryId: category,
      kind: kind,
      incoming: incoming,
      search: term,
      start: range?.start,
      end: last == null ? null : DateTime(last.year, last.month, last.day + 1),
      limit: limit,
    );
    final stream = ref.watch(ledgerProvider(query));
    if (stream.hasValue) previous = stream.requireValue;
    final t = Theme.of(context).extension<AppTokens>()!;
    final broken = account?.hasError == true || stream.hasError;
    return Scaffold(
      body: CustomScrollView(
        controller: scroll,
        slivers: [
          SliverAppBar(
            pinned: true,
            title: Text(
              id == null
                  ? AppStrings.activity
                  : account?.value?.details.name ?? AppStrings.home,
            ),
          ),
          if (account?.value != null)
            SliverToBoxAdapter(child: _Header(wallet: account!.requireValue!)),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: t.space.screen,
              ),
              child: Column(
                children: [
                  TextField(
                    controller: input,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      labelText: LedgerStrings.search,
                    ),
                    onChanged: (value) =>
                        search.debounce(value, (v) => change(() => term = v)),
                  ),
                  filters(),
                ],
              ),
            ),
          ),
          if (broken)
            SliverToBoxAdapter(
              child: ErrorState(
                message: LedgerStrings.loadError,
                retryLabel: AppStrings.retry,
                onRetry: () {
                  ref.invalidate(ledgerProvider(query));
                  if (id != null) ref.invalidate(walletProvider(id));
                },
              ),
            )
          else if (account != null && account.hasValue && account.value == null)
            const SliverToBoxAdapter(child: Text(AppStrings.containerNotFound))
          else ...[
            if (stream.isLoading)
              const SliverToBoxAdapter(child: LinearProgressIndicator()),
            if (previous.isEmpty && !stream.isLoading)
              const SliverToBoxAdapter(
                child: Center(child: Text(LedgerStrings.empty)),
              ),
            ...groups(previous, context),
            if (previous.length == limit)
              SliverToBoxAdapter(
                child: TextButton(
                  onPressed: () =>
                      setState(() => limit += AppConstants.defaultPageSize),
                  child: const Text(LedgerStrings.more),
                ),
              ),
          ],
          SliverToBoxAdapter(child: SizedBox(height: t.space.space16)),
        ],
      ),
    );
  }

  Widget filters() {
    final categories = ref.watch(categoriesProvider).value ?? {};
    final wallets = ref.watch(homeContainersProvider).value ?? [];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          pick(
            LedgerStrings.kind,
            {for (final k in EntryKind.values) k: entryLabel(k)},
            kind,
            (v) => kind = v,
          ),
          if (widget.containerId == null) ...[
            pick(
              LedgerStrings.container,
              {
                for (final c in wallets) c.id: c.details.name,
                ...?ref.watch(archivedProvider).value,
              },
              wallet,
              (v) => wallet = v,
            ),
            pick(
              LedgerStrings.direction,
              const {
                true: LedgerStrings.incoming,
                false: LedgerStrings.outgoing,
              },
              incoming,
              (v) => incoming = v,
            ),
          ],
          pick(
            LedgerStrings.category,
            {for (final e in categories.entries) e.key: e.value.name},
            category,
            (v) => category = v,
          ),
          FilterChip(
            label: Text(
              range == null
                  ? LedgerStrings.range
                  : '${MaterialLocalizations.of(context).formatShortDate(range!.start)} – ${MaterialLocalizations.of(context).formatShortDate(range!.end)}',
            ),
            selected: range != null,
            onSelected: (active) async {
              if (!active) {
                change(() => range = null);
                return;
              }
              final value = await showDateRangePicker(
                context: context,
                firstDate: DateTime(1),
                lastDate: DateTime(9999),
              );
              if (mounted && value != null) change(() => range = value);
            },
          ),
          TextButton(
            onPressed: () => change(() {
              search.dispose();
              input.clear();
              term = '';
              kind = null;
              category = null;
              wallet = null;
              incoming = null;
              range = null;
            }),
            child: const Text(LedgerStrings.clear),
          ),
        ],
      ),
    );
  }

  Widget pick<T>(
    String label,
    Map<T, String> values,
    T? current,
    ValueChanged<T?> apply,
  ) {
    return Padding(
      padding: EdgeInsetsDirectional.only(
        end: Theme.of(context).extension<AppTokens>()!.space.sm,
      ),
      child: FilterChip(
        label: Text(values[current] ?? label),
        selected: current != null,
        onSelected: (active) async {
          if (!active) {
            change(() => apply(null));
            return;
          }
          final result = await showModalBottomSheet<T>(
            context: context,
            builder: (ctx) => SafeArea(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final e in values.entries)
                    ListTile(
                      title: Text(e.value),
                      onTap: () => Navigator.pop(ctx, e.key),
                    ),
                ],
              ),
            ),
          );
          if (mounted && result != null) change(() => apply(result));
        },
      ),
    );
  }
}

Iterable<Widget> groups(List<ActivityItem> rows, BuildContext context) sync* {
  final t = Theme.of(context).extension<AppTokens>()!;
  final days = <String, List<ActivityItem>>{};
  for (final row in rows) {
    (days[row.day] ??= []).add(row);
  }
  for (final group in days.entries) {
    final items = group.value;
    yield SliverMainAxisGroup(
      slivers: [
        PinnedHeaderSliver(
          child: Material(
            color: t.color.surface,
            child: Padding(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: t.space.screen,
                vertical: t.space.sm,
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Text(group.key, style: t.text.label),
                  for (final pair in {
                    for (final r in items) r.currency: r.daily,
                  }.entries)
                    MoneyText(
                      money: pair.value,
                      currencyCode: pair.key,
                      showSign: true,
                    ),
                ],
              ),
            ),
          ),
        ),
        SliverList.builder(
          itemCount: items.length,
          itemBuilder: (context, i) {
            final row = items[i];
            final entry = row.entry;
            return ListTile(
              key: ValueKey(entry.id),
              onTap: () => context.push('/activity/entry/${entry.id}'),
              title: Text(entry.title),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    [
                      row.wallet,
                      entryLabel(entry.kind),
                      TimeOfDay.fromDateTime(entry.occurredAt.toLocal())
                          .format(context),
                      ?row.category,
                      ?row.branch,
                    ].join(' · '),
                  ),
                  MoneyText(
                    money: entry.amount,
                    currencyCode: row.currency,
                    showSign: true,
                    colorBySign: entry.transferGroupId == null,
                  ),
                  Wrap(
                    children: [
                      const Text(LedgerStrings.balance),
                      SizedBox(width: t.space.sm),
                      MoneyText(
                        money: row.balance,
                        currencyCode: row.currency,
                        style: t.text.caption,
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.wallet});
  final MoneyContainer wallet;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).extension<AppTokens>()!;
    final id = wallet.id;
    return Padding(
      padding: EdgeInsetsDirectional.all(t.space.screen),
      child: Column(
        children: [
          AnimatedMoneyText(
            money: wallet.balance,
            currencyCode: wallet.details.currency,
            style: t.text.displayL,
          ),
          if (!wallet.archived) RebalanceDueBadge(container: wallet),
          if (!wallet.archived)
            Wrap(
              alignment: WrapAlignment.center,
              children: [
                for (final (label, path) in [
                  (AppStrings.purchase, '/entry/purchase?containerId=$id'),
                  (AppStrings.income, '/entry/income?containerId=$id'),
                  (AppStrings.transfer, '/transfer?sourceId=$id'),
                  (LedgerStrings.rebalance, '/home/container/$id/rebalance'),
                  (
                    LedgerStrings.history,
                    '/home/container/$id/reconciliations',
                  ),
                  (AppStrings.editContainer, '/home/containers/$id/edit'),
                ])
                  TextButton(
                    onPressed: () => context.push(path),
                    child: Text(label),
                  ),
                TextButton(
                  onPressed: () => archiveContainer(context, ref, wallet),
                  child: const Text(LedgerStrings.archive),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
