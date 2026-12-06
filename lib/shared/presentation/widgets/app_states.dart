// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:rasid/core/theme/app_tokens.dart';
import 'package:rasid/shared/presentation/widgets/app_controls.dart';

AppTokens _tokens(BuildContext context) =>
    Theme.of(context).extension<AppTokens>()!;

/// Empty list guidance with one action and optional illustration.
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
    this.illustration,
    super.key,
  });
  final String title, message, actionLabel;
  final VoidCallback onAction;
  final Widget? illustration;
  @override
  Widget build(BuildContext context) {
    final t = _tokens(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ?illustration,
        Text(title, style: t.text.headingM, textAlign: TextAlign.center),
        SizedBox(height: t.space.sm),
        Text(message, style: t.text.bodyM, textAlign: TextAlign.center),
        SizedBox(height: t.space.md),
        AppButton(label: actionLabel, onPressed: onAction),
      ],
    );
  }
}

/// A recoverable error with a descriptive message and retry action.
class ErrorState extends StatelessWidget {
  const ErrorState({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
    super.key,
  });
  final String message, retryLabel;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) {
    final t = _tokens(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.error_outline, color: t.color.error),
        Text(message, style: t.text.bodyM),
        AppButton(label: retryLabel, onPressed: onRetry),
      ],
    );
  }
}

enum SkeletonShape { card, row, donut }

/// A loading placeholder. Shimmer stops when reduced motion is requested or the subtree is off-screen.
class LoadingSkeleton extends StatefulWidget {
  const LoadingSkeleton({required this.shape, super.key});
  final SkeletonShape shape;
  @override
  State<LoadingSkeleton> createState() => _LoadingSkeletonState();
}

class _LoadingSkeletonState extends State<LoadingSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller = AnimationController(vsync: this);
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = MotionConfig.of(context);
    controller.duration = motion.motion.shimmer;
    if (motion.enableLooping && TickerMode.of(context)) {
      controller.repeat();
    } else {
      controller.stop();
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = _tokens(context);
    final height = switch (widget.shape) {
      SkeletonShape.card => t.space.buttonLarge * 2,
      SkeletonShape.row => t.space.touchTarget,
      SkeletonShape.donut => t.space.buttonLarge * 2,
    };
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) => Container(
        height: height,
        width: widget.shape == SkeletonShape.donut ? height : double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional(-2 + controller.value * 4, 0),
            end: AlignmentDirectional(-1 + controller.value * 4, 0),
            colors: [
              t.color.skeletonBase,
              t.color.skeletonHighlight,
              t.color.skeletonBase,
            ],
          ),
          borderRadius: BorderRadius.circular(
            widget.shape == SkeletonShape.donut ? t.radius.full : t.radius.md,
          ),
        ),
      ),
    );
  }
}

/// A horizontally scrolling set of selectable filters.
class AppFilterChips<T> extends StatelessWidget {
  const AppFilterChips({
    required this.options,
    required this.selected,
    required this.onChanged,
    super.key,
  });
  final Map<T, String> options;
  final Set<T> selected;
  final void Function(T value, bool selected) onChanged;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final option in options.entries)
          Padding(
            padding: EdgeInsetsDirectional.only(end: _tokens(context).space.sm),
            child: FilterChip(
              label: Text(option.value),
              selected: selected.contains(option.key),
              onSelected: (selected) => onChanged(option.key, selected),
            ),
          ),
      ],
    ),
  );
}

/// Screen scaffold with a collapsing title and optional action slots.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    required this.title,
    required this.children,
    this.actions,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.scrollController,
    super.key,
  });
  final String title;
  final List<Widget> children;
  final List<Widget>? actions;
  final Widget? floatingActionButton, bottomNavigationBar;
  final ScrollController? scrollController;
  @override
  Widget build(BuildContext context) {
    final t = _tokens(context);
    return Scaffold(
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
      body: CustomScrollView(
        controller: scrollController,
        slivers: [
          SliverAppBar.large(title: Text(title), actions: actions),
          SliverPadding(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: t.space.screen,
            ),
            sliver: SliverList.list(children: children),
          ),
        ],
      ),
    );
  }
}
