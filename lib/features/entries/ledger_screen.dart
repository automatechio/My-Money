// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rasid/application/providers/app_database_provider.dart';
import 'package:rasid/core/constants/app_constants.dart';
import 'package:rasid/core/icons/icon_palette.dart';
import 'package:rasid/core/icons/icon_registry.dart';
import 'package:rasid/core/strings/app_strings.dart';
import 'package:rasid/core/strings/ledger_strings.dart';
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/core/theme/app_tokens.dart';
import 'package:rasid/data/repositories/activity_repository.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/container_repository.dart';
import 'package:rasid/features/entries/ledger_changes.dart';
import 'package:rasid/features/entries/ledger_controller.dart';
import 'package:rasid/features/entries/ledger_detail.dart';
import 'package:rasid/features/home/presentation/home_controller.dart';
import 'package:rasid/features/reconciliation/due_badge.dart';
import 'package:rasid/shared/presentation/widgets/app_controls.dart';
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
  bool unclassified = false;
  final selected = <String, ActivityItem>{};
  String? wallet, branchFilter;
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
      selected.clear();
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
      branchId: branchFilter,
      kind: kind,
      incoming: incoming,
      search: term,
      start: range?.start,
      end: last == null ? null : DateTime(last.year, last.month, last.day + 1),
      limit: limit,
    );
    final provider = unclassified
        ? unclassifiedProvider(query)
        : ledgerProvider(query);
    final stream = ref.watch(provider);
    if (stream.hasValue) previous = stream.requireValue;
    final t = Theme.of(context).extension<AppTokens>()!;
    final broken = account?.hasError == true || stream.hasError;
    return Scaffold(
      body: CustomScrollView(
        controller: scroll,
        slivers: [
          SliverAppBar(
            pinned: true,
            actions: selected.isEmpty
                ? null
                : [
                    IconButton(
                      tooltip: LedgerStrings.cancel.tr,
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(selected.clear),
                    ),
                    IconButton(
                      tooltip: 'Assign branch'.tr,
                      icon: const Icon(Icons.check),
                      onPressed: () async {
                        final ok = await assignSelection(
                          context,
                          ref,
                          selected.values.toList(),
                        );
                        if (mounted && ok) setState(selected.clear);
                      },
                    ),
                  ],
            title: Text(
              selected.isNotEmpty
                  ? '${'Assign branch'.tr} (${Language.digits(selected.length.toString())})'
                  : id == null
                  ? AppStrings.activity.tr
                  : account?.value?.details.name ?? AppStrings.home.tr,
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
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      labelText: LedgerStrings.search.tr,
                    ),
                    onChanged: (value) =>
                        search.debounce(value, (v) => change(() => term = v)),
                  ),
                  if (filtered)
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton.icon(
                        icon: const Icon(Icons.filter_alt_off_outlined),
                        label: Text(LedgerStrings.clear.tr),
                        onPressed: clearFilters,
                      ),
                    ),
                  filters(),
                  if (unclassified)
                    Text(
                      'Select expenses in open plans to assign a branch.'.tr,
                    ),
                ],
              ),
            ),
          ),
          if (broken)
            SliverToBoxAdapter(
              child: ErrorState(
                message: LedgerStrings.loadError.tr,
                retryLabel: AppStrings.retry.tr,
                onRetry: () {
                  ref.invalidate(provider);
                  if (id != null) ref.invalidate(walletProvider(id));
                },
              ),
            )
          else if (account != null && account.hasValue && account.value == null)
            SliverToBoxAdapter(child: Text(AppStrings.containerNotFound.tr))
          else ...[
            if (stream.isLoading)
              const SliverToBoxAdapter(child: LinearProgressIndicator()),
            if (previous.isEmpty && !stream.isLoading)
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsetsDirectional.all(t.space.lg),
                  child: Center(
                    child: Text(
                      filtered
                          ? LedgerStrings.empty.tr
                          : LedgerStrings.noActivity.tr,
                    ),
                  ),
                ),
              ),
            ...groups(
              previous,
              context,
              selected: selected,
              select: unclassified
                  ? (row) => setState(() {
                      if (selected.remove(row.entry.id) == null) {
                        selected[row.entry.id] = row;
                      }
                    })
                  : null,
            ),
            if (previous.length == limit)
              SliverToBoxAdapter(
                child: TextButton(
                  onPressed: () =>
                      setState(() => limit += AppConstants.defaultPageSize),
                  child: Text(LedgerStrings.more.tr),
                ),
              ),
          ],
          SliverToBoxAdapter(child: SizedBox(height: t.space.space16)),
        ],
      ),
    );
  }

  bool get filtered =>
      unclassified ||
      term.isNotEmpty ||
      kind != null ||
      branchFilter != null ||
      wallet != null ||
      incoming != null ||
      range != null;
  void clearFilters() => change(() {
    search.dispose();
    input.clear();
    unclassified = false;
    term = '';
    kind = null;
    branchFilter = null;
    wallet = null;
    incoming = null;
    range = null;
  });
  Widget filters() {
    final branches = ref.watch(_filterBranches).value ?? <String, String>{};
    final wallets = ref.watch(homeContainersProvider).value ?? [];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          FilterChip(
            label: Text('Unclassified'.tr),
            selected: unclassified,
            onSelected: (v) => change(() {
              unclassified = v;
              branchFilter = null;
              kind = null;
              incoming = null;
            }),
          ),
          pick(
            LedgerStrings.kind.tr,
            {for (final k in EntryKind.values) k: entryLabel(k)},
            kind,
            (v) {
              kind = v;
              if (v != EntryKind.purchase && v != EntryKind.fee) {
                unclassified = false;
              }
            },
          ),
          if (widget.containerId == null) ...[
            pick(
              LedgerStrings.container.tr,
              {
                for (final c in wallets) c.id: c.details.name,
                ...?ref.watch(archivedProvider).value,
              },
              wallet,
              (v) => wallet = v,
            ),
            pick(
              LedgerStrings.direction.tr,
              {
                true: LedgerStrings.incoming.tr,
                false: LedgerStrings.outgoing.tr,
              },
              incoming,
              (v) {
                incoming = v;
                if (v == true) unclassified = false;
              },
            ),
          ],
          pick(LedgerStrings.branch.tr, branches, branchFilter, (v) {
            branchFilter = v;
            unclassified = false;
          }),
          FilterChip(
            label: Text(
              range == null
                  ? LedgerStrings.range.tr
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

Iterable<Widget> groups(
  List<ActivityItem> rows,
  BuildContext context, {
  Map<String, ActivityItem> selected = const {},
  ValueChanged<ActivityItem>? select,
}) sync* {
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
                  Text(group.key.dateLabel, style: t.text.label),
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
              leading: select != null && row.status == 'active' && !row.archived
                  ? Checkbox(
                      value: selected.containsKey(entry.id),
                      onChanged: (_) => select(row),
                    )
                  : CircleAvatar(
                      backgroundColor: t.color.surfaceRaised,
                      foregroundColor: entry.transferGroupId != null
                          ? t.color.accent
                          : entry.amount.isNegative
                          ? t.color.error
                          : t.color.success,
                      child: Icon(switch (entry.kind) {
                        EntryKind.transferIn ||
                        EntryKind.transferOut => Icons.swap_horiz,
                        EntryKind.adjustment => Icons.tune,
                        EntryKind.opening =>
                          Icons.account_balance_wallet_outlined,
                        _ =>
                          entry.amount.isNegative
                              ? Icons.north_east
                              : Icons.south_west,
                      }),
                    ),
              title: Text(
                ledgerTitle(entry.kind, entry.title),
                style: t.text.headingS,
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    [
                      row.wallet,
                      entryLabel(entry.kind),
                      TimeOfDay.fromDateTime(entry.occurredAt.toLocal())
                          .format(context),

                      ?row.branch?.branchLabel,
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
                      Text(LedgerStrings.balance.tr),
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
    final color = IconPalette.resolve(wallet.details.color, t.color.accent);
    return Padding(
      padding: EdgeInsetsDirectional.all(t.space.screen),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: color,
                      child: DuoIcon(
                        wallet.details.icon,
                        color: IconPalette.foreground(color),
                      ),
                    ),
                    SizedBox(width: t.space.sm),
                    Expanded(
                      child: Text(
                        LedgerStrings.balance.tr,
                        style: t.text.label,
                      ),
                    ),
                    if (!wallet.archived)
                      IconButton(
                        tooltip: AppStrings.editContainer.tr,
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () =>
                            context.push('/home/containers/$id/edit'),
                      ),
                  ],
                ),
                SizedBox(height: t.space.sm),
                AnimatedMoneyText(
                  money: wallet.balance,
                  currencyCode: wallet.details.currency,
                  style: t.text.displayL,
                ),
                if (!wallet.archived) RebalanceDueBadge(container: wallet),
              ],
            ),
          ),
          if (!wallet.archived) ...[
            SizedBox(height: t.space.md),
            LayoutBuilder(
              builder: (context, constraints) {
                final scale =
                    MediaQuery.textScalerOf(context).scale(t.space.md) /
                    t.space.md;
                final columns = constraints.maxWidth >= t.space.xxl * 9 * scale
                    ? 4
                    : constraints.maxWidth >= t.space.xxl * 4 * scale
                    ? 2
                    : 1;
                final gap = t.space.sm;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final (label, path, icon) in [
                      (
                        AppStrings.purchase.tr,
                        '/entry/purchase?containerId=$id',
                        Icons.shopping_bag_outlined,
                      ),
                      (
                        AppStrings.income.tr,
                        '/entry/income?containerId=$id',
                        Icons.south_west,
                      ),
                      (
                        AppStrings.transfer.tr,
                        '/transfer?sourceId=$id',
                        Icons.swap_horiz,
                      ),
                      (
                        LedgerStrings.rebalance.tr,
                        '/home/container/$id/rebalance',
                        Icons.tune,
                      ),
                    ])
                      SizedBox(
                        width:
                            (constraints.maxWidth - gap * (columns - 1)) /
                            columns,
                        child: TextButton.icon(
                          style: TextButton.styleFrom(
                            backgroundColor: t.color.accentSubtle,
                            minimumSize: Size(0, t.space.touchTarget),
                          ),
                          onPressed: () => context.push(path),
                          icon: Icon(icon),
                          label: Text(label),
                        ),
                      ),
                  ],
                );
              },
            ),
            SizedBox(height: t.space.sm),
            Text(LedgerStrings.rebalanceHint.tr, style: t.text.caption),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  icon: const Icon(Icons.history),
                  label: Text(LedgerStrings.history.tr),
                  onPressed: () =>
                      context.push('/home/container/$id/reconciliations'),
                ),
                TextButton(
                  onPressed: () => archiveContainer(context, ref, wallet),
                  child: Text(LedgerStrings.archive.tr),
                ),
              ],
            ),
          ],
          Text(LedgerStrings.transactions.tr, style: t.text.headingM),
        ],
      ),
    );
  }
}

final _filterBranches = StreamProvider.autoDispose((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.select(db.planBranchLimits).watch().map((limits) {
    final names = <String, Set<String>>{};
    for (final l in limits) {
      (names[l.branchId] ??= <String>{}).add(l.name.branchLabel);
    }
    return names.map((id, labels) => MapEntry(id, labels.join(' / ')));
  });
});
