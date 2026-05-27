// Basit veri modelleri

class Medicine {
  final int? id;
  final String name;
  final String dose;
  final String? notes;
  final DateTime startDate;
  final DateTime endDate;
  final int totalCount;     // Toplam adet (0 = takip edilmiyor)
  final int remainingCount; // Kalan adet

  Medicine({
    this.id,
    required this.name,
    required this.dose,
    this.notes,
    required this.startDate,
    required this.endDate,
    this.totalCount = 0,
    this.remainingCount = 0,
  });

  /// Kritik seviye: kalan %20 veya altında ve stok takibi aktifse
  bool get isCritical =>
      totalCount > 0 && remainingCount <= (totalCount * 0.20).ceil();

  /// Stok takibi aktif mi
  bool get hasStockTracking => totalCount > 0;

  /// Stok yüzdesi (0.0 - 1.0)
  double get stockRatio =>
      totalCount == 0 ? 1.0 : (remainingCount / totalCount).clamp(0.0, 1.0);

  Medicine copyWith({
    int? id,
    String? name,
    String? dose,
    String? notes,
    DateTime? startDate,
    DateTime? endDate,
    int? totalCount,
    int? remainingCount,
  }) =>
      Medicine(
        id: id ?? this.id,
        name: name ?? this.name,
        dose: dose ?? this.dose,
        notes: notes ?? this.notes,
        startDate: startDate ?? this.startDate,
        endDate: endDate ?? this.endDate,
        totalCount: totalCount ?? this.totalCount,
        remainingCount: remainingCount ?? this.remainingCount,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'dose': dose,
        'notes': notes,
        'start_date': startDate.toIso8601String(),
        'end_date': endDate.toIso8601String(),
        'total_count': totalCount,
        'remaining_count': remainingCount,
      };

  static Medicine fromMap(Map<String, dynamic> map) => Medicine(
        id: map['id'] as int?,
        name: map['name'] as String,
        dose: map['dose'] as String,
        notes: map['notes'] as String?,
        startDate: DateTime.parse(map['start_date'] as String),
        endDate: DateTime.parse(map['end_date'] as String),
        totalCount: (map['total_count'] as int?) ?? 0,
        remainingCount: (map['remaining_count'] as int?) ?? 0,
      );
}

/// Eczane modeli
class Pharmacy {
  final String name;
  final double lat;
  final double lng;
  final String? address;

  const Pharmacy({
    required this.name,
    required this.lat,
    required this.lng,
    this.address,
  });
}

class ScheduleItem {
  final int? id;
  final int medicineId;
  final String timeOfDay; // CSV: HH:mm,HH:mm
  final int daysMask; // Mon=bit0 .. Sun=bit6

  ScheduleItem({
    this.id,
    required this.medicineId,
    required this.timeOfDay,
    required this.daysMask,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'medicine_id': medicineId,
        'time_of_day': timeOfDay,
        'days_mask': daysMask,
      };

  static ScheduleItem fromMap(Map<String, dynamic> map) => ScheduleItem(
        id: map['id'] as int?,
        medicineId: map['medicine_id'] as int,
        timeOfDay: map['time_of_day'] as String,
        daysMask: map['days_mask'] as int,
      );

  ScheduleItem copyWith({
    int? id,
    int? medicineId,
    String? timeOfDay,
    int? daysMask,
  }) =>
      ScheduleItem(
        id: id ?? this.id,
        medicineId: medicineId ?? this.medicineId,
        timeOfDay: timeOfDay ?? this.timeOfDay,
        daysMask: daysMask ?? this.daysMask,
      );
}

enum IntakeStatus { taken, missed, snoozed }

class IntakeLog {
  final int? id;
  final int medicineId;
  final DateTime scheduledAt;
  final DateTime? takenAt;
  final String status; // 'taken' | 'missed' | 'snoozed'

  IntakeLog({
    this.id,
    required this.medicineId,
    required this.scheduledAt,
    this.takenAt,
    required this.status,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'medicine_id': medicineId,
        'scheduled_at': scheduledAt.toIso8601String(),
        'taken_at': takenAt?.toIso8601String(),
        'status': status,
      };

  static IntakeLog fromMap(Map<String, dynamic> map) => IntakeLog(
        id: map['id'] as int?,
        medicineId: map['medicine_id'] as int,
        scheduledAt: DateTime.parse(map['scheduled_at'] as String),
        takenAt: (map['taken_at'] as String?) != null
            ? DateTime.parse(map['taken_at'] as String)
            : null,
        status: map['status'] as String,
      );
}

class SideEffectLog {
  final int? id;
  final int? medicineId; // Optional: can be general or specific
  final DateTime date;
  final String description;
  final int severity; // 1-5

  SideEffectLog({
    this.id,
    this.medicineId,
    required this.date,
    required this.description,
    required this.severity,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'medicine_id': medicineId,
        'date': date.toIso8601String(),
        'description': description,
        'severity': severity,
      };

  static SideEffectLog fromMap(Map<String, dynamic> map) => SideEffectLog(
        id: map['id'] as int?,
        medicineId: map['medicine_id'] as int?,
        date: DateTime.parse(map['date'] as String),
        description: map['description'] as String,
        severity: map['severity'] as int,
      );
}

enum HealthCondition {
  pregnancy,
  highBloodPressure,
  diabetes,
  heartDisease,
  kidneyDisease,
  liverDisease,
  asthma,
  stroke,
  seizureDisorder,
  immuneDeficiency,
  ulcer,
  thyroidDisorder,
  none,
}
