import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../cars/presentation/cars_provider.dart';
import '../maintenance/presentation/maintenance_provider.dart';
import '../settings/settings_provider.dart';
import '../settings/language_provider.dart';
import 'notification_service.dart';

/// بيتراقب من الـ AppShell: أي تغيير في العربيات أو السجلات أو الإعدادات = إعادة جدولة التذكيرات.
final reminderSyncProvider = FutureProvider<void>((ref) async {
  final cars = await ref.watch(carsProvider.future);
  final all = await ref.watch(allRecordsProvider.future);
  final settings = ref.watch(settingsProvider);
  final language = ref.watch(languageProvider);
  try {
    await NotificationService.instance.sync(cars, all, settings, languageCode: language);
  } catch (e) {
    debugPrint('Reminder sync failed: $e');
  }
});
