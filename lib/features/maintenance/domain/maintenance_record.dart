enum MaintenanceType {
  oil('Engine Oil', 'Oil', 5000, 6),
  filter('Air Filter', 'Filter', 10000, 12),
  brakes('Brake Pads', 'Brakes', 30000, 24),
  tires('Tires', 'Tires', 40000, 36),
  battery('Battery', 'Battery', 60000, 48);

  final String label;
  final String short;
  final int intervalKm;
  final int intervalMonths;
  const MaintenanceType(this.label, this.short, this.intervalKm, this.intervalMonths);
}

class MaintenanceRecord {
  final String id;
  final String carId;
  final MaintenanceType type;
  final DateTime date;
  final int odometerKm;
  final double cost;

  const MaintenanceRecord({
    required this.id,
    required this.carId,
    required this.type,
    required this.date,
    required this.odometerKm,
    required this.cost,
  });

  MaintenanceRecord copyWith({MaintenanceType? type, DateTime? date, int? odometerKm, double? cost}) =>
      MaintenanceRecord(
        id: id,
        carId: carId,
        type: type ?? this.type,
        date: date ?? this.date,
        odometerKm: odometerKm ?? this.odometerKm,
        cost: cost ?? this.cost,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'carId': carId,
        'type': type.name,
        'date': date.toIso8601String(),
        'km': odometerKm,
        'cost': cost,
      };

  factory MaintenanceRecord.fromJson(Map<String, dynamic> j) => MaintenanceRecord(
        id: j['id'] as String,
        carId: j['carId'] as String,
        type: MaintenanceType.values.byName(j['type'] as String),
        date: DateTime.parse(j['date'] as String),
        odometerKm: j['km'] as int,
        cost: (j['cost'] as num).toDouble(),
      );
}

enum DueStatus { ok, soon, overdue }

class NextDue {
  final MaintenanceType type;
  final int remainingKm;
  final int remainingDays;
  final DueStatus status;
  const NextDue(this.type, this.remainingKm, this.remainingDays, this.status);
}

/// الموعد القادم = الأقرب بين المسافة والزمن (أيهما أقرب).
NextDue? computeNextDue({
  required MaintenanceType type,
  required MaintenanceRecord? last,
  required int currentKm,
  DateTime? now,
}) {
  if (last == null) return null;
  final today = now ?? DateTime.now();
  final dueKm = last.odometerKm + type.intervalKm;
  final dueDate = DateTime(last.date.year, last.date.month + type.intervalMonths, last.date.day);
  final remKm = dueKm - currentKm;
  final remDays = dueDate.difference(today).inDays;

  DueStatus status = DueStatus.ok;
  if (remKm <= 0 || remDays <= 0) {
    status = DueStatus.overdue;
  } else if (remKm <= 500 || remDays <= 30) {
    status = DueStatus.soon;
  }
  return NextDue(type, remKm, remDays, status);
}

/// التاريخ المتوقع للموعد: الأقرب بين الزمن والمسافة (بمتوسط الكيلومترات اليومي).
DateTime estimatedDueDate(NextDue d, {required double kmPerDay, DateTime? now}) {
  final today = now ?? DateTime.now();
  final byTime = today.add(Duration(days: d.remainingDays));
  if (kmPerDay <= 0) return byTime;
  final byKm = today.add(Duration(days: (d.remainingKm / kmPerDay).ceil()));
  return byKm.isBefore(byTime) ? byKm : byTime;
}
