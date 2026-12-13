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
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300))
    ..repeat();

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

/// Nothing to show: an open exercise book with the section's icon on the
/// page, and a line saying why. Drawn, not an asset, so it follows the theme.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.message, this.icon = Icons.inbox_rounded, this.action});

  final String message;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.xl, horizontal: Spacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: SizedBox(
              width: 132,
              height: 96,
              child: CustomPaint(
                painter: _NotebookPainter(
                  cover: p.primary,
                  page: p.surface,
                  rule: p.blue.withValues(alpha: p.isDark ? 0.28 : 0.22),
                  margin: p.red.withValues(alpha: 0.45),
                  edge: p.hairline,
                  shadow: p.shadow.withValues(alpha: p.isDark ? 0.4 : 0.08),
                ),
                child: Align(
                  alignment: const Alignment(0.42, 0.05),
                  child: Icon(icon, size: 30, color: p.ink(p.primary).withValues(alpha: 0.75)),
                ),
              ),
            ),
          ),
          const SizedBox(height: Spacing.md),
          Text(message, textAlign: TextAlign.center, style: context.text.bodyLarge),
          if (action != null) ...[const SizedBox(height: Spacing.md), action!],
        ],
      ),
    );
  }
}

/// An open, ruled exercise book seen from above: two pages on a cover, a red
/// margin line on the left page and blue rules on both.
class _NotebookPainter extends CustomPainter {
  const _NotebookPainter({
    required this.cover,
    required this.page,
    required this.rule,
    required this.margin,
    required this.edge,
    required this.shadow,
  });

  final Color cover;
  final Color page;
  final Color rule;
  final Color margin;
  final Color edge;
  final Color shadow;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final mid = w / 2;

    // Shadow and cover.
    canvas.drawRRect(RRect.fromLTRBR(4, 8, w - 4, h, const Radius.circular(10)), Paint()..color = shadow);
    canvas.drawRRect(RRect.fromLTRBR(2, 4, w - 2, h - 4, const Radius.circular(9)), Paint()..color = cover);

    // Pages, each a little lifted at the outer corner.
    final pagePaint = Paint()..color = page;
    final edgePaint = Paint()
      ..color = edge
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final left = Path()
      ..moveTo(mid, 6)
      ..quadraticBezierTo(mid * 0.55, 0, 8, 4)
      ..lineTo(8, h - 10)
      ..quadraticBezierTo(mid * 0.55, h - 14, mid, h - 8)
      ..close();
    final right = Path()
      ..moveTo(mid, 6)
      ..quadraticBezierTo(mid * 1.45, 0, w - 8, 4)
      ..lineTo(w - 8, h - 10)
      ..quadraticBezierTo(mid * 1.45, h - 14, mid, h - 8)
      ..close();
    for (final page in [left, right]) {
      canvas.drawPath(page, pagePaint);
      canvas.drawPath(page, edgePaint);
    }

    // Rules, then the red margin on the left page.
    final rules = Paint()
      ..color = rule
      ..strokeWidth = 1;
    for (var y = 20.0; y < h - 14; y += 10) {
      canvas.drawLine(Offset(14, y), Offset(mid - 5, y + 1), rules);
      canvas.drawLine(Offset(mid + 5, y + 1), Offset(w - 14, y), rules);
    }
    canvas.drawLine(
      const Offset(22, 8),
      Offset(22, h - 12),
      Paint()
        ..color = margin
        ..strokeWidth = 1.2,
    );

    // The fold.
    canvas.drawLine(
      Offset(mid, 6),
      Offset(mid, h - 8),
      Paint()
        ..color = edge
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_NotebookPainter old) =>
      old.cover != cover ||
      old.page != page ||
      old.rule != rule ||
      old.margin != margin ||
      old.edge != edge ||
      old.shadow != shadow;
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
    final items = [?header, ...children];
    // Inside a NestedScrollView (Academics) the list starts below the
    // pinned header instead of sliding under it.
    final nested = context.findAncestorWidgetOfExactType<NestedScrollView>() != null;
    return RefreshIndicator.adaptive(
      onRefresh: onRefresh,
      child: nested
          ? CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverOverlapInjector(handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context)),
                SliverPadding(padding: padding, sliver: SliverList.list(children: items)),
              ],
            )
          : ListView(
              padding: padding,
              physics: const AlwaysScrollableScrollPhysics(),
              children: items,
            ),
    );
  }
}
