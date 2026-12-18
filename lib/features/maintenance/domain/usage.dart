import '../../cars/domain/car.dart';
import 'maintenance_record.dart';

/// متوسط الكيلومترات اليومي، بيتحسب من تواريخ وكيلومترات السجلات وقراءة العداد الحالية.
/// لو البيانات مش كفاية بيرجع [fallback].
double avgKmPerDay(Car car, List<MaintenanceRecord> records, {double fallback = 35}) {
  final pts = <(DateTime, int)>[
    for (final r in records) (r.date, r.odometerKm),
    (car.odometerUpdatedAt, car.odometerKm),
  ];
  if (pts.length < 2) return fallback;
  pts.sort((a, b) => a.$1.compareTo(b.$1));
  final days = pts.last.$1.difference(pts.first.$1).inDays;
  final km = pts.last.$2 - pts.first.$2;
  if (days < 14 || km <= 0) return fallback;
  return (km / days).clamp(5.0, 300.0).toDouble();
}
