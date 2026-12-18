import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers.dart';
import '../../cars/domain/car.dart';
import '../../cars/presentation/cars_provider.dart';
import '../data/maintenance_repository.dart';
import '../domain/car_summary.dart';
import '../domain/maintenance_record.dart';

final maintenanceRepositoryProvider = Provider<MaintenanceRepository>(
  (ref) => PrefsMaintenanceRepository(ref.watch(sharedPrefsProvider)),
);

final recordsProvider = FutureProvider.family<List<MaintenanceRecord>, String>(
  (ref, carId) => ref.watch(maintenanceRepositoryProvider).getRecords(carId),
);

final allRecordsProvider = FutureProvider<List<MaintenanceRecord>>(
  (ref) => ref.watch(maintenanceRepositoryProvider).getAllRecords(),
);

/// المفتاح = (carId, odometerKm)
final carSummaryProvider = FutureProvider.family<CarSummary, (String, int)>((ref, key) async {
  final records = await ref.watch(recordsProvider(key.$1).future);
  return summarize(records, key.$2);
});

/// كل العمليات اللي بتغيّر البيانات (وبتحدّث الـ providers المعتمدة عليها) في مكان واحد.
final garageProvider = Provider<Garage>((ref) => Garage(ref));

class Garage {
  final Ref ref;
  Garage(this.ref);

  MaintenanceRepository get _m => ref.read(maintenanceRepositoryProvider);

  void _refresh(String carId) {
    ref.invalidate(recordsProvider(carId));
    ref.invalidate(allRecordsProvider);
  }

  Future<void> _bumpOdometer(MaintenanceRecord r) async {
    final cars = await ref.read(carsProvider.future);
    final match = cars.where((c) => c.id == r.carId);
    if (match.isNotEmpty && r.odometerKm > match.first.odometerKm) {
      await ref.read(carsProvider.notifier).updateOdometer(r.carId, r.odometerKm);
    }
  }

  Future<void> addRecord(MaintenanceRecord r) async {
    await _m.addRecord(r);
    await _bumpOdometer(r); // لو الكيلومترات أعلى من العداد، العداد بيتحدّث تلقائياً
    _refresh(r.carId);
  }

  Future<void> addRecords(List<MaintenanceRecord> list) async {
    for (final r in list) {
      await _m.addRecord(r);
    }
    for (final id in list.map((r) => r.carId).toSet()) {
      _refresh(id);
    }
  }

  Future<void> updateRecord(MaintenanceRecord r) async {
    await _m.updateRecord(r);
    await _bumpOdometer(r);
    _refresh(r.carId);
  }

  Future<void> deleteRecord(MaintenanceRecord r) async {
    await _m.deleteRecord(r.id);
    _refresh(r.carId);
  }

  Future<void> deleteCar(String carId) async {
    await _m.deleteForCar(carId);
    await ref.read(carsProvider.notifier).remove(carId);
    _refresh(carId);
  }

  /// بيانات تجريبية للعرض في المناقشة.
  Future<void> loadDemo() async {
    final cars = await ref.read(carsProvider.future);
    if (cars.any((c) => c.id.startsWith('demo'))) return;
    final repo = ref.read(carsRepositoryProvider);
    await repo.addCar(Car(id: 'demo1', make: 'Toyota', model: 'Corolla', year: 2018, odometerKm: 85000));
    await repo.addCar(Car(id: 'demo2', make: 'Hyundai', model: 'Elantra', year: 2021, odometerKm: 42300));
    DateTime ago(int d) => DateTime.now().subtract(Duration(days: d));
    MaintenanceRecord rec(String id, String car, MaintenanceType t, int days, int km, double cost) =>
        MaintenanceRecord(id: id, carId: car, type: t, date: ago(days), odometerKm: km, cost: cost);
    await addRecords([
      rec('d1', 'demo1', MaintenanceType.oil, 157, 80400, 1500),
      rec('d2', 'demo1', MaintenanceType.brakes, 570, 78000, 3000),
      rec('d3', 'demo1', MaintenanceType.filter, 120, 80000, 700),
      rec('d4', 'demo1', MaintenanceType.battery, 300, 82000, 2200),
      rec('d5', 'demo2', MaintenanceType.filter, 60, 40000, 800),
    ]);
    ref.invalidate(carsProvider);
  }
}
