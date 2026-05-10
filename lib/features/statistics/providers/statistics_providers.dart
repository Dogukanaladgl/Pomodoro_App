import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro_app/core/providers/storage_providers.dart';
import 'package:pomodoro_app/features/motivation/providers/focus_tree_provider.dart';
import 'package:pomodoro_app/features/statistics/services/statistics_service.dart';

final statisticsServiceProvider = Provider<StatisticsService>((ref) {
  ref.watch(sessionBoxWatchProvider);
  return StatisticsService(ref.read(sessionStorageProvider));
});
