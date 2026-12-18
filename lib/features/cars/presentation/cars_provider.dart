import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers.dart';
import '../data/cars_repository.dart';
import '../domain/car.dart';

final carsRepositoryProvider =
    Provider<CarsRepository>((ref) => PrefsCarsRepository(ref.watch(sharedPrefsProvider)));

final carsProvider = AsyncNotifierProvider<CarsNotifier, List<Car>>(CarsNotifier.new);

class CarsNotifier extends AsyncNotifier<List<Car>> {
  CarsRepository get _repo => ref.read(carsRepositoryProvider);

  @override
  Future<List<Car>> build() => _repo.getCars();

  Future<void> _refresh() async {
    ref.invalidateSelf();
    await future;
  }

  Future<void> add(Car car) async {
    await _repo.addCar(car);
    await _refresh();
  }

  Future<void> updateCar(Car car) async {
    await _repo.updateCar(car);
    await _refresh();
  }

  Future<void> updateOdometer(String id, int km) async {
    final cars = await future;
    final car = cars.firstWhere((c) => c.id == id);
    await updateCar(car.copyWith(odometerKm: km, odometerUpdatedAt: DateTime.now()));
  }

  /// بيمسح العربية بس. مسح سجلاتها بيتم من Garage.deleteCar.
  Future<void> remove(String id) async {
    await _repo.deleteCar(id);
    await _refresh();
  }
}
