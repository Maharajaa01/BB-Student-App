import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/endpoints.dart';
import '../../../core/data/cached.dart';
import '../../../core/data/endpoint_notifier.dart';
import '../data/rank_models.dart';

/// The server ranks a week (Monday to Sunday, the default) or a month.
enum RankPeriod { week, month }

/// `key` is the week's Monday (ISO) or the month ("2026-12"); null means the
/// current one (for a week, the server falls back to last week when nothing is
/// graded yet).
typedef RankArg = ({String student, RankPeriod period, String? key});

/// Class rank and toppers on VLP points.
final rankProvider = AsyncNotifierProvider.family<EndpointNotifier<RankData>, Cached<RankData>, RankArg>(
  (a) => EndpointNotifier(
    Endpoints.rank,
    RankData.fromJson,
    student: a.student,
    month: a.period == RankPeriod.month ? a.key : null,
    extra: {
      'period': a.period.name,
      if (a.period == RankPeriod.week && a.key != null) 'week': a.key!,
    },
  ),
);
