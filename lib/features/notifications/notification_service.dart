import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../cars/domain/car.dart';
import '../maintenance/domain/maintenance_record.dart';
import '../maintenance/domain/usage.dart';
import '../settings/settings_provider.dart';

class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  bool get ready => _ready;
  String? lastError;

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'maintenance',
      'Maintenance reminders',
      channelDescription: 'Reminders for upcoming car maintenance',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  Future<void> init() async {
    if (kIsWeb) {
      lastError = 'Notifications are not supported on Web. Run the app on an Android phone or emulator.';
      return;
    }
    try {
      tzdata.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('Africa/Cairo'));
      await _plugin.initialize(
        const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')),
      );
      await _android?.createNotificationChannel(const AndroidNotificationChannel(
        'maintenance',
        'Maintenance reminders',
        description: 'Reminders for upcoming car maintenance',
        importance: Importance.high,
      ));
      _ready = true;
      lastError = null;
    } catch (e) {
      lastError = 'Init failed: $e';
      debugPrint(lastError);
    }
  }

  Future<bool> requestPermission() async {
    if (!_ready) return false;
    return await _android?.requestNotificationsPermission() ?? true;
  }

  /// رسالة قابلة للعرض للمستخدم بتقول إيه اللي حصل (أو ليه فشل).
  Future<String?> _precheck({String languageCode = 'en'}) async {
    final ar = languageCode == 'ar';
    if (!_ready) return ar ? 'الإشعارات غير مهيأة.' : lastError ?? 'Notifications are not initialized.';
    final enabled = await _android?.areNotificationsEnabled() ?? true;
    if (!enabled) {
      return ar ? 'الإشعارات محظورة. فعّلها من إعدادات Android > التطبيقات > AutoCare AI > الإشعارات.' : 'Notifications are blocked. Enable them in Android Settings > Apps > AutoCare AI > Notifications.';
    }
    return null;
  }

  Future<String> showTest({String languageCode = 'en'}) async {
    final ar = languageCode == 'ar';
    final err = await _precheck(languageCode: languageCode);
    if (err != null) return err;
    await _plugin.show(0, 'AutoCare AI', ar ? 'التذكيرات تعمل. سنخبرك قبل موعد كل صيانة.' : 'Reminders are working. We will notify you before each service.', _details);
    return ar ? 'تم إرسال إشعار تجريبي.' : 'Test notification sent.';
  }

  /// إشعار مجدول بعد [seconds] ثانية. اقفل التطبيق بعد الضغط عشان تتأكد إن الجدولة شغالة.
  Future<String> scheduleTest({int seconds = 60, String languageCode = 'en'}) async {
    final ar = languageCode == 'ar';
    final err = await _precheck(languageCode: languageCode);
    if (err != null) return err;
    final canExact = await _android?.canScheduleExactNotifications() ?? false;
    final when = tz.TZDateTime.now(tz.local).add(Duration(seconds: seconds));
    await _plugin.zonedSchedule(
      9999,
      'AutoCare AI',
      ar ? 'إشعار تجريبي مجدول.' : 'Scheduled test notification.',
      when,
      _details,
      androidScheduleMode: canExact ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
    return canExact
        ? (ar ? 'تمت الجدولة بعد $seconds ثانية. أغلق التطبيق وانتظر.' : 'Scheduled in $seconds seconds. Close the app and wait.')
        : (ar ? 'تمت الجدولة؛ قد يصل الإشعار متأخرًا بضع دقائق.' : 'Scheduled (inexact mode): may arrive a few minutes late.');
  }

  Future<int> pendingCount() async {
    if (!_ready) return 0;
    return (await _plugin.pendingNotificationRequests()).length;
  }

  int _id(String carId, MaintenanceType t) => (carId.hashCode & 0x7FFFFFF) * 10 + t.index + 1;

  tz.TZDateTime _at9(DateTime d) {
    var t = tz.TZDateTime(tz.local, d.year, d.month, d.day, 9);
    if (!t.isAfter(tz.TZDateTime.now(tz.local))) t = t.add(const Duration(days: 1));
    return t;
  }

  Future<void> _schedule(int id, String title, String body, tz.TZDateTime when, {required bool weekly}) {
    return _plugin.zonedSchedule(uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      id,
      title,
      body,
      when,
      _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: weekly ? DateTimeComponents.dayOfWeekAndTime : null,
    );
  }

  String _arabicType(MaintenanceType type) => switch (type) {
        MaintenanceType.oil => 'زيت المحرك',
        MaintenanceType.filter => 'فلتر الهواء',
        MaintenanceType.brakes => 'تيل الفرامل',
        MaintenanceType.tires => 'الإطارات',
        MaintenanceType.battery => 'البطارية',
      };

  /// أول موعد أسبوعي الساعة 9: بعد [anchor] بأسبوع (يوم التنبيه الأول نفسه هو "اليوم صفر"),
  /// وبنفس اليوم من الأسبوع، فمبيتغيرش كل ما التطبيق يتفتح.
  tz.TZDateTime _weeklyAfter(DateTime anchor) {
    final now = tz.TZDateTime.now(tz.local);
    var n = 1;
    var t = tz.TZDateTime(tz.local, anchor.year, anchor.month, anchor.day + 7, 9);
    while (!t.isAfter(now)) {
      n++;
      t = tz.TZDateTime(tz.local, anchor.year, anchor.month, anchor.day + 7 * n, 9);
    }
    return t;
  }

  /// بيلغي كل التذكيرات ويجدولها من الأول حسب البيانات الحالية.
  /// - الحالة "قريبًا" أو "متأخر" (أو الموعد المتوقع جوه leadDays): إشعار **فوري** مرة واحدة،
  ///   وبعده تذكير أسبوعي الساعة 9 لحد ما تسجّل الصيانة.
  /// - لو اتحول من "قريبًا" لـ "متأخر": إشعار فوري تاني.
  /// - لو الموعد بعيد: إشعار واحد قبل الموعد بـ leadDays الساعة 9 صباحًا.
  Future<void> sync(List<Car> cars, List<MaintenanceRecord> all, AppSettings s, {String languageCode = 'en'}) async {
    if (!_ready) return;
    await _plugin.cancelAll();
    if (!s.notificationsEnabled) return;
    final ar = languageCode == 'ar';
    final now = DateTime.now();
    final prefs = await SharedPreferences.getInstance();
    final canShow = await _android?.areNotificationsEnabled() ?? true;
    final activeKeys = <String>{};

    for (final car in cars) {
      final recs = all.where((r) => r.carId == car.id).toList();
      final kmPerDay = avgKmPerDay(car, recs);
      for (final type in MaintenanceType.values) {
        final ofType = recs.where((r) => r.type == type).toList()..sort((a, b) => b.date.compareTo(a.date));
        if (ofType.isEmpty) continue;
        final last = ofType.first;
        final due = computeNextDue(type: type, last: last, currentKm: car.odometerKm, now: now)!;
        final est = estimatedDueDate(due, kmPerDay: kmPerDay, now: now);
        final typeLabel = ar ? _arabicType(type) : type.label;
        final title = '${car.title}: $typeLabel';
        final id = _id(car.id, type);

        // المفتاح بيتغير أول ما تسجّل صيانة جديدة، فالتنبيه بيبدأ من الصفر.
        final key = 'alert_${car.id}_${type.name}_${last.id}';
        activeKeys.add(key);
        final stored = prefs.getString(key)?.split('|');
        final prevLevel = stored?.first;
        final prevAt = (stored != null && stored.length > 1) ? DateTime.tryParse(stored[1]) : null;

        final overdue = due.status == DueStatus.overdue;
        final alert = due.status != DueStatus.ok || !est.isAfter(now.add(Duration(days: s.leadDays)));

        if (!alert) {
          // موعد بعيد: إشعار واحد قبل الموعد.
          final when = _at9(est.subtract(Duration(days: s.leadDays)));
          await _schedule(id, title,
              ar ? 'موعد الصيانة بعد ${s.leadDays} أيام تقريبًا.' : 'Service is due in about ${s.leadDays} days.',
              when,
              weekly: false);
          await prefs.setString(key, 'scheduled|${when.toIso8601String()}');
          continue;
        }

        final level = overdue ? 'overdue' : 'soon';
        final body = overdue
            ? (ar ? 'موعد الصيانة متأخر. يُرجى حجز موعد للصيانة.' : 'Service is overdue. Please book a service.')
            : (ar
                ? 'موعد الصيانة قرب: متبقي ${due.remainingKm} كم أو ${due.remainingDays} يوم تقريبًا.'
                : 'Service due soon: about ${due.remainingKm} km or ${due.remainingDays} days left.');

        // اتبلّغ قبل كده؟ (نفس المستوى، أو متأخر، أو إشعار مجدول جه وقته)
        final scheduledFired = prevLevel == 'scheduled' && prevAt != null && !prevAt.isAfter(now);
        final alreadyNotified = prevLevel == level || prevLevel == 'overdue' || (scheduledFired && level == 'soon');

        DateTime anchor;
        if (alreadyNotified) {
          anchor = prevAt ?? now;
          if (scheduledFired) await prefs.setString(key, 'soon|${prevAt!.toIso8601String()}');
        } else {
          anchor = now;
          if (canShow) {
            await _plugin.show(id, title, body, _details);
            await prefs.setString(key, '$level|${now.toIso8601String()}');
          }
        }

        await _schedule(id, title, body, _weeklyAfter(anchor), weekly: true);
      }
    }

    // نظّف حالات التنبيه القديمة (صيانة اتسجلت أو عربية اتمسحت).
    for (final k in prefs.getKeys().where((k) => k.startsWith('alert_') && !activeKeys.contains(k))) {
      await prefs.remove(k);
    }
  }
}