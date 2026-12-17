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
    return _page(S.options.tr, [
      _number(S.monthDay.tr, day),
      Text(S.future.tr),
      _number(S.reminder.tr, reminder),
      AppButton(
        label: S.save.tr,
        onPressed: () async {
          final response = await ref
              .read(planCommandsProvider)
              .settingsUpdate(
                int.tryParse(Language.input(day.text)) ?? 0,
                int.tryParse(Language.input(reminder.text)) ?? -1,
              );
          if (context.mounted && _ok(context, response)) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(S.saved.tr)));
          }
        },
      ),
      const _Templates(),
    ]);
  }
}

class _Templates extends ConsumerWidget {
  const _Templates();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(_branches).value ?? [];
    final archived = ref.watch(_archived).value ?? [];
    return ExpansionTile(
      title: Text(S.branchLibrary.tr),
      subtitle: Text(S.libraryHint.tr),
      children: [
        ListTile(
          title: Text(S.newBranch.tr),
          onTap: () => context.push('/plan/branch/new'),
        ),
        for (final b in [...active, ...archived])
          ListTile(
            leading: _symbol(context, b.icon, b.color),
            title: Text(b.name.branchLabel),
            onTap: b.isArchived != 0
                ? null
                : () => context.push('/plan/branch/${b.id}/edit'),
            trailing: IconButton(
              tooltip: b.isArchived == 0 ? S.archive.tr : S.restore.tr,
              icon: Icon(
                b.isArchived == 0
                    ? Icons.archive_outlined
                    : Icons.unarchive_outlined,
              ),
              onPressed: () async {
                if (b.isArchived == 0 &&
                    !await _confirm(context, S.removeBranch.tr)) {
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
