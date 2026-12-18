part of 'app_shell.dart';

class SettingsHub extends ConsumerWidget {
  const SettingsHub({required this.controller, super.key});
  final ScrollController controller;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(themeControllerProvider);
    final mode = themeState.value ?? AppThemeMode.dark;
    final selected = mode == AppThemeMode.midnightGold
        ? AppThemeMode.dark
        : mode;
    final appearance = ref.watch(appearanceProvider);
    final brand =
        appearance.brand ??
        (mode == AppThemeMode.midnightGold ? Brand.gold : Brand.navy);
    Future<void> apply({
      Brand? palette,
      bool? arabic,
      bool? contrast,
      bool? digits,
    }) async {
      try {
        await ref
            .read(appearanceProvider.notifier)
            .update(
              brand: palette ?? brand,
              arabic: arabic,
              eastern: digits,
              contrast: contrast,
            );
      } on Exception {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppStrings.settingsSaveError.tr)),
          );
        }
      }
    }

    return AppScaffold(
      title: AppStrings.settings.tr,
      scrollController: controller,
      children: [
        if (themeState.hasError)
          ListTile(
            title: Text(AppStrings.settingsError.tr),
            trailing: TextButton(
              onPressed: () => ref.invalidate(themeControllerProvider),
              child: Text(AppStrings.retry.tr),
            ),
          ),

        Card(
          child: Padding(
            padding: EdgeInsets.all(
              Theme.of(context).extension<AppTokens>()!.space.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<bool>(
                  key: ValueKey(appearance.arabic),
                  initialValue: appearance.arabic,
                  decoration: InputDecoration(labelText: 'Language'.tr),
                  items: const [
                    DropdownMenuItem(value: true, child: Text('العربية')),
                    DropdownMenuItem(value: false, child: Text('English')),
                  ],
                  onChanged: (v) => apply(arabic: v),
                ),

                SizedBox(
                  height: Theme.of(context).extension<AppTokens>()!.space.sm,
                ),
                Wrap(
                  spacing: Theme.of(context).extension<AppTokens>()!.space.xs,
                  children: [
                    for (final (mode, label) in [
                      (AppThemeMode.dark, AppStrings.dark.tr),
                      (AppThemeMode.light, AppStrings.light.tr),
                      (AppThemeMode.system, AppStrings.system.tr),
                    ])
                      ChoiceChip(
                        label: Text(label),
                        selected: selected == mode,
                        onSelected: (_) async {
                          final result = await ref
                              .read(themeControllerProvider.notifier)
                              .select(mode);
                          if (result is FailureResult<void> &&
                              context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(AppStrings.settingsSaveError.tr),
                              ),
                            );
                          }
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Column(
          children: [
            for (final (title, detail, path, icon) in [
              (
                AppStrings.appearance.tr,
                brand.label.tr,
                'appearance',
                Icons.palette_outlined,
              ),
              (
                SafetyStrings.plans.tr,
                'Periods, branches and templates'.tr,
                'plan',
                Icons.calendar_month_outlined,
              ),
              (
                'Privacy and security'.tr,
                ref.watch(safetySettingsProvider).value?.lockEnabled == 1
                    ? SafetyStrings.locked.tr
                    : 'Screenshots and app lock'.tr,
                'privacy',
                Icons.shield_outlined,
              ),
              (
                SafetyStrings.notifications.tr,
                'Payment dates and budget alerts'.tr,
                'notifications',
                Icons.notifications_outlined,
              ),
              (
                SafetyStrings.backup.tr,
                'Save or restore your records'.tr,
                'backup',
                Icons.save_alt,
              ),
              (
                'App and updates'.tr,
                'Updates and licenses'.tr,
                'updates',
                Icons.system_update_outlined,
              ),
            ])
              ListTile(
                key: ValueKey('settings-$path'),
                leading: Icon(
                  icon,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: Text(title),
                subtitle: Text(detail),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  if (path == 'backup' &&
                      !await ref.read(captureProvider.notifier).stop()) {
                    return;
                  }
                  if (context.mounted) {
                    await context.push<void>('/settings/$path');
                  }
                },
              ),
            const ClearDeviceTile(),
          ],
        ),
      ],
    );
  }
}

class AppearanceScreen extends ConsumerWidget {
  const AppearanceScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(themeControllerProvider);
    final mode = themeState.value ?? AppThemeMode.dark;

    final appearance = ref.watch(appearanceProvider);
    final brand =
        appearance.brand ??
        (mode == AppThemeMode.midnightGold ? Brand.gold : Brand.navy);
    Future<void> apply({
      Brand? palette,
      bool? arabic,
      bool? contrast,
      bool? digits,
    }) async {
      try {
        await ref
            .read(appearanceProvider.notifier)
            .update(
              brand: palette ?? brand,
              arabic: arabic,
              eastern: digits,
              contrast: contrast,
            );
      } on Exception {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppStrings.settingsSaveError.tr)),
          );
        }
      }
    }

    return AppScaffold(
      title: AppStrings.appearance.tr,
      children: [
        if (appearance.arabic)
          SwitchListTile(
            title: Text('Arabic digits'.tr),
            subtitle: Text(appearance.eastern ? '١٢٣' : '123'),
            value: appearance.eastern,
            onChanged: (v) => apply(digits: v),
          ),
        Text(
          'Theme'.tr,
          style: Theme.of(context).extension<AppTokens>()!.text.headingS,
        ),
        Wrap(
          spacing: Theme.of(context).extension<AppTokens>()!.space.sm,
          children: [
            for (final item in Brand.values)
              ChoiceChip(
                selected: brand == item,
                avatar: CircleAvatar(
                  backgroundColor: Color(
                    Theme.of(context).brightness == Brightness.dark
                        ? item.night
                        : item.day,
                  ),
                ),
                label: Text(item.label.tr),
                onSelected: (_) => apply(palette: item),
              ),
          ],
        ),

        SwitchListTile(
          title: Text('Stronger dark card contrast'.tr),
          subtitle: Text('Violet, Emerald and Midnight Gold'.tr),
          value: appearance.contrast,
          onChanged: (v) => apply(contrast: v),
        ),
        for (final night in [false, true])
          Builder(
            builder: (context) {
              final colors = night && appearance.contrast
                  ? AppColorScheme.dark.enhanced(brand)
                  : (night ? AppColorScheme.dark : AppColorScheme.light)
                        .branded(brand, night);
              return ColoredBox(
                color: colors.background,
                child: Padding(
                  padding: EdgeInsets.all(
                    Theme.of(context).extension<AppTokens>()!.space.md,
                  ),
                  child: Card(
                    color: colors.surface,
                    child: ListTile(
                      leading: Icon(
                        Icons.account_balance_wallet_outlined,
                        color: colors.accent,
                      ),
                      title: Text(
                        (night ? AppStrings.dark : AppStrings.light).tr,
                        style: TextStyle(color: colors.textPrimary),
                      ),
                      subtitle: Text(
                        brand.label.tr,
                        style: TextStyle(color: colors.textSecondary),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

class PrivacyScreen extends ConsumerWidget {
  const PrivacyScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(safetySettingsProvider).value;
    return AppScaffold(
      title: 'Privacy and security'.tr,
      children: [
        const CaptureTile(),
        SwitchListTile(
          title: Text(SafetyStrings.privacy.tr),
          value: prefs?.hideBalances == 1,
          onChanged: prefs == null
              ? null
              : (value) async {
                  try {
                    await ref.read(safetyProvider).hide(value);
                  } on Object {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(SafetyStrings.error.tr)),
                      );
                    }
                  }
                },
        ),
        ListTile(
          title: Text(SafetyStrings.lock.tr),
          leading: const Icon(Icons.lock_outline),
          trailing: const Icon(Icons.chevron_right),
          onTap: () async {
            if (await ref.read(captureProvider.notifier).stop() &&
                context.mounted) {
              await context.push<void>('/settings/security');
            }
          },
        ),
      ],
    );
  }
}

class UpdatesScreen extends StatelessWidget {
  const UpdatesScreen({this.check = false, super.key});
  final bool check;
  @override
  Widget build(BuildContext context) => AppScaffold(
    title: 'App and updates'.tr,
    children: [
      UpdateSettings(check: check),
      ListTile(
        leading: const Icon(Icons.description_outlined),
        title: Text('Licenses'.tr),
        onTap: () => showLicensePage(context: context),
      ),
    ],
  );
}
