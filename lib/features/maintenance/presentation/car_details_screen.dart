import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import '../../../core/format.dart';
import '../../../core/theme.dart';
import '../../../core/app_localizations.dart';
import '../../../core/widgets.dart';
import '../../cars/domain/car.dart';
import '../../cars/presentation/cars_provider.dart';
import '../../reports/report_service.dart';
import '../domain/maintenance_record.dart';
import '../domain/prediction.dart';
import 'add_record_dialog.dart';
import 'maintenance_provider.dart';

class CarDetailsScreen extends ConsumerWidget {
  final String carId;
  const CarDetailsScreen({super.key, required this.carId});

  void _snack(BuildContext context, String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _editOdometer(BuildContext context, WidgetRef ref, Car car) async {
    final c = TextEditingController(text: '${car.odometerKm}');
    final km = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.tr('Update odometer')),
        content: TextField(
          controller: c,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: context.tr('Odometer (km)')),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(context.tr('Cancel'))),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(88, 40)),
            onPressed: () => Navigator.pop(ctx, int.tryParse(c.text.trim())),
            child: Text(context.tr('Save')),
          ),
        ],
      ),
    );
    if (km == null || !context.mounted) return;
    if (km < car.odometerKm) {
      _snack(context, context.tr('Odometer cannot be lower than the current value.'));
      return;
    }
    await ref.read(carsProvider.notifier).updateOdometer(car.id, km);
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, Car car) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.isArabic ? 'حذف ${car.title}؟' : 'Delete ${car.title}?'),
        content: Text(context.tr('The car and all its maintenance records will be removed.')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.tr('Cancel'))),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.tr('Delete'), style: TextStyle(color: Color(0xFFB91C1C))),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final garage = ref.read(garageProvider); // ناخده قبل ما الشاشة تتقفل
    context.go('/cars');
    await garage.deleteCar(car.id);
  }

  Future<void> _openRecordDialog(BuildContext context, WidgetRef ref, Car car, {MaintenanceRecord? initial}) async {
    final res = await showDialog<RecordDialogResult>(
      context: context,
      builder: (_) => AddRecordDialog(carId: car.id, currentKm: car.odometerKm, initial: initial),
    );
    if (res == null) return;
    final garage = ref.read(garageProvider);
    if (res.delete && initial != null) {
      await garage.deleteRecord(initial);
    } else if (res.record != null) {
      if (initial == null) {
        await garage.addRecord(res.record!);
      } else {
        await garage.updateRecord(res.record!);
      }
    }
  }

  Future<void> _exportPdf(BuildContext context, Car car, List<MaintenanceRecord> list) async {
    try {
      final bytes = await ReportService.build(
        car: car,
        records: list,
        predictions: PredictionService.predict(car, list),
      );
      await Printing.sharePdf(bytes: bytes, filename: 'autocare_${car.model.replaceAll(' ', '_')}.pdf');
    } catch (e) {
      if (context.mounted) _snack(context, '${context.tr('Could not create the report:')} $e');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final carsAsync = ref.watch(carsProvider);
    final match = (carsAsync.value ?? const <Car>[]).where((c) => c.id == carId);
    if (match.isEmpty) {
      return carsAsync.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Center(child: Text(context.tr('Car not found'), style: const TextStyle(color: C.muted)));
    }
    final car = match.first;
    final records = ref.watch(recordsProvider(carId));

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => context.go('/cars'),
                    child: Text(context.tr('‹ Cars', '‹ السيارات'),
                        style: TextStyle(color: C.btn, fontWeight: FontWeight.w600, fontSize: 12)),
                  ),
                  const Spacer(),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_horiz, color: C.navy),
                    onSelected: (v) {
                      if (v == 'edit') context.push('/edit', extra: car);
                      if (v == 'pdf') _exportPdf(context, car, records.value ?? const []);
                      if (v == 'delete') _confirmDelete(context, ref, car);
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(value: 'edit', child: Text(context.tr('Edit car'))),
                      PopupMenuItem(value: 'pdf', child: Text(context.tr('Export PDF report'))),
                      PopupMenuItem(value: 'delete', child: Text(context.tr('Delete car', 'حذف السيارة'))),
                    ],
                  ),
                ],
              ),
              Text(car.title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: C.navy)),
              const SizedBox(height: 2),
              GestureDetector(
                onTap: () => _editOdometer(context, ref, car),
                child: Row(
                  children: [
                    Text('${car.year} · ${fmtNum(car.odometerKm)} km',
                        style: const TextStyle(fontSize: 12, color: C.muted)),
                    const SizedBox(width: 6),
                    const Icon(Icons.edit_outlined, size: 14, color: C.btn),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              records.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text('${context.tr('Error:')} $e'),
                data: (list) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Column(
                        children: [
                          for (final (i, type) in MaintenanceType.values.indexed) ...[
                            if (i > 0) const Divider(height: 1, color: C.line),
                            _dueRow(context, type, list, car.odometerKm),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(context.tr('Predicted risks'),
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: C.navy)),
                    const SizedBox(height: 2),
                    Text(context.tr('Estimated from mileage, time since last service and car age.'),
                        style: TextStyle(fontSize: 11, color: C.muted)),
                    const SizedBox(height: 8),
                    _predictions(context, PredictionService.predict(car, list)),
                    const SizedBox(height: 20),
                    Text(context.tr('History'),
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: C.navy)),
                    const SizedBox(height: 8),
                    if (list.isEmpty)
                      Text(context.tr('No records yet.'), style: TextStyle(color: C.muted))
                    else
                      AppCard(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Column(
                          children: [
                            for (final (i, r) in list.indexed) ...[
                              if (i > 0) const Divider(height: 1, color: C.line),
                              InkWell(
                                onTap: () => _openRecordDialog(context, ref, car, initial: r),
                                child: _Row(
                                  title: context.tr(r.type.label),
                                  sub: '${DateFormat('dd/MM/yyyy').format(r.date)} · ${fmtNum(r.odometerKm)} km',
                                  trailing: Text(r.cost > 0 ? 'EGP ${fmtNum(r.cost)}' : '—',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700, fontSize: 13, color: C.navy)),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton(
            onPressed: () => _openRecordDialog(context, ref, car),
            child: Text(context.tr('+ Add record')),
          ),
        ),
      ],
    );
  }

  Widget _predictions(BuildContext context, List<Prediction> preds) {
    final top = preds.where((p) => p.risk != Risk.low).take(4).toList();
    if (top.isEmpty) {
      return AppCard(
        child: Text(context.tr('No risks detected. Your car is in good shape.'), style: TextStyle(fontSize: 13, color: C.navy)),
      );
    }
    final cost = top.fold<double>(0, (a, p) => a + p.estCost);
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Column(
        children: [
          for (final (i, p) in top.indexed) ...[
            if (i > 0) const Divider(height: 1, color: C.line),
            _Row(
              title: context.tr(p.type.label),
              sub: context.tr(p.reason),
              trailing: StatusChip(
                '${context.tr(p.risk == Risk.high ? 'High' : 'Medium')} ${(p.probability * 100).round()}%',
                fg: (p.risk == Risk.high ? DueStatus.overdue : DueStatus.soon).fg,
                bg: (p.risk == Risk.high ? DueStatus.overdue : DueStatus.soon).bg,
              ),
            ),
          ],
          const Divider(height: 1, color: C.line),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Expanded(
                    child: Text(context.tr('Estimated cost'), style: TextStyle(fontSize: 13, color: C.muted))),
                Text('EGP ${fmtNum(cost)}',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: C.navy)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dueRow(BuildContext context, MaintenanceType type, List<MaintenanceRecord> records, int km) {
    final ofType = records.where((r) => r.type == type);
    final due = computeNextDue(type: type, last: ofType.isEmpty ? null : ofType.first, currentKm: km);
    if (due == null) {
      return _Row(
        title: context.tr(type.label),
        sub: context.tr('No record yet'),
        trailing: const StatusChip('—', fg: C.muted, bg: Color(0xFFE2E8F0)),
      );
    }
    final time = due.remainingDays > 365 ? context.isArabic ? '${due.remainingDays ~/ 30} شهر' : '${due.remainingDays ~/ 30} months' : context.isArabic ? '${due.remainingDays} يوم' : '${due.remainingDays} days';
    final chip = switch (due.status) {
      DueStatus.ok => context.tr('OK'),
      DueStatus.soon => context.tr('Soon'),
      DueStatus.overdue => context.tr('Overdue'),
    };
    return _Row(
      title: context.tr(type.label),
      sub: due.status == DueStatus.overdue ? context.tr('Overdue') : context.isArabic ? 'خلال ${fmtNum(due.remainingKm)} كم أو $time' : 'In ${fmtNum(due.remainingKm)} km or $time',
      trailing: StatusChip(chip, fg: due.status.fg, bg: due.status.bg),
    );
  }
}

class _Row extends StatelessWidget {
  final String title, sub;
  final Widget trailing;
  const _Row({required this.title, required this.sub, required this.trailing});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: C.navy)),
                  const SizedBox(height: 2),
                  Text(sub, style: const TextStyle(fontSize: 12, color: C.muted)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            trailing,
          ],
        ),
      );
}
