// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:rasid/core/icons/icon_palette.dart';
import 'package:rasid/core/icons/icon_registry.dart';
import 'package:rasid/core/strings/app_strings.dart';
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/core/theme/app_tokens.dart';

/// Controlled icon and colour picker. The caller owns the selected values.
///
/// [iconKey] and [colorHex] may contain values from older data. An unknown
/// icon previews the registry fallback, and an unknown valid colour remains
/// visible until the user explicitly selects another value. [enabled] blocks
/// both callbacks when false.
class IconColorPicker extends StatelessWidget {
  const IconColorPicker({
    required this.iconKey,
    required this.colorHex,
    required this.onIconChanged,
    required this.onColorChanged,
    this.enabled = true,
    super.key,
  });

  final String iconKey;
  final String colorHex;
  final ValueChanged<String> onIconChanged;
  final ValueChanged<String> onColorChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppTokens>()!;
    final color = IconPalette.resolve(colorHex, tokens.color.accent);
    final foreground = IconPalette.foreground(color);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          key: const ValueKey('icon-color-preview'),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(tokens.radius.full),
          ),
          child: Padding(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: tokens.space.md,
              vertical: tokens.space.sm,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                DuoIcon(iconKey, color: foreground),
                SizedBox(width: tokens.space.sm),
                Text(
                  AppStrings.iconPreview.tr,
                  style: tokens.text.label.copyWith(color: foreground),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: tokens.space.md),
        Text(AppStrings.iconPickerTitle.tr, style: tokens.text.headingS),
        SizedBox(height: tokens.space.sm),
        _Catalog(iconKey: iconKey, enabled: enabled, select: onIconChanged),
        SizedBox(height: tokens.space.md),
        Text(AppStrings.colorPickerTitle.tr, style: tokens.text.headingS),
        SizedBox(height: tokens.space.sm),
        Wrap(
          spacing: tokens.space.xs,
          runSpacing: tokens.space.xs,
          children: [
            for (final option in IconPalette.options)
              _ColorOption(
                option: option,
                selected: colorHex.toUpperCase() == option.hex,
                enabled: enabled,
                onTap: () => onColorChanged(option.hex),
              ),
          ],
        ),
      ],
    );
  }
}

class _IconOption extends StatelessWidget {
  const _IconOption({
    required this.optionKey,

    required this.selected,
    required this.enabled,
    required this.onTap,
  });
  final String optionKey;

  final bool selected, enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<AppTokens>()!;
    final label =
        '${AppStrings.iconOptionPrefix.tr}: ${IconRegistry.label(optionKey).tr}';
    final action = enabled ? onTap : null;
    return Tooltip(
      message: label,
      child: Semantics(
        key: ValueKey('icon-$optionKey'),
        label: label,
        selected: selected,
        enabled: enabled,
        button: true,
        onTap: action,
        child: ExcludeSemantics(
          child: Material(
            color: selected ? t.color.selectionTint : t.color.surfaceRaised,
            borderRadius: BorderRadius.circular(t.radius.sm),
            child: InkWell(
              onTap: action,
              borderRadius: BorderRadius.circular(t.radius.sm),
              focusColor: t.color.selectionTint,
              child: SizedBox.square(
                dimension: t.space.touchTarget,
                child: DuoIcon(
                  optionKey,
                  color: selected
                      ? t.color.accentOnSubtle
                      : t.color.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorOption extends StatelessWidget {
  const _ColorOption({
    required this.option,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });
  final IconColorOption option;
  final bool selected, enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<AppTokens>()!;
    final label = '${AppStrings.colorOptionPrefix.tr}: ${option.label.tr}';
    final action = enabled ? onTap : null;
    return Tooltip(
      message: label,
      child: Semantics(
        key: ValueKey('color-${option.hex}'),
        label: label,
        selected: selected,
        enabled: enabled,
        button: true,
        onTap: action,
        child: ExcludeSemantics(
          child: Material(
            color: option.color,
            shape: CircleBorder(
              side: BorderSide(
                color: selected ? t.color.focusRing : t.color.borderStrong,
                width: t.space.borderWidth * 2,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: action,
              customBorder: const CircleBorder(),
              child: SizedBox.square(
                dimension: t.space.touchTarget,
                child: selected
                    ? Icon(
                        Icons.check,
                        color: IconPalette.foreground(option.color),
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Catalog extends StatefulWidget {
  const _Catalog({
    required this.iconKey,
    required this.enabled,
    required this.select,
  });
  final String iconKey;
  final bool enabled;
  final ValueChanged<String> select;
  @override
  State<_Catalog> createState() => _CatalogState();
}

class _CatalogState extends State<_Catalog> {
  late String group =
      IconRegistry.groups.entries
          .where((e) => e.value.contains(widget.iconKey))
          .firstOrNull
          ?.key ??
      IconRegistry.groups.keys.first;
  String query = '';
  @override
  Widget build(BuildContext context) {
    final space = Theme.of(context).extension<AppTokens>()!.space;
    final keys = query.isEmpty
        ? IconRegistry.groups[group]!
        : IconRegistry.icons.keys.where(
            (id) => [
              id,
              IconRegistry.label(id),
              IconRegistry.label(id).tr,
            ].join(' ').toLowerCase().contains(query),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          enabled: widget.enabled,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            labelText: 'Search icons'.tr,
          ),
          onChanged: (value) =>
              setState(() => query = value.trim().toLowerCase()),
        ),
        if (query.isEmpty)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final key in IconRegistry.groups.keys)
                  Padding(
                    padding: EdgeInsetsDirectional.only(end: space.xs),
                    child: ChoiceChip(
                      label: Text(key.tr),
                      selected: group == key,
                      onSelected: widget.enabled
                          ? (_) => setState(() => group = key)
                          : null,
                    ),
                  ),
              ],
            ),
          ),
        if (keys.isEmpty) Text('No icons found'.tr),
        Wrap(
          spacing: space.xs,
          runSpacing: space.xs,
          children: [
            for (final key in keys)
              _IconOption(
                optionKey: key,
                selected: widget.iconKey == key,
                enabled: widget.enabled,
                onTap: () => widget.select(key),
              ),
          ],
        ),
      ],
    );
  }
}
