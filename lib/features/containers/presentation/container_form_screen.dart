// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rasid/core/constants/app_constants.dart';
import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/icons/icon_palette.dart';
import 'package:rasid/core/icons/icon_registry.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/strings/app_strings.dart';
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/core/theme/app_tokens.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/container_repository.dart';
import 'package:rasid/features/containers/presentation/container_form_controller.dart';
import 'package:rasid/shared/presentation/widgets/app_controls.dart';
import 'package:rasid/shared/presentation/widgets/icon_color_picker.dart';

/// A pushed form. The edit route loads both the container and opening entry.
class ContainerFormScreen extends ConsumerStatefulWidget {
  const ContainerFormScreen({
    this.initialContainer,
    this.initialOpening,
    super.key,
  }) : assert((initialContainer == null) == (initialOpening == null));
  final MoneyContainer? initialContainer;
  final Money? initialOpening;

  @override
  ConsumerState<ContainerFormScreen> createState() =>
      _ContainerFormScreenState();
}

class _ContainerFormScreenState extends ConsumerState<ContainerFormScreen> {
  late final TextEditingController _name;
  late final TextEditingController _description;
  late final TextEditingController _opening;
  late final String _initialOpening;
  late String _icon, _color;
  late ContainerType _type;
  late bool _allowNegative, _includeInTotal;
  String? _nameError, _descriptionError, _openingError, _saveError;

  @override
  void initState() {
    super.initState();
    final details = widget.initialContainer?.details;
    _name = TextEditingController(text: details?.name ?? '');
    _description = TextEditingController(text: details?.description ?? '');
    _initialOpening = formatContainerOpening(
      widget.initialOpening ?? Money.zero,
    );
    _opening = TextEditingController(text: _initialOpening)
      ..addListener(_onOpeningChanged);
    _icon = details?.icon ?? IconRegistry.fallbackKey;
    _color = details?.color ?? IconPalette.options.first.hex;
    _type = details?.type ?? ContainerType.cash;
    _allowNegative = details?.allowNegative ?? false;
    _includeInTotal = details?.includeInTotal ?? true;
  }

  void _onOpeningChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _opening.removeListener(_onOpeningChanged);
    _opening.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _nameError = null;
      _descriptionError = null;
      _openingError = null;
      _saveError = null;
    });
    final old = widget.initialContainer?.details;
    final result = await ref
        .read(containerFormControllerProvider.notifier)
        .submit(
          id: widget.initialContainer?.id,
          details: ContainerDetails(
            name: _name.text,
            description: _description.text.trim().isEmpty
                ? null
                : _description.text.trim(),
            icon: _icon,
            color: _color,
            type: _type,
            currency: old?.currency ?? AppConstants.defaultCurrency,
            allowNegative: _allowNegative,
            includeInTotal: _includeInTotal,
          ),
          openingText: _opening.text,
        );
    if (!mounted) return;
    if (result.succeeded) {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/home');
      }
      return;
    }
    setState(() {
      switch (result.error) {
        case ContainerFormError.nameRequired:
          _nameError = AppStrings.containerNameRequired.tr;
        case ContainerFormError.nameTooLong:
          _nameError = AppStrings.containerNameTooLong.tr;
        case ContainerFormError.descriptionTooLong:
          _descriptionError = AppStrings.containerDescriptionTooLong.tr;
        case ContainerFormError.invalidOpening:
          _openingError = AppStrings.containerOpeningInvalid.tr;
        case ContainerFormError.alreadySubmitting:
          break;
        case null:
          switch (result.failure) {
            case DuplicateContainerNameFailure():
              _nameError = AppStrings.containerNameDuplicate.tr;
            case ValidationFailure():
              _saveError = AppStrings.containerBalanceInvalid.tr;
            case ArchivedContainerFailure():
              _saveError = AppStrings.containerArchivedError.tr;
            case NotFoundFailure():
              _saveError = AppStrings.containerNotFound.tr;
            default:
              _saveError = AppStrings.containerSaveError.tr;
          }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppTokens>()!;
    final submitting =
        ref.watch(containerFormControllerProvider).value ?? false;
    final enabled = !submitting;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initialContainer == null
              ? AppStrings.createContainer.tr
              : AppStrings.editContainer.tr,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsetsDirectional.all(tokens.space.screen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                key: const ValueKey('container-name'),
                label: AppStrings.containerName.tr,
                controller: _name,
                error: _nameError,
                enabled: enabled,
              ),
              SizedBox(height: tokens.space.md),
              DropdownButtonFormField<ContainerType>(
                initialValue: _type,
                decoration: InputDecoration(
                  labelText: AppStrings.containerType.tr,
                ),
                items: [
                  DropdownMenuItem(
                    value: ContainerType.cash,
                    child: Text(AppStrings.containerTypeCash.tr),
                  ),
                  DropdownMenuItem(
                    value: ContainerType.bank,
                    child: Text(AppStrings.containerTypeBank.tr),
                  ),
                  DropdownMenuItem(
                    value: ContainerType.card,
                    child: Text(AppStrings.containerTypeCard.tr),
                  ),
                  DropdownMenuItem(
                    value: ContainerType.mobileWallet,
                    child: Text(AppStrings.containerTypeMobileWallet.tr),
                  ),
                  DropdownMenuItem(
                    value: ContainerType.savings,
                    child: Text(AppStrings.containerTypeSavings.tr),
                  ),
                  DropdownMenuItem(
                    value: ContainerType.other,
                    child: Text(AppStrings.containerTypeOther.tr),
                  ),
                ],
                onChanged: enabled
                    ? (value) {
                        if (value != null) setState(() => _type = value);
                      }
                    : null,
              ),
              SizedBox(height: tokens.space.md),
              TextField(
                key: const ValueKey('container-opening'),
                controller: _opening,
                enabled: enabled,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: InputDecoration(
                  labelText: AppStrings.openingBalance.tr,
                  errorText: _openingError,
                ),
              ),
              if (widget.initialContainer != null &&
                  _opening.text != _initialOpening)
                Padding(
                  padding: EdgeInsetsDirectional.only(top: tokens.space.sm),
                  child: Text(
                    AppStrings.openingBalanceWarning.tr,
                    style: tokens.text.bodyM.copyWith(
                      color: tokens.color.warning,
                    ),
                  ),
                ),
              SizedBox(height: tokens.space.md),
              AppTextField(
                label: AppStrings.containerDescription.tr,
                controller: _description,
                error: _descriptionError,
                enabled: enabled,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(AppStrings.allowNegative.tr),
                value: _allowNegative,
                onChanged: enabled
                    ? (value) => setState(() => _allowNegative = value)
                    : null,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(AppStrings.includeInTotal.tr),
                value: _includeInTotal,
                onChanged: enabled
                    ? (value) => setState(() => _includeInTotal = value)
                    : null,
              ),
              SizedBox(height: tokens.space.md),
              IconColorPicker(
                iconKey: _icon,
                colorHex: _color,
                enabled: enabled,
                onIconChanged: (value) => setState(() => _icon = value),
                onColorChanged: (value) => setState(() => _color = value),
              ),
              if (_saveError != null)
                Padding(
                  padding: EdgeInsetsDirectional.only(top: tokens.space.md),
                  child: Text(
                    _saveError!,
                    style: tokens.text.bodyM.copyWith(
                      color: tokens.color.error,
                    ),
                  ),
                ),
              SizedBox(height: tokens.space.lg),
              AppButton(
                key: const ValueKey('container-save'),
                label: AppStrings.save.tr,
                onPressed: enabled ? _save : null,
                isLoading: submitting,
                isFullWidth: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
