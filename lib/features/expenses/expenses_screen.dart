import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/app_localizations.dart';
import '../../core/widgets.dart';
import '../maintenance/domain/maintenance_record.dart';
import '../maintenance/presentation/maintenance_provider.dart';

class ExpensesScreen extends ConsumerStatefulWidget {
  const ExpensesScreen({super.key});
  @override
  ConsumerState<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends ConsumerState<ExpensesScreen> {
  bool yearly = false;

  Widget _seg(String text, bool selected, VoidCallback onTap) => Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: selected ? C.btn : const Color(0xFFE2E8F0),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(text,
                  style: TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13, color: selected ? Colors.white : C.navy)),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(allRecordsProvider);
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('${context.tr('Error:')} $e')),
      data: (all) {
        final year = DateTime.now().year;
        final Iterable<MaintenanceRecord> scoped = yearly ? all : all.where((r) => r.date.year == year);
        final rs = scoped.where((r) => r.cost > 0).toList()..sort((a, b) => b.cost.compareTo(a.cost));

        final groups = <int, double>{};
        for (final r in rs) {
          groups.update(yearly ? r.date.year : r.date.month, (v) => v + r.cost, ifAbsent: () => r.cost);
        }
        final keys = groups.keys.toList()..sort();
        final total = groups.values.fold<double>(0, (a, b) => a + b);
        final maxV = groups.values.fold<double>(0, (a, b) => a > b ? a : b);

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          children: [
            Text(context.tr('Expenses'), style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: C.navy)),
            const SizedBox(height: 14),
            Row(children: [
              _seg(context.tr('Monthly'), !yearly, () => setState(() => yearly = false)),
              const SizedBox(width: 8),
              _seg(context.tr('Yearly'), yearly, () => setState(() => yearly = true)),
            ]),
            const SizedBox(height: 14),
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(yearly ? context.tr('Total · all time') : '${context.tr('Total')} · $year',
                      style: const TextStyle(fontSize: 12, color: C.muted)),
                  const SizedBox(height: 2),
                  Text('EGP ${fmtNum(total)}',
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: C.navy)),
                  const SizedBox(height: 16),
                  if (keys.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: Text(context.tr('No expenses yet'), style: const TextStyle(color: C.muted))),
                    )
                  else
                    SizedBox(
                      height: 160,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (final k in keys)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Container(
                                      height: (120 * groups[k]! / maxV).clamp(6.0, 120.0).toDouble(),
                                      decoration: BoxDecoration(
                                        color: groups[k] == maxV ? C.navy : C.btn,
                                        borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(yearly ? '$k' : context.isArabic ? const ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'][k - 1] : DateFormat.MMM().format(DateTime(2000, k)),
                                        style: const TextStyle(fontSize: 11, color: C.muted)),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (rs.isNotEmpty)
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Column(
                  children: [
                    for (final (i, r) in rs.indexed) ...[
                      if (i > 0) const Divider(height: 1, color: C.line),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          children: [
                            Expanded(child: Text(context.tr(r.type.label), style: const TextStyle(fontSize: 13, color: C.navy))),
                            Text('EGP ${fmtNum(r.cost)}',
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: C.navy)),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
