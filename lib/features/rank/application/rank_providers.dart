import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/endpoints.dart';
import '../../../core/data/cached.dart';
import '../../../core/data/endpoint_notifier.dart';
import '../data/rank_models.dart';

enum RankPeriod { month, year }

typedef RankArg = ({String student, RankPeriod period, String? month});

/// Class rank and toppers. `month` is only sent for [RankPeriod.month].
final rankProvider = AsyncNotifierProvider.family<EndpointNotifier<RankData>, Cached<RankData>, RankArg>(
  (a) => EndpointNotifier(
    Endpoints.rank,
    RankData.fromJson,
    student: a.student,
    month: a.period == RankPeriod.month ? a.month : null,
    extra: {'period': a.period.name},
  ),
);
