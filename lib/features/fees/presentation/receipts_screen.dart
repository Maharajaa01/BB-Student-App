import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/context_ext.dart';
import '../../../core/widgets/states.dart';
import '../../../design/animations/entrance.dart';
import '../../home/application/children.dart';
import '../application/fees_providers.dart';
import 'receipt_tile.dart';

class ReceiptsScreen extends ConsumerWidget {
  const ReceiptsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final child = ref.watch(selectedChildProvider);
    return Scaffold(
      appBar: AppBar(title: Text(child == null ? l.receipts : l.receiptsFor(child.firstName))),
      body: child == null ? const SizedBox.shrink() : _List(student: child.id),
    );
  }
}

class _List extends ConsumerWidget {
  const _List({required this.student});

  final String student;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final s = ref.watch(receiptsProvider(student));
    final controller = ref.read(receiptsProvider(student).notifier);

    if (s.items.isEmpty) {
      return RefreshIndicator.adaptive(
        onRefresh: controller.refresh,
        child: ListView(
          padding: const EdgeInsets.all(Spacing.screen),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            if (s.loading)
              const ShimmerLoader(blocks: [88, 88, 88, 88])
            else if (s.error != null)
              ErrorState(error: s.error, onRetry: controller.refresh)
            else
              EmptyState(message: l.noReceipts, icon: Icons.receipt_long_outlined),
          ],
        ),
      );
    }

    return RefreshIndicator.adaptive(
      onRefresh: controller.refresh,
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.extentAfter < 400) controller.loadMore();
          return false;
        },
        child: ListView.separated(
          padding: const EdgeInsets.all(Spacing.screen),
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: s.items.length + 1,
          separatorBuilder: (_, _) => const SizedBox(height: Spacing.sm),
          itemBuilder: (context, i) {
            if (i < s.items.length) return Entrance(index: i, child: ReceiptTile(receipt: s.items[i]));
            if (s.loading) {
              return const Padding(
                padding: EdgeInsets.all(Spacing.md),
                child: Center(child: CircularProgressIndicator.adaptive()),
              );
            }
            if (s.error != null) {
              return Center(
                child: TextButton.icon(
                  onPressed: controller.loadMore,
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text(l.retry),
                ),
              );
            }
            return const SizedBox(height: Spacing.lg);
          },
        ),
      ),
    );
  }
}
