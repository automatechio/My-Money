part of 'plan_screens.dart';

final _library = Provider((ref) => const TemplateLibrary());
final _personal = FutureProvider.autoDispose(
  (ref) => ref.watch(_library).load(),
);
const _presets = {
  S.essentials: [
    TemplateRule(S.needs, BranchKind.spend, LimitMode.percent, 5000),
    TemplateRule(S.fun, BranchKind.spend, LimitMode.percent, 3000),
    TemplateRule(S.savings, BranchKind.save, LimitMode.percent, 2000),
  ],
  S.everyday: [
    TemplateRule(S.food, BranchKind.spend, LimitMode.percent, 4000),
    TemplateRule(S.transport, BranchKind.spend, LimitMode.percent, 2000),
    TemplateRule(S.savings, BranchKind.save, LimitMode.remainder, null),
  ],
};
const _kinds = {
  BranchKind.spend: S.spend,
  BranchKind.save: S.savings,
  BranchKind.bills: S.bills,
  BranchKind.debt: S.debtKind,
};

String _ruleLabel(TemplateRule rule) => rule.mode == LimitMode.remainder
    ? S.remainder
    : '${fieldAmount(rule.value!)} ${_modes[rule.mode]}';

class _StartOptions extends ConsumerWidget {
  const _StartOptions(this.choose);
  final ValueChanged<List<TemplateRule>> choose;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(_personal);
    final tokens = Theme.of(context).extension<AppTokens>()!;
    Widget tile(MapEntry<String, List<TemplateRule>> item) => ListTile(
      leading: const Icon(Icons.dashboard_customize_outlined),
      title: Text(item.key),
      subtitle: Text(
        item.value.map((r) => '${r.name} ${_ruleLabel(r)}').join(' · '),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => choose(item.value),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.add_circle_outline),
            title: const Text(S.blank),
            subtitle: const Text(S.blankHint),
            onTap: () => choose([]),
          ),
        ),
        SizedBox(height: tokens.space.md),
        if (saved.hasError)
          TextButton(
            onPressed: () => ref.invalidate(_personal),
            child: const Text(S.unavailable),
          ),
        if (saved.isLoading) const LinearProgressIndicator(),
        if (saved.value?.isNotEmpty ?? false) ...[
          Text(S.personal, style: tokens.text.headingS),
          for (final entry in saved.requireValue.entries) tile(entry),
        ],
        Text(S.starter, style: tokens.text.headingS),
        for (final entry in _presets.entries) tile(entry),
      ],
    );
  }
}

class _SaveTemplate extends ConsumerStatefulWidget {
  const _SaveTemplate(this.id);
  final String id;
  @override
  ConsumerState<_SaveTemplate> createState() => _SaveTemplateState();
}

class _SaveTemplateState extends ConsumerState<_SaveTemplate> {
  bool busy = false;
  Future<void> save() async {
    if (busy) return;
    setState(() => busy = true);
    try {
      final name = await showDialog<String>(
        context: context,
        builder: (_) => const _NameTemplate(),
      );
      if (!mounted || name == null) return;
      final library = ref.read(_library);
      final rules = await ref.read(_repo).rulesFor(widget.id);
      final replace = (await library.load()).containsKey(name);
      if (!mounted || (replace && !await _confirm(context, S.overwrite))) {
        return;
      }
      await library.save(name, rules, replace: replace);
      if (!mounted) return;
      ref.invalidate(_personal);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text(S.savedTemplate)));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text(S.failed)));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AppButton(
    label: S.saveTemplate,
    leadingIcon: Icons.bookmark_add_outlined,
    variant: AppButtonVariant.tonal,
    onPressed: busy ? null : save,
  );
}

class _NameTemplate extends StatefulWidget {
  const _NameTemplate();
  @override
  State<_NameTemplate> createState() => _NameTemplateState();
}

class _NameTemplateState extends State<_NameTemplate> {
  String value = '';
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text(S.saveTemplate),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(S.deviceOnly),
          TextField(
            autofocus: true,
            maxLength: 50,
            decoration: const InputDecoration(labelText: S.templateName),
            onChanged: (v) => setState(() => value = v.trim()),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text(S.cancel),
      ),
      TextButton(
        onPressed: value.isEmpty ? null : () => Navigator.pop(context, value),
        child: const Text(S.save),
      ),
    ],
  );
}
