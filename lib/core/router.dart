import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/auth_screens.dart';
import '../features/cars/domain/car.dart';
import '../features/cars/presentation/add_car_screen.dart';
import '../features/cars/presentation/cars_screen.dart';
import '../features/expenses/expenses_screen.dart';
import '../features/maintenance/presentation/car_details_screen.dart';
import '../features/notifications/reminder_provider.dart';
import '../features/obd/obd_screen.dart';
import '../features/assistant/ai_assistant_screen.dart';
import '../features/settings/profile_screen.dart';
import 'theme.dart';
import 'app_localizations.dart';

final router = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
    GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
    GoRoute(path: '/signup', builder: (_, __) => const SignupScreen()),
    GoRoute(path: '/add', builder: (_, __) => const AddCarScreen()),
    GoRoute(path: '/edit', builder: (_, state) => AddCarScreen(car: state.extra as Car?)),
    GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
    ShellRoute(
      builder: (_, state, child) => AppShell(location: state.uri.path, child: child),
      routes: [
        GoRoute(path: '/cars', builder: (_, __) => const CarsScreen()),
        GoRoute(
          path: '/car/:id',
          builder: (_, state) => CarDetailsScreen(carId: state.pathParameters['id']!),
        ),
        GoRoute(path: '/expenses', builder: (_, __) => const ExpensesScreen()),
        GoRoute(path: '/obd', builder: (_, __) => const ObdScreen()),
        GoRoute(path: '/assistant', builder: (_, __) => const AiAssistantScreen()),
      ],
    ),
  ],
);

class AppShell extends ConsumerWidget {
  final Widget child;
  final String location;
  const AppShell({super.key, required this.child, required this.location});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(reminderSyncProvider); // بيعيد جدولة التذكيرات عند أي تغيير
    final index = location.startsWith('/expenses') ? 1 : location.startsWith('/obd') ? 2 : location.startsWith('/assistant') ? 3 : 0;
    final items = [
      _NavItem(context.tr('Cars', 'السيارات'), '/cars', Icons.directions_car_outlined, Icons.directions_car),
      _NavItem(context.tr('Expenses', 'المصروفات'), '/expenses', Icons.receipt_long_outlined, Icons.receipt_long),
      _NavItem(context.tr('Live OBD', 'فحص OBD'), '/obd', Icons.speed_outlined, Icons.speed),
      _NavItem(context.tr('AI Assistant', 'مساعد AI'), '/assistant', Icons.auto_awesome_outlined, Icons.auto_awesome),
    ];
    return Scaffold(
      body: SafeArea(bottom: false, child: child),
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: C.line),
            boxShadow: const [
              BoxShadow(color: Color(0x140F1B2D), blurRadius: 16, offset: Offset(0, 4)),
            ],
          ),
          child: Row(
            children: [
              for (final (i, it) in items.indexed)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: i == index,
                    label: it.label,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => context.go(it.path),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: i == index ? C.navy : Colors.transparent,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              i == index ? it.activeIcon : it.icon,
                              size: 22,
                              color: i == index ? C.mint : C.muted,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              it.label,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: i == index ? Colors.white : C.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final String label;
  final String path;
  final IconData icon;
  final IconData activeIcon;
  const _NavItem(this.label, this.path, this.icon, this.activeIcon);
}
