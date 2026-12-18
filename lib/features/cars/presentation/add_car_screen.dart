import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme.dart';
import '../../../core/app_localizations.dart';
import '../../../core/widgets.dart';
import '../../maintenance/domain/maintenance_record.dart';
import '../../maintenance/presentation/maintenance_provider.dart';
import '../domain/car.dart';
import 'cars_provider.dart';

class AddCarScreen extends ConsumerStatefulWidget {
  final Car? car; // لو موجودة = وضع التعديل
  const AddCarScreen({super.key, this.car});

  @override
  ConsumerState<AddCarScreen> createState() => _AddCarScreenState();
}

class _AddCarScreenState extends ConsumerState<AddCarScreen> {
  static const _opts = [
    (0, 'Not sure'),
    (1, '~1 month ago'),
    (3, '~3 months ago'),
    (6, '~6 months ago'),
    (12, '~1 year ago'),
    (24, '2+ years ago'),
  ];

  final _formKey = GlobalKey<FormState>();
  late final _make = TextEditingController(text: widget.car?.make);
  late final _model = TextEditingController(text: widget.car?.model);
  late final _year = TextEditingController(text: widget.car?.year.toString());
  late final _km = TextEditingController(text: widget.car?.odometerKm.toString());
  final Map<MaintenanceType, int> _history = {for (final t in MaintenanceType.values) t: 0};
  bool _saving = false;

  bool get _editing => widget.car != null;

  @override
  void dispose() {
    _make.dispose();
    _model.dispose();
    _year.dispose();
    _km.dispose();
    super.dispose();
  }

  String? _required(String? v) => (v == null || v.trim().isEmpty) ? context.tr('Required') : null;

  String? _yearValidator(String? v) {
    final y = int.tryParse(v ?? '');
    if (y == null) return context.tr('Enter a number');
    if (y < 1980 || y > DateTime.now().year + 1) return context.tr('Enter a valid year');
    return null;
  }

  String? _kmValidator(String? v) {
    final k = int.tryParse(v ?? '');
    if (k == null) return context.tr('Enter a number');
    if (k < 0) return context.tr('Must be positive');
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final km = int.parse(_km.text.trim());
      final cars = ref.read(carsProvider.notifier);
      if (_editing) {
        final old = widget.car!;
        await cars.updateCar(old.copyWith(
          make: _make.text.trim(),
          model: _model.text.trim(),
          year: int.parse(_year.text.trim()),
          odometerKm: km,
          odometerUpdatedAt: km != old.odometerKm ? DateTime.now() : null,
        ));
      } else {
        final id = DateTime.now().millisecondsSinceEpoch.toString();
        await cars.add(Car(
          id: id,
          make: _make.text.trim(),
          model: _model.text.trim(),
          year: int.parse(_year.text.trim()),
          odometerKm: km,
        ));
        // سجلات تقديرية من إجابات "آخر صيانة" (تكلفتها 0 فمش بتدخل في المصاريف)
        final now = DateTime.now();
        final records = <MaintenanceRecord>[
          for (final e in _history.entries)
            if (e.value > 0)
              MaintenanceRecord(
                id: '$id-${e.key.name}',
                carId: id,
                type: e.key,
                date: now.subtract(Duration(days: e.value * 30)),
                odometerKm: max(0, km - e.value * 30 * 35),
                cost: 0,
              ),
        ];
        if (records.isNotEmpty) await ref.read(garageProvider).addRecords(records);
      }
      if (mounted) context.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${context.tr('Could not save:')} $e')));
    }
  }

  Widget _historyRow(BuildContext context, MaintenanceType t) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Expanded(child: Text(context.tr(t.label), style: const TextStyle(fontSize: 14, color: C.navy))),
            DropdownButton<int>(
              value: _history[t],
              underline: const SizedBox.shrink(),
              items: [
                for (final o in _opts)
                  DropdownMenuItem(value: o.$1, child: Text(context.tr(o.$2), style: const TextStyle(fontSize: 13))),
              ],
              onChanged: (v) => setState(() => _history[t] = v ?? 0),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr(_editing ? 'Edit car' : 'Add car'),
            style: const TextStyle(fontWeight: FontWeight.w800, color: C.navy)),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            TextFormField(
                controller: _make, decoration: InputDecoration(labelText: context.tr('Make')), validator: _required),
            const SizedBox(height: 12),
            TextFormField(
                controller: _model, decoration: InputDecoration(labelText: context.tr('Model')), validator: _required),
            const SizedBox(height: 12),
            TextFormField(
              controller: _year,
              decoration: InputDecoration(labelText: context.tr('Year')),
              keyboardType: TextInputType.number,
              validator: _yearValidator,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _km,
              decoration: InputDecoration(labelText: context.tr('Odometer (km)')),
              keyboardType: TextInputType.number,
              validator: _kmValidator,
            ),
            if (!_editing) ...[
              const SizedBox(height: 24),
              Text(context.tr('Last service (optional)'),
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: C.navy)),
              const SizedBox(height: 2),
              Text(context.tr('Helps us calculate your reminders from day one.'),
                  style: TextStyle(fontSize: 12, color: C.muted)),
              const SizedBox(height: 10),
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                child: Column(
                  children: [
                    for (final (i, t) in MaintenanceType.values.indexed) ...[
                      if (i > 0) const Divider(height: 1, color: C.line),
                      _historyRow(context, t),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(context.tr(_editing ? 'Save changes' : 'Save')),
            ),
          ],
        ),
      ),
    );
  }
}
