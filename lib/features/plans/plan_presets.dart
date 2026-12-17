part of 'plan_screens.dart';

final _library = Provider((ref) => const TemplateLibrary());
final _personal = FutureProvider.autoDispose(
  (ref) => ref.watch(_library).load(),
);
Map<String, List<TemplateRule>> get _presets => {
  S.essentials.tr: [
    const TemplateRule(
      S.needs,
      BranchKind.spend,
      LimitMode.percent,
      5000,
      icon: 'home',
      color: '#2967C7',
    ),
    const TemplateRule(
      S.fun,
      BranchKind.spend,
      LimitMode.percent,
      3000,
      icon: 'popcorn',
      color: '#A75FC0',
    ),
    const TemplateRule(
      S.savings,
      BranchKind.save,
      LimitMode.percent,
      2000,
      icon: 'savings',
      color: '#09856F',
    ),
  ],
  S.everyday.tr: [
    const TemplateRule(
      S.food,
      BranchKind.spend,
      LimitMode.percent,
      4000,
      icon: 'food',
      color: '#C36A21',
    ),
    const TemplateRule(
      S.transport,
      BranchKind.spend,
      LimitMode.percent,
      2000,
      icon: 'transport',
      color: '#2967C7',
    ),
    const TemplateRule(
      S.savings,
      BranchKind.save,
      LimitMode.remainder,
      null,
      icon: 'savings',
      color: '#09856F',
    ),
  ],
};
Map<BranchKind, String> get _kinds => {
  BranchKind.spend: S.spend.tr,
  BranchKind.save: S.savings.tr,
  BranchKind.bills: S.bills.tr,
  BranchKind.debt: S.debtKind.tr,
};

String _ruleLabel(TemplateRule rule) => rule.mode == LimitMode.remainder
    ? S.remainder.tr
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
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final r in item.value)
            Row(
              children: [
                _symbol(context, r.icon, r.color),
                Expanded(child: Text('${r.name.branchLabel} ${_ruleLabel(r)}')),
              ],
            ),
        ],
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
            title: Text(S.blank.tr),
            subtitle: Text(S.blankHint.tr),
            onTap: () => choose([]),
          ),
        ),
        SizedBox(height: tokens.space.md),
        if (saved.hasError)
          TextButton(
            onPressed: () => ref.invalidate(_personal),
            child: Text(S.unavailable.tr),
          ),
        if (saved.isLoading) const LinearProgressIndicator(),
        if (saved.value?.isNotEmpty ?? false) ...[
          Text(S.personal.tr, style: tokens.text.headingS),
          for (final entry in saved.requireValue.entries) tile(entry),
        ],
        Text(S.starter.tr, style: tokens.text.headingS),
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
      if (!mounted || (replace && !await _confirm(context, S.overwrite.tr))) {
        return;
      }
      await library.save(name, rules, replace: replace);
      if (!mounted) return;
      ref.invalidate(_personal);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(S.savedTemplate.tr)));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(S.failed.tr)));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AppButton(
    label: S.saveTemplate.tr,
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
    title: Text(S.saveTemplate.tr),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(S.deviceOnly.tr),
          TextField(
            autofocus: true,
            maxLength: 50,
            decoration: InputDecoration(labelText: S.templateName.tr),
            onChanged: (v) => setState(() => value = v.trim()),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(S.cancel.tr),
      ),
      TextButton(
        onPressed: value.isEmpty ? null : () => Navigator.pop(context, value),
        child: Text(S.save.tr),
      ),
    ],
  );
}
