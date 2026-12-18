import '../../../core/format.dart';
import '../../cars/domain/car.dart';
import 'maintenance_record.dart';

enum Risk { low, medium, high }

class Prediction {
  final MaintenanceType type;
  final Risk risk;
  final double probability; // 0..1
  final String reason;
  final double estCost;
  const Prediction(this.type, this.risk, this.probability, this.reason, this.estCost);
}

/// تنبؤ مبني على قواعد (Rule-based). نفس الواجهة هتتبدل بموديل ML بعدين.
/// النسبة = (المسافة/الزمن من آخر صيانة) مقارنةً بالفترة الموصى بها + تأثير عمر العربية.
class PredictionService {
  /// تكلفة تقريبية بالجنيه لو مفيش سجلات سابقة.
  static const defaultCost = {
    MaintenanceType.oil: 1500.0,
    MaintenanceType.filter: 700.0,
    MaintenanceType.brakes: 3000.0,
    MaintenanceType.tires: 12000.0,
    MaintenanceType.battery: 2500.0,
  };

  static List<Prediction> predict(Car car, List<MaintenanceRecord> records, {DateTime? now}) {
    final today = now ?? DateTime.now();
    final carAge = today.year - car.year;
    final ageBoost = carAge >= 8 ? 0.08 : (carAge >= 5 ? 0.04 : 0.0);
    final out = <Prediction>[];

    for (final type in MaintenanceType.values) {
      final ofType = records.where((r) => r.type == type).toList()..sort((a, b) => b.date.compareTo(a.date));
      final last = ofType.isEmpty ? null : ofType.first;

      final int kmSince;
      final int daysSince;
      if (last != null) {
        kmSince = car.odometerKm - last.odometerKm;
        daysSince = today.difference(last.date).inDays;
      } else {
        kmSince = car.odometerKm;
        daysSince = (carAge * 365).clamp(0, 100000).toInt();
      }
      var ratio = [kmSince / type.intervalKm, daysSince / (type.intervalMonths * 30)].reduce((a, b) => a > b ? a : b);
      if (last == null) ratio = (ratio * 0.7).clamp(0.0, 1.6).toDouble();

      double p;
      if (ratio < 0.6) {
        p = ratio * 0.25;
      } else if (ratio < 1) {
        p = 0.15 + (ratio - 0.6) / 0.4 * 0.45;
      } else {
        p = 0.6 + ((ratio > 2 ? 2.0 : ratio) - 1) * 0.35;
      }
      p = (p + ageBoost).clamp(0.02, 0.97).toDouble();
      final risk = p >= 0.6 ? Risk.high : (p >= 0.3 ? Risk.medium : Risk.low);

      final reason = last == null
          ? 'No service record. Estimated from car age and mileage'
          : 'Last done ${fmtNum(kmSince)} km / ${daysSince ~/ 30} months ago '
              '(interval ${fmtNum(type.intervalKm)} km / ${type.intervalMonths} months)';

      final costs = ofType.where((r) => r.cost > 0).map((r) => r.cost).toList();
      final cost = costs.isEmpty ? defaultCost[type]! : costs.reduce((a, b) => a + b) / costs.length;
      out.add(Prediction(type, risk, p, reason, cost));
    }
    out.sort((a, b) => b.probability.compareTo(a.probability));
    return out;
  }
}
