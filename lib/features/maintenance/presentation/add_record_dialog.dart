import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/app_localizations.dart';
import '../domain/maintenance_record.dart';

class RecordDialogResult {
  final MaintenanceRecord? record; // للحفظ
  final bool delete; // للحذف (مع initial)
  const RecordDialogResult.save(MaintenanceRecord this.record) : delete = false;
  const RecordDialogResult.remove() : record = null, delete = true;
}

class AddRecordDialog extends StatefulWidget {
  final String carId;
  final int currentKm;
  final MaintenanceRecord? initial; // لو موجودة = تعديل
  const AddRecordDialog({super.key, required this.carId, required this.currentKm, this.initial});

  @override
  State<AddRecordDialog> createState() => _AddRecordDialogState();
}

class _AddRecordDialogState extends State<AddRecordDialog> {
  late MaintenanceType _type = widget.initial?.type ?? MaintenanceType.oil;
  late DateTime _date = widget.initial?.date ?? DateTime.now();
  late final TextEditingController _km =
      TextEditingController(text: '${widget.initial?.odometerKm ?? widget.currentKm}');
  late final TextEditingController _cost = TextEditingController(
      text: widget.initial == null ? '' : widget.initial!.cost.toStringAsFixed(0));
  String? _error;

  @override
  void dispose() {
    _km.dispose();
    _cost.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (d != null) setState(() => _date = d);
  }

  void _submit() {
    final km = int.tryParse(_km.text.trim());
    final cost = _cost.text.trim().isEmpty ? 0.0 : double.tryParse(_cost.text.trim());
    if (km == null || km < 0) return setState(() => _error = context.tr('Enter a valid odometer value'));
    if (cost == null || cost < 0) return setState(() => _error = context.tr('Enter a valid cost'));
    final r = MaintenanceRecord(
      id: widget.initial?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      carId: widget.carId,
      type: _type,
      date: _date,
      odometerKm: km,
      cost: cost,
    );
    Navigator.pop(context, RecordDialogResult.save(r));
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.initial != null;
    const btn = Size(88, 40);
    return AlertDialog(
      title: Text(context.tr(editing ? 'Edit maintenance' : 'Add maintenance')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            InputDecorator(
              decoration: InputDecoration(labelText: context.tr('Type')),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<MaintenanceType>(
                  value: _type,
                  isExpanded: true,
                  isDense: true,
                  items: [for (final t in MaintenanceType.values) DropdownMenuItem(value: t, child: Text(context.tr(t.label)))],
                  onChanged: (v) => setState(() => _type = v ?? _type),
                ),
              ),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: InputDecoration(labelText: context.tr('Date'), suffixIcon: const Icon(Icons.calendar_today, size: 18)),
                child: Text(DateFormat('dd/MM/yyyy').format(_date)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _km,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: context.tr('Odometer (km)')),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _cost,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: context.tr('Cost (EGP, optional)', 'التكلفة (جنيه، اختياري)')),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: const TextStyle(color: Color(0xFFB91C1C), fontSize: 12)),
            ],
          ],
        ),
      ),
      actions: [
        if (editing)
          TextButton(
            onPressed: () => Navigator.pop(context, const RecordDialogResult.remove()),
            child: Text(context.tr('Delete'), style: TextStyle(color: Color(0xFFB91C1C))),
          ),
        TextButton(onPressed: () => Navigator.pop(context), child: Text(context.tr('Cancel'))),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: btn),
          onPressed: _submit,
          child: Text(context.tr('Save')),
        ),
      ],
    );
  }
}
