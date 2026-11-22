class PrescriptionModel {
  final int? id;
  final int? examinationId;
  final String drugName;
  final String? dosage;
  final String? frequency;
  final String? duration;
  final String? notes;
  final String? category;
  final String? createdAt;

  const PrescriptionModel({
    this.id,
    this.examinationId,
    required this.drugName,
    this.dosage,
    this.frequency,
    this.duration,
    this.notes,
    this.category,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      if (examinationId != null) 'examination_id': examinationId,
      'drug_name': drugName,
      'dosage': dosage,
      'frequency': frequency,
      'duration': duration,
      'notes': notes,
      'category': category,
      'created_at': createdAt ?? DateTime.now().toIso8601String(),
    };
  }

  factory PrescriptionModel.fromMap(Map<String, dynamic> map) {
    return PrescriptionModel(
      id: map['id'] as int?,
      examinationId: map['examination_id'] as int?,
      drugName: map['drug_name'] as String? ?? '',
      dosage: map['dosage'] as String?,
      frequency: map['frequency'] as String?,
      duration: map['duration'] as String?,
      notes: map['notes'] as String?,
      category: map['category'] as String?,
      createdAt: map['created_at'] as String?,
    );
  }

  PrescriptionModel copyWith({
    int? id,
    int? examinationId,
    String? drugName,
    String? dosage,
    String? frequency,
    String? duration,
    String? notes,
    String? category,
    String? createdAt,
  }) {
    return PrescriptionModel(
      id: id ?? this.id,
      examinationId: examinationId ?? this.examinationId,
      drugName: drugName ?? this.drugName,
      dosage: dosage ?? this.dosage,
      frequency: frequency ?? this.frequency,
      duration: duration ?? this.duration,
      notes: notes ?? this.notes,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  bool get isEmpty => drugName.trim().isEmpty;

  static PrescriptionModel empty() => const PrescriptionModel(drugName: '');
}

class PatientMedicine {
  final String name;
  final String? category;
  final String date;

  const PatientMedicine({
    required this.name,
    this.category,
    required this.date,
  });

  String get day => date.length >= 10 ? date.substring(0, 10) : date;
}
