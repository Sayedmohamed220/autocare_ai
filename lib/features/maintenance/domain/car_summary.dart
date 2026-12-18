import '../../../core/format.dart';
import 'maintenance_record.dart';

/// ملخص حالة العربية (للكارت في شاشة My Cars).
class CarSummary {
  final DueStatus status;
  final String chip;
  final String note;
  final double progress; // 0..1 — قد إيه استهلكنا من الفترة
  final int days;
  const CarSummary(this.status, this.chip, this.note, this.progress, this.days);
}

double _remainingFraction(NextDue d) {
  final k = d.remainingKm / d.type.intervalKm;
  final t = d.remainingDays / (d.type.intervalMonths * 30);
  return k < t ? k : t;
}

/// [records] لازم تكون مرتبة من الأحدث للأقدم.
CarSummary summarize(List<MaintenanceRecord> records, int currentKm) {
  NextDue? worst;
  for (final t in MaintenanceType.values) {
    final ofType = records.where((r) => r.type == t);
    if (ofType.isEmpty) continue;
    final d = computeNextDue(type: t, last: ofType.first, currentKm: currentKm)!;
    if (worst == null || _remainingFraction(d) < _remainingFraction(worst)) worst = d;
  }
  if (worst == null) {
    return const CarSummary(DueStatus.ok, 'No data', 'Add a record to start tracking', 0, 9999);
  }
  final progress = (1 - _remainingFraction(worst)).clamp(0.0, 1.0).toDouble();
  final label = worst.type.label;
  return switch (worst.status) {
    DueStatus.overdue =>
      CarSummary(DueStatus.overdue, '${worst.type.short} overdue', '$label is overdue', 1, worst.remainingDays),
    DueStatus.soon => CarSummary(DueStatus.soon, '${worst.type.short} soon',
        '$label due in ${fmtNum(worst.remainingKm)} km', progress, worst.remainingDays),
    DueStatus.ok => CarSummary(DueStatus.ok, 'All good',
        'Next: $label in ${fmtNum(worst.remainingKm)} km', progress, worst.remainingDays),
  };
}
