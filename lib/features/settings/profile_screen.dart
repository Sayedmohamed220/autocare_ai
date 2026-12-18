import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../core/app_localizations.dart';
import '../../core/widgets.dart';
import '../auth/auth_provider.dart';
import '../maintenance/presentation/maintenance_provider.dart';
import '../notifications/notification_service.dart';
import 'settings_provider.dart';
import 'language_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authRepositoryProvider).currentUser;
    final s = ref.watch(settingsProvider);
    final language = ref.watch(languageProvider);
    final settings = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Profile', 'الملف الشخصي'), style: TextStyle(fontWeight: FontWeight.w800, color: C.navy))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          AppCard(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: C.navy,
                  child: Text(
                    (user?.name.isNotEmpty ?? false) ? user!.name[0].toUpperCase() : '?',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user?.name ?? context.tr('Guest'),
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: C.navy)),
                      Text(user?.email ?? '', style: const TextStyle(fontSize: 12, color: C.muted)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.tr('Language', 'اللغة'), style: const TextStyle(fontSize: 14)),
              trailing: DropdownButton<String>(
                value: language,
                underline: const SizedBox.shrink(),
                items: [
                  DropdownMenuItem(value: 'en', child: Text(context.tr('English', 'الإنجليزية'))),
                  DropdownMenuItem(value: 'ar', child: Text(context.tr('Arabic', 'العربية'))),
                ],
                onChanged: (value) {
                  if (value != null) ref.read(languageProvider.notifier).setLanguage(value);
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.tr('Maintenance reminders', 'تذكيرات الصيانة'), style: TextStyle(fontSize: 14)),
                  value: s.notificationsEnabled,
                  onChanged: (v) async {
                    if (v) await NotificationService.instance.requestPermission();
                    await settings.setEnabled(v);
                  },
                ),
                const Divider(height: 1, color: C.line),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.tr('Remind me before', 'ذكّرني قبل الموعد بـ'), style: TextStyle(fontSize: 14)),
                  trailing: DropdownButton<int>(
                    value: s.leadDays,
                    underline: const SizedBox.shrink(),
                    items: [for (final d in const [3, 7, 14]) DropdownMenuItem(value: d, child: Text(context.isArabic ? '$d أيام' : '$d days'))],
                    onChanged: (v) {
                      if (v != null) settings.setLeadDays(v);
                    },
                  ),
                ),
                const Divider(height: 1, color: C.line),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.tr('Send a test notification', 'إرسال إشعار تجريبي'), style: TextStyle(fontSize: 14)),
                  trailing: const Icon(Icons.notifications_active_outlined, color: C.btn),
                  onTap: () async {
                    await NotificationService.instance.requestPermission();
                    final msg = await NotificationService.instance.showTest(languageCode: language);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
                    }
                  },
                ),
                const Divider(height: 1, color: C.line),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.tr('Schedule a test in 1 minute', 'جدولة إشعار تجريبي بعد دقيقة'), style: TextStyle(fontSize: 14)),
                  trailing: const Icon(Icons.schedule, color: C.btn),
                  onTap: () async {
                    await NotificationService.instance.requestPermission();
                    final msg = await NotificationService.instance.scheduleTest(seconds: 60, languageCode: language);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
                    }
                  },
                ),
                const Divider(height: 1, color: C.line),
                FutureBuilder<int>(
                  future: NotificationService.instance.pendingCount(),
                  builder: (_, snap) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(context.tr('Scheduled reminders', 'التذكيرات المجدولة'), style: TextStyle(fontSize: 14)),
                    trailing: Text('${snap.data ?? 0}', style: const TextStyle(color: C.muted)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () async {
              await ref.read(garageProvider).loadDemo();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.tr('Demo data loaded', 'تم تحميل البيانات التجريبية'))));
              }
            },
            child: Text(context.tr('Load demo data', 'تحميل بيانات تجريبية')),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () async {
              await ref.read(authRepositoryProvider).logOut();
              if (context.mounted) context.go('/login');
            },
            child: Text(context.tr('Log out', 'تسجيل الخروج')),
          ),
        ],
      ),
    );
  }
}
