class Car {
  final String id;
  final String make;
  final String model;
  final int year;
  final int odometerKm;
  final DateTime odometerUpdatedAt;

  Car({
    required this.id,
    required this.make,
    required this.model,
    required this.year,
    required this.odometerKm,
    DateTime? odometerUpdatedAt,
  }) : odometerUpdatedAt = odometerUpdatedAt ?? DateTime.now();

  String get title => '$make $model';

  Car copyWith({String? make, String? model, int? year, int? odometerKm, DateTime? odometerUpdatedAt}) => Car(
        id: id,
        make: make ?? this.make,
        model: model ?? this.model,
        year: year ?? this.year,
        odometerKm: odometerKm ?? this.odometerKm,
        odometerUpdatedAt: odometerUpdatedAt ?? this.odometerUpdatedAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'make': make,
        'model': model,
        'year': year,
        'km': odometerKm,
        'kmAt': odometerUpdatedAt.toIso8601String(),
      };

  factory Car.fromJson(Map<String, dynamic> j) => Car(
        id: j['id'] as String,
        make: j['make'] as String,
        model: j['model'] as String,
        year: j['year'] as int,
        odometerKm: j['km'] as int,
        odometerUpdatedAt: DateTime.tryParse(j['kmAt'] as String? ?? ''),
      );
}
