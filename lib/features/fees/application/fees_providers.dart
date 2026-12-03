import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/data/cached.dart';
import '../../../core/data/endpoint_notifier.dart';
import '../../../core/data/providers.dart';
import '../../../core/utils/json.dart';
import '../data/fees_models.dart';

final feesProvider = AsyncNotifierProvider.family<EndpointNotifier<FeesData>, Cached<FeesData>, String>(
  (student) => EndpointNotifier(Endpoints.fees, FeesData.fromJson, student: student),
);

/// All receipts, loaded a page at a time.
class ReceiptsState {
  const ReceiptsState({this.items = const [], this.loading = false, this.done = false, this.error});

  final List<Receipt> items;
  final bool loading;
  final bool done;
  final ApiException? error;

  ReceiptsState copyWith({List<Receipt>? items, bool? loading, bool? done, ApiException? error, bool clearError = false}) =>
      ReceiptsState(
        items: items ?? this.items,
        loading: loading ?? this.loading,
        done: done ?? this.done,
        error: clearError ? null : (error ?? this.error),
      );
}

final receiptsProvider =
    NotifierProvider.autoDispose.family<ReceiptsController, ReceiptsState, String>(ReceiptsController.new);

class ReceiptsController extends Notifier<ReceiptsState> {
  ReceiptsController(this.student);

  final String student;
  static const pageSize = 20;

  @override
  ReceiptsState build() {
    Future.microtask(loadMore);
    return const ReceiptsState(loading: true);
  }

  Future<void> refresh() async {
    state = const ReceiptsState(loading: true);
    await _load(0);
  }

  Future<void> loadMore() async {
    if (state.done || (state.loading && state.items.isNotEmpty)) return;
    await _load(state.items.length);
  }

  Future<void> _load(int start) async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      final json = await ref.read(apiClientProvider).get(Endpoints.receipts, query: {
        'student': student,
        'start': start,
        'limit': pageSize,
      });
      if (!ref.mounted) return;
      final page = Receipt.listFrom(J.of(json), 'receipts');
      // A receipt may shift pages if a new one is issued meanwhile; drop repeats.
      final seen = {for (final r in state.items) r.receiptNo};
      state = state.copyWith(
        items: start == 0 ? page : [...state.items, ...page.where((r) => !seen.contains(r.receiptNo))],
        loading: false,
        done: page.length < pageSize,
      );
    } on ApiException catch (e) {
      if (ref.mounted) state = state.copyWith(loading: false, error: e);
    }
  }
}

final receiptDownloaderProvider = Provider<ReceiptDownloader>(ReceiptDownloader.new);

/// Fetches a receipt PDF with the token and saves it in the app's documents folder.
class ReceiptDownloader {
  ReceiptDownloader(this._ref);

  final Ref _ref;

  Future<File> download(Receipt receipt, {void Function(double progress)? onProgress}) async {
    final url = receipt.download;
    if (url == null) throw const ApiException(ApiErrorKind.forbidden);
    final bytes = await _ref.read(apiClientProvider).getBytes(
      url,
      onProgress: (received, total) {
        if (total > 0) onProgress?.call(received / total);
      },
    );
    // A JSON error page instead of a PDF means the receipt is not available.
    if (bytes.length < 5 || String.fromCharCodes(bytes.take(4)) != '%PDF') {
      throw const ApiException(ApiErrorKind.forbidden);
    }
    final dir = await getApplicationDocumentsDirectory();
    final receipts = Directory('${dir.path}/receipts');
    if (!receipts.existsSync()) await receipts.create(recursive: true);
    final file = File('${receipts.path}/${receipt.fileName}');
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }
}
