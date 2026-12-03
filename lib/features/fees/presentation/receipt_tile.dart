import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:open_filex/open_filex.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/context_ext.dart';
import '../application/fees_providers.dart';
import '../data/fees_models.dart';

class ReceiptTile extends ConsumerStatefulWidget {
  const ReceiptTile({super.key, required this.receipt});

  final Receipt receipt;

  @override
  ConsumerState<ReceiptTile> createState() => _ReceiptTileState();
}

class _ReceiptTileState extends ConsumerState<ReceiptTile> {
  double? _progress;
  bool _busy = false;

  Future<void> _download() async {
    final l = context.l10n;
    setState(() {
      _busy = true;
      _progress = null;
    });
    try {
      final file = await ref.read(receiptDownloaderProvider).download(
            widget.receipt,
            onProgress: (p) => mounted ? setState(() => _progress = p) : null,
          );
      if (mounted) await _showActions(file);
    } on ApiException catch (e) {
      if (!mounted) return;
      context.showSnack(
        e.kind == ApiErrorKind.forbidden || e.kind == ApiErrorKind.notFound
            ? l.receiptNotAvailable
            : context.errorText(e),
      );
    } catch (_) {
      if (mounted) context.showSnack(l.errorGeneric);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _showActions(File file) async {
    final l = context.l10n;
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Spacing.lg, 0, Spacing.lg, Spacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.receiptSaved, style: ctx.text.titleLarge),
              const SizedBox(height: 4),
              Text(widget.receipt.fileName, style: ctx.text.bodySmall),
              const SizedBox(height: Spacing.lg),
              FilledButton.icon(
                icon: const Icon(Icons.open_in_new_rounded),
                label: Text(l.open),
                onPressed: () async {
                  Navigator.of(ctx).pop();
                  final result = await OpenFilex.open(file.path, type: 'application/pdf');
                  if (result.type != ResultType.done && mounted) context.showSnack(l.noPdfViewer);
                },
              ),
              const SizedBox(height: Spacing.sm),
              OutlinedButton.icon(
                icon: const Icon(Icons.ios_share_rounded),
                label: Text(l.share),
                onPressed: () {
                  Navigator.of(ctx).pop();
                  SharePlus.instance.share(
                    ShareParams(
                      files: [XFile(file.path, mimeType: 'application/pdf')],
                      title: widget.receipt.fileName,
                      sharePositionOrigin: origin,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final r = widget.receipt;
    final details = [
      Fmt.date(r.date),
      if (r.paymentMethod != null) r.paymentMethod!,
    ].join(' · ');
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(Fmt.money(r.amount), style: context.text.titleLarge),
                Text(l.receiptNo(r.receiptNo), style: context.text.labelMedium),
                Text(details, style: context.text.bodySmall),
                if (r.months.isNotEmpty)
                  Text(l.forMonths(r.months.join(', ')), style: context.text.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (_busy)
            Padding(
              padding: const EdgeInsets.all(12),
              child: SizedBox.square(
                dimension: 28,
                child: CircularProgressIndicator(value: _progress, strokeWidth: 3),
              ),
            )
          else
            IconButton.filledTonal(
              tooltip: l.downloadReceipt,
              onPressed: r.download == null ? null : _download,
              icon: const Icon(Icons.download_rounded),
            ),
        ],
      ),
    );
  }
}
