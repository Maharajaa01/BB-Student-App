import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../api/api_exception.dart';
import '../data/cached.dart';
import '../data/providers.dart';
import '../utils/formatters.dart';
import 'context_ext.dart';

/// Shimmering placeholder blocks while the first load runs.
class ShimmerLoader extends StatefulWidget {
  const ShimmerLoader({super.key, this.blocks = const [120, 88, 88, 160]});

  /// Heights of the placeholder cards.
  final List<double> blocks;

  @override
  State<ShimmerLoader> createState() => _ShimmerLoaderState();
}

class _ShimmerLoaderState extends State<ShimmerLoader> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1300))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = context.appColors.hairline;
    final highlight = Color.lerp(base, context.appColors.cardBackground, 0.7)!;
    return Semantics(
      label: context.l10n.loading,
      liveRegion: true,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value;
          return ShaderMask(
            blendMode: BlendMode.srcATop,
            shaderCallback: (rect) => LinearGradient(
              colors: [base, highlight, base],
              stops: const [0.25, 0.5, 0.75],
              begin: Alignment(-1.5 + 3 * t, -0.2),
              end: Alignment(-0.5 + 3 * t, 0.2),
            ).createShader(rect),
            child: Column(
              children: [
                for (final h in widget.blocks)
                  Container(
                    height: h,
                    margin: const EdgeInsets.only(bottom: Spacing.md),
                    decoration: BoxDecoration(color: base, borderRadius: BorderRadius.circular(Radii.card)),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.message, this.icon = Icons.inbox_outlined, this.action});

  final String message;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.xl, horizontal: Spacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(color: context.palette.tint(context.palette.primary), shape: BoxShape.circle),
            child: Icon(icon, size: 36, color: context.palette.ink(context.palette.primary)),
          ),
          const SizedBox(height: Spacing.md),
          Text(message, textAlign: TextAlign.center, style: context.text.bodyLarge),
          if (action != null) ...[const SizedBox(height: Spacing.md), action!],
        ],
      ),
    );
  }
}

class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.error, required this.onRetry});

  final Object? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final offline = error is ApiException && (error! as ApiException).isNetwork;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.xl, horizontal: Spacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: context.palette.tint(offline ? context.palette.textSecondary : context.palette.orange),
              shape: BoxShape.circle,
            ),
            child: Icon(
              offline ? Icons.wifi_off_rounded : Icons.error_outline_rounded,
              size: 36,
              color: offline ? context.palette.textSecondary : context.palette.ink(context.palette.orange),
            ),
          ),
          const SizedBox(height: Spacing.md),
          Text(context.errorText(error), textAlign: TextAlign.center, style: context.text.bodyLarge),
          const SizedBox(height: Spacing.md),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(context.l10n.retry),
          ),
        ],
      ),
    );
  }
}

/// "Updated 7:42 PM" when the screen shows a saved copy, or the refresh failed.
class UpdatedAtBanner extends StatelessWidget {
  const UpdatedAtBanner({super.key, required this.cached});

  final Cached<Object?> cached;

  @override
  Widget build(BuildContext context) {
    if (!cached.isStale) return const SizedBox.shrink();
    final at = cached.fetchedAt;
    final now = DateTime.now();
    final sameDay = at.year == now.year && at.month == now.month && at.day == now.day;
    final when = sameDay ? Fmt.timeOfInstant(at) : Fmt.dateTime(at);
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: Spacing.sm),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: context.colors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(100),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.history_rounded, size: 14, color: context.appColors.textSecondary),
              const SizedBox(width: 4),
              Text(
                context.l10n.updatedAt(when),
                style: context.text.labelSmall?.copyWith(color: context.appColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Slim "You're offline" strip at the top of the tabs.
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offline = ref.watch(offlineProvider).value ?? false;
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      child: offline
          ? Semantics(
              liveRegion: true,
              child: Container(
                width: double.infinity,
                color: context.colors.inverseSurface,
                padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: 6),
                child: Row(
                  children: [
                    Icon(Icons.wifi_off_rounded, size: 16, color: context.colors.onInverseSurface),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        context.l10n.offlineBanner,
                        style: context.text.labelMedium?.copyWith(color: context.colors.onInverseSurface),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : const SizedBox(width: double.infinity),
    );
  }
}

/// Loading / error / data for a cached screen, with pull-to-refresh.
///
/// [builder] returns the slivers or children for the loaded data; the body
/// is a ListView so pull-to-refresh works even when content is short.
class CachedBody<T> extends StatelessWidget {
  const CachedBody({
    super.key,
    required this.value,
    required this.onRefresh,
    required this.builder,
    this.header,
    this.loading,
    this.padding = const EdgeInsets.fromLTRB(Spacing.screen, Spacing.sm, Spacing.screen, Spacing.xl),
  });

  final AsyncValue<Cached<T>> value;
  final Future<void> Function() onRefresh;
  final List<Widget> Function(BuildContext context, T data) builder;

  /// Shown above the content in every state (e.g. the child switcher).
  final Widget? header;
  final Widget? loading;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final cached = value.value;
    final List<Widget> children;
    if (cached != null) {
      children = [UpdatedAtBanner(cached: cached), ...builder(context, cached.data)];
    } else if (value.hasError) {
      children = [ErrorState(error: value.error, onRetry: onRefresh)];
    } else {
      children = [loading ?? const ShimmerLoader()];
    }
    return RefreshIndicator.adaptive(
      onRefresh: onRefresh,
      child: ListView(
        padding: padding,
        physics: const AlwaysScrollableScrollPhysics(),
        children: [?header, ...children],
      ),
    );
  }
}
