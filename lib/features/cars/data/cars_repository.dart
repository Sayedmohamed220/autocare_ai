import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/car.dart';

/// الواجهة اللي باقي التطبيق بيتعامل معاها.
/// لما الـ Backend يجهز: اعمل ApiCarsRepository بنفس الواجهة وبدّله في الـ provider.
abstract class CarsRepository {
  Future<List<Car>> getCars();
  Future<void> addCar(Car car);
  Future<void> updateCar(Car car);
  Future<void> deleteCar(String id);
}

/// تخزين محلي دائم (JSON في SharedPreferences).
class PrefsCarsRepository implements CarsRepository {
  final SharedPreferences _p;
  static const _key = 'cars_v1';
  PrefsCarsRepository(this._p);

  List<Car> _read() {
    final raw = _p.getString(_key);
    if (raw == null) return [];
    return (jsonDecode(raw) as List).map((e) => Car.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> _write(List<Car> cars) => _p.setString(_key, jsonEncode(cars.map((c) => c.toJson()).toList()));

  @override
  Future<List<Car>> getCars() async => _read();

  @override
  Future<void> addCar(Car car) => _write([..._read(), car]);

  @override
  Future<void> updateCar(Car car) => _write([for (final c in _read()) c.id == car.id ? car : c]);

  @override
  Future<void> deleteCar(String id) => _write(_read().where((c) => c.id != id).toList());
}
