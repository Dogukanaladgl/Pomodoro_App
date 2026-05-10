import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro_app/core/providers/storage_providers.dart';
import 'package:pomodoro_app/features/settings/models/user_settings.dart';

class UserSettingsNotifier extends Notifier<UserSettings> {
  @override
  UserSettings build() {
    final svc = ref.read(settingsStorageProvider);
    final sub = svc.watch().listen((_) {
      state = svc.get();
    });
    ref.onDispose(sub.cancel);
    return svc.get();
  }

  Future<void> set(UserSettings settings) async {
    final svc = ref.read(settingsStorageProvider);
    await svc.save(settings);
    state = settings;
  }

  Future<void> patch(UserSettings Function(UserSettings) fn) async {
    await set(fn(state));
  }
}

final userSettingsNotifierProvider =
    NotifierProvider<UserSettingsNotifier, UserSettings>(
  UserSettingsNotifier.new,
);
