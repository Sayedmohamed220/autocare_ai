import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/format.dart';
import '../../../core/theme.dart';
import '../../../core/app_localizations.dart';
import '../../../core/widgets.dart';
import '../../maintenance/domain/car_summary.dart';
import '../../maintenance/presentation/maintenance_provider.dart';
import '../domain/car.dart';
import 'cars_provider.dart';

class CarsScreen extends ConsumerWidget {
  const CarsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cars = ref.watch(carsProvider);
    return cars.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('${context.tr('Error:')} $e')),
      data: (list) {
        final sums = list
            .map((c) => ref.watch(carSummaryProvider((c.id, c.odometerKm))).value)
            .whereType<CarSummary>()
            .toList();
        final next = sums.isEmpty ? null : sums.map((s) => s.days).reduce(min);
        var sub = context.isArabic ? 'عدد السيارات: ${list.length}' : list.length == 1 ? '1 car' : '${list.length} cars';
        if (next != null && next < 9999) {
          sub += context.isArabic ? (next <= 0 ? ' · الصيانة متأخرة' : ' · الصيانة القادمة خلال $next يوم') : (next <= 0 ? ' · service overdue' : ' · next service in $next days');
        }
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.tr('My Cars'),
                            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: C.navy)),
                        const SizedBox(height: 2),
                        Text(sub, style: const TextStyle(fontSize: 12, color: C.muted)),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => context.push('/profile'),
                    icon: const Icon(Icons.account_circle_outlined, size: 30, color: C.navy),
                  ),
                ],
              ),
            ),
            Expanded(
              child: list.isEmpty
                  ? Center(child: Text(context.tr('No cars yet. Tap "+ Add car" to start.'), style: const TextStyle(color: C.muted)))
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: list.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, i) => _CarCard(car: list[i]),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: FilledButton(onPressed: () => context.push('/add'), child: Text(context.tr('+ Add car'))),
            ),
          ],
        );
      },
    );
  }
}

class _CarCard extends ConsumerWidget {
  final Car car;
  const _CarCard({required this.car});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(carSummaryProvider((car.id, car.odometerKm))).value;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => context.go('/car/${car.id}'),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(car.title,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: C.navy)),
                ),
                if (s != null) StatusChip(context.tr(s.chip), fg: s.status.fg, bg: s.status.bg),
              ],
            ),
            const SizedBox(height: 2),
            Text('${car.year} · ${fmtNum(car.odometerKm)} km',
                style: const TextStyle(fontSize: 12, color: C.muted)),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: s?.progress ?? 0,
                minHeight: 6,
                backgroundColor: C.line,
                color: s?.status.bar ?? C.line,
              ),
            ),
            const SizedBox(height: 8),
            Text(s == null ? '…' : context.tr(s.note), style: const TextStyle(fontSize: 12, color: C.muted)),
          ],
        ),
      ),
    );
  }
}
