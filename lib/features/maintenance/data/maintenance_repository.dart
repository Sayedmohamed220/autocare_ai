import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/maintenance_record.dart';

abstract class MaintenanceRepository {
  Future<List<MaintenanceRecord>> getRecords(String carId);
  Future<List<MaintenanceRecord>> getAllRecords();
  Future<void> addRecord(MaintenanceRecord record);
  Future<void> updateRecord(MaintenanceRecord record);
  Future<void> deleteRecord(String id);
  Future<void> deleteForCar(String carId);
}

class PrefsMaintenanceRepository implements MaintenanceRepository {
  final SharedPreferences _p;
  static const _key = 'records_v1';
  PrefsMaintenanceRepository(this._p);

  List<MaintenanceRecord> _read() {
    final raw = _p.getString(_key);
    if (raw == null) return [];
    return (jsonDecode(raw) as List).map((e) => MaintenanceRecord.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> _write(List<MaintenanceRecord> l) =>
      _p.setString(_key, jsonEncode(l.map((r) => r.toJson()).toList()));

  List<MaintenanceRecord> _sorted(Iterable<MaintenanceRecord> r) =>
      r.toList()..sort((a, b) => b.date.compareTo(a.date));

  @override
  Future<List<MaintenanceRecord>> getRecords(String carId) async => _sorted(_read().where((r) => r.carId == carId));

  @override
  Future<List<MaintenanceRecord>> getAllRecords() async => _sorted(_read());

  @override
  Future<void> addRecord(MaintenanceRecord r) => _write([..._read(), r]);

  @override
  Future<void> updateRecord(MaintenanceRecord r) => _write([for (final x in _read()) x.id == r.id ? r : x]);

  @override
  Future<void> deleteRecord(String id) => _write(_read().where((r) => r.id != id).toList());

  @override
  Future<void> deleteForCar(String carId) => _write(_read().where((r) => r.carId != carId).toList());
}
