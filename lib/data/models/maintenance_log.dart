enum MaintenanceType {
  verification,
  preventive,
  corrective,
  followUp,
}

extension MaintenanceTypeExt on MaintenanceType {
  String get label {
    switch (this) {
      case MaintenanceType.verification: return 'Verificación';
      case MaintenanceType.preventive:   return 'Preventivo';
      case MaintenanceType.corrective:   return 'Correctivo';
      case MaintenanceType.followUp:     return 'Seguimiento';
    }
  }

  String get key {
    switch (this) {
      case MaintenanceType.verification: return 'verification';
      case MaintenanceType.preventive:   return 'preventive';
      case MaintenanceType.corrective:   return 'corrective';
      case MaintenanceType.followUp:     return 'followUp';
    }
  }

  static MaintenanceType fromKey(String key) {
    return MaintenanceType.values.firstWhere(
      (t) => t.key == key,
      orElse: () => MaintenanceType.verification,
    );
  }
}

class MaintenanceLog {
  final int? id;
  final int equipmentId;
  final MaintenanceType type;
  final String date;
  final String process;
  final String userResponsible;
  final String maintenanceResponsible;
  final String description;

  const MaintenanceLog({
    this.id,
    required this.equipmentId,
    required this.type,
    required this.date,
    this.process = '',
    this.userResponsible = '',
    this.maintenanceResponsible = '',
    this.description = '',
  });

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'equipmentId': equipmentId,
    'type': type.key,
    'date': date,
    'process': process,
    'userResponsible': userResponsible,
    'maintenanceResponsible': maintenanceResponsible,
    'description': description,
  };

  factory MaintenanceLog.fromMap(Map<String, dynamic> m) => MaintenanceLog(
    id: m['id'] as int?,
    equipmentId: m['equipmentId'] as int,
    type: MaintenanceTypeExt.fromKey(m['type'] as String),
    date: m['date'] as String,
    process: m['process'] as String? ?? '',
    userResponsible: m['userResponsible'] as String? ?? '',
    maintenanceResponsible: m['maintenanceResponsible'] as String? ?? '',
    description: m['description'] as String? ?? '',
  );
}
