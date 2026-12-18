import 'package:flutter_test/flutter_test.dart';
import 'package:autocare_ai/features/cars/domain/car.dart';
import 'package:autocare_ai/features/maintenance/domain/maintenance_record.dart';
import 'package:autocare_ai/features/maintenance/domain/prediction.dart';
import 'package:autocare_ai/features/maintenance/domain/usage.dart';

void main() {
  final now = DateTime(2026, 11, 17);

  MaintenanceRecord rec(MaintenanceType t, DateTime d, int km) =>
      MaintenanceRecord(id: '1', carId: 'c', type: t, date: d, odometerKm: km, cost: 0);

  test('no record -> no due info', () {
    expect(computeNextDue(type: MaintenanceType.oil, last: null, currentKm: 1000, now: now), isNull);
  });

  test('overdue when the km interval is exceeded', () {
    final due = computeNextDue(
        type: MaintenanceType.oil, last: rec(MaintenanceType.oil, DateTime(2026, 10, 1), 80000), currentKm: 86000, now: now);
    expect(due!.status, DueStatus.overdue);
  });

  test('soon when less than 500 km remain', () {
    final due = computeNextDue(
        type: MaintenanceType.oil, last: rec(MaintenanceType.oil, DateTime(2026, 9, 1), 80400), currentKm: 85000, now: now);
    expect(due!.status, DueStatus.soon);
    expect(due.remainingKm, 400);
  });

  test('ok when far from the next service', () {
    final due = computeNextDue(
        type: MaintenanceType.oil, last: rec(MaintenanceType.oil, DateTime(2026, 11, 1), 84000), currentKm: 85000, now: now);
    expect(due!.status, DueStatus.ok);
  });

  test('old battery on an old car is a high risk', () {
    final car = Car(id: 'c', make: 'Fiat', model: 'Tipo', year: 2012, odometerKm: 120000);
    final preds = PredictionService.predict(car, [rec(MaintenanceType.battery, DateTime(2021, 10, 1), 60000)], now: now);
    final battery = preds.firstWhere((p) => p.type == MaintenanceType.battery);
    expect(battery.risk, Risk.high);
  });

  test('fresh service is a low risk', () {
    final car = Car(id: 'c', make: 'Kia', model: 'Cerato', year: 2022, odometerKm: 20000);
    final preds = PredictionService.predict(car, [rec(MaintenanceType.oil, DateTime(2026, 11, 1), 19500)], now: now);
    expect(preds.firstWhere((p) => p.type == MaintenanceType.oil).risk, Risk.low);
  });

  test('average km per day falls back when data is thin', () {
    final car = Car(id: 'c', make: 'A', model: 'B', year: 2020, odometerKm: 1000);
    expect(avgKmPerDay(car, const []), 35);
  });

  test('estimated due date uses the nearer of time and distance', () {
    final due = computeNextDue(
        type: MaintenanceType.oil, last: rec(MaintenanceType.oil, DateTime(2026, 9, 1), 80400), currentKm: 85000, now: now)!;
    final est = estimatedDueDate(due, kmPerDay: 40, now: now);
    expect(est.difference(now).inDays, lessThanOrEqualTo(10)); // 400 km / 40 = 10 days
  });
}
