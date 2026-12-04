import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/endpoints.dart';
import '../../../core/data/cached.dart';
import '../../../core/data/endpoint_notifier.dart';
import '../data/reached_home_models.dart';

final reachedHomeHistoryProvider = AsyncNotifierProvider.autoDispose
    .family<EndpointNotifier<ReachedHomeHistory>, Cached<ReachedHomeHistory>, StudentMonth>(
      (arg) => EndpointNotifier(
        Endpoints.reachedHomeHistory,
        ReachedHomeHistory.fromJson,
        student: arg.student,
        month: arg.month,
      ),
    );
