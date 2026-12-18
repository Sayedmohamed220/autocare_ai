import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers.dart';

class AppSettings {
  final bool notificationsEnabled;
  final int leadDays;
  const AppSettings({required this.notificationsEnabled, required this.leadDays});
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    final p = ref.read(sharedPrefsProvider);
    return AppSettings(
      notificationsEnabled: p.getBool('notif_enabled') ?? true,
      leadDays: p.getInt('lead_days') ?? 7,
    );
  }

  Future<void> setEnabled(bool v) async {
    await ref.read(sharedPrefsProvider).setBool('notif_enabled', v);
    state = AppSettings(notificationsEnabled: v, leadDays: state.leadDays);
  }

  Future<void> setLeadDays(int d) async {
    await ref.read(sharedPrefsProvider).setInt('lead_days', d);
    state = AppSettings(notificationsEnabled: state.notificationsEnabled, leadDays: d);
  }
}
