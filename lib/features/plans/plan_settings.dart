part of 'plan_screens.dart';

class PlanSettingsScreen extends ConsumerStatefulWidget {
  const PlanSettingsScreen({super.key});
  @override
  ConsumerState<PlanSettingsScreen> createState() => _Settings();
}

class _Settings extends ConsumerState<PlanSettingsScreen> {
  final day = TextEditingController(), reminder = TextEditingController();
  bool loaded = false;
  @override
  void dispose() {
    day.dispose();
    reminder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(_settings);
    if (!data.hasValue) return _waiting(data.hasError);
    if (!loaded) {
      day.text = data.requireValue.monthStartDay.toString();
      reminder.text = data.requireValue.rebalanceReminderDays.toString();
      loaded = true;
    }
    return _page(S.options, [
      _number(S.monthDay, day),
      const Text(S.future),
      _number(S.reminder, reminder),
      AppButton(
        label: S.save,
        onPressed: () async {
          final response = await ref
              .read(planCommandsProvider)
              .settingsUpdate(
                int.tryParse(day.text) ?? 0,
                int.tryParse(reminder.text) ?? -1,
              );
          if (context.mounted && _ok(context, response)) {
            ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text(S.saved)));
          }
        },
      ),
      ListTile(
        title: const Text(S.mapping),
        onTap: () => context.push('/settings/categories'),
      ),
      const _Templates(),
    ]);
  }
}

class CategoryMapScreen extends ConsumerWidget {
  const CategoryMapScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(_categories),
        branches = ref.watch(_branches),
        mappings = ref.watch(_mapping);
    if (!categories.hasValue || !branches.hasValue || !mappings.hasValue) {
      return _waiting(
        categories.hasError || branches.hasError || mappings.hasError,
      );
    }
    final choices = {
      '': S.noSuggestion,
      for (final b in branches.requireValue)
        if (b.kind != 'save') b.id: b.name,
    };
    final t = Theme.of(context).extension<AppTokens>()!;
    return _page(S.mapping, [
      const AppCard(child: Text(S.mappingExample)),
      Text(S.suggestionsHint, style: t.text.caption),
      for (final c in categories.requireValue)
        if (c.direction != 'in')
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(c.name, style: t.text.headingS),
                SizedBox(height: t.space.sm),
                Row(
                  children: [
                    Expanded(
                      child: _select(
                        S.suggestedBranch,
                        choices.containsKey(mappings.requireValue[c.id])
                            ? mappings.requireValue[c.id]!
                            : '',
                        choices,
                        (v) => _map(context, ref, c.id, v.isEmpty ? null : v),
                      ),
                    ),
                    if (mappings.requireValue.containsKey(c.id))
                      IconButton(
                        tooltip: S.noSuggestion,
                        onPressed: () => _map(context, ref, c.id, null),
                        icon: const Icon(Icons.link_off),
                      ),
                  ],
                ),
              ],
            ),
          ),
    ]);
  }

  Future<void> _map(
    BuildContext context,
    WidgetRef ref,
    String id,
    String? value,
  ) async {
    final result = await ref.read(planCommandsProvider).mapCategory(id, value);
    if (context.mounted) _ok(context, result);
  }
}

class _Templates extends ConsumerWidget {
  const _Templates();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(_branches).value ?? [];
    final archived = ref.watch(_archived).value ?? [];
    return ExpansionTile(
      title: const Text(S.branchLibrary),
      subtitle: const Text(S.libraryHint),
      children: [
        ListTile(
          title: const Text(S.newBranch),
          onTap: () => context.push('/plan/branch/new'),
        ),
        for (final b in [...active, ...archived])
          ListTile(
            title: Text(b.name),
            onTap: b.isArchived != 0
                ? null
                : () => context.push('/plan/branch/${b.id}/edit'),
            trailing: IconButton(
              tooltip: b.isArchived == 0 ? S.archive : S.restore,
              icon: Icon(
                b.isArchived == 0
                    ? Icons.archive_outlined
                    : Icons.unarchive_outlined,
              ),
              onPressed: () async {
                if (b.isArchived == 0 &&
                    !await _confirm(context, S.removeBranch)) {
                  return;
                }
                if (!context.mounted) return;
                final result = await ref
                    .read(planCommandsProvider)
                    .archive(b.id, archived: b.isArchived == 0);
                if (context.mounted) _ok(context, result);
              },
            ),
          ),
      ],
    );
  }
}
