import '../../core/utils/date_utils.dart';

class PatientModel {
  final int? id;
  final String fullName;
  final String? bloodGroup;
  final String? birthDate;
  final int ageYears;
  final int ageMonths;
  final String gender;
  final String? occupation;
  final String? phone;
  final String? alternatePhone;
  final String? email;
  final String? address;
  final String? chronicDiseases;
  final String? drugAllergies;
  final String? surgicalHistory;
  final String? familyHistory;
  final String? notes;
  final String? maritalStatus;
  final String? clinicBranch;
  final String? createdAt;
  final String? updatedAt;
  final int isActive;

  const PatientModel({
    this.id,
    required this.fullName,
    this.bloodGroup,
    this.birthDate,
    this.ageYears = 0,
    this.ageMonths = 0,
    required this.gender,
    this.occupation,
    this.phone,
    this.alternatePhone,
    this.email,
    this.address,
    this.chronicDiseases,
    this.drugAllergies,
    this.surgicalHistory,
    this.familyHistory,
    this.notes,
    this.maritalStatus,
    this.clinicBranch,
    this.createdAt,
    this.updatedAt,
    this.isActive = 1,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'full_name': fullName,
      'blood_group': bloodGroup,
      'birth_date': birthDate,
      'age_years': ageYears,
      'age_months': ageMonths,
      'gender': gender,
      'occupation': occupation,
      'phone': phone ?? '',
      'alternate_phone': alternatePhone,
      'email': email,
      'address': address,
      'chronic_diseases': chronicDiseases,
      'drug_allergies': drugAllergies,
      'surgical_history': surgicalHistory,
      'family_history': familyHistory,
      'notes': notes,
      'marital_status': maritalStatus,
      'clinic_branch': clinicBranch ?? 'دمشق',
      'created_at': createdAt ?? DateTime.now().toIso8601String(),
      'updated_at': updatedAt ?? DateTime.now().toIso8601String(),
      'is_active': isActive,
    };
  }

  factory PatientModel.fromMap(Map<String, dynamic> map) {
    return PatientModel(
      id: map['id'] as int?,
      fullName: map['full_name'] as String? ?? '',
      bloodGroup: map['blood_group'] as String?,
      birthDate: map['birth_date'] as String?,
      ageYears: map['age_years'] as int? ?? 0,
      ageMonths: map['age_months'] as int? ?? 0,
      gender: map['gender'] as String? ?? 'ذكر',
      occupation: map['occupation'] as String?,
      phone: map['phone'] as String? ?? '',
      alternatePhone: map['alternate_phone'] as String?,
      email: map['email'] as String?,
      address: map['address'] as String?,
      chronicDiseases: map['chronic_diseases'] as String?,
      drugAllergies: map['drug_allergies'] as String?,
      surgicalHistory: map['surgical_history'] as String?,
      familyHistory: map['family_history'] as String?,
      notes: map['notes'] as String?,
      maritalStatus: map['marital_status'] as String?,
      clinicBranch: map['clinic_branch'] as String? ?? 'دمشق',
      createdAt: map['created_at'] as String?,
      updatedAt: map['updated_at'] as String?,
      isActive: map['is_active'] as int? ?? 1,
    );
  }

  PatientModel copyWith({
    int? id,
    String? fullName,
    String? bloodGroup,
    String? birthDate,
    int? ageYears,
    int? ageMonths,
    String? gender,
    String? occupation,
    String? phone,
    String? alternatePhone,
    String? email,
    String? address,
    String? chronicDiseases,
    String? drugAllergies,
    String? surgicalHistory,
    String? familyHistory,
    String? notes,
    String? maritalStatus,
    String? clinicBranch,
    String? createdAt,
    String? updatedAt,
    int? isActive,
  }) {
    return PatientModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      birthDate: birthDate ?? this.birthDate,
      ageYears: ageYears ?? this.ageYears,
      ageMonths: ageMonths ?? this.ageMonths,
      gender: gender ?? this.gender,
      occupation: occupation ?? this.occupation,
      phone: phone ?? this.phone,
      alternatePhone: alternatePhone ?? this.alternatePhone,
      email: email ?? this.email,
      address: address ?? this.address,
      chronicDiseases: chronicDiseases ?? this.chronicDiseases,
      drugAllergies: drugAllergies ?? this.drugAllergies,
      surgicalHistory: surgicalHistory ?? this.surgicalHistory,
      familyHistory: familyHistory ?? this.familyHistory,
      notes: notes ?? this.notes,
      maritalStatus: maritalStatus ?? this.maritalStatus,
      clinicBranch: clinicBranch ?? this.clinicBranch,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now().toIso8601String(),
      isActive: isActive ?? this.isActive,
    );
  }

  String get ageDisplay {
    if (ageYears == 0) return '$ageMonths شهر';
    if (ageYears < 2) return '$ageYears سنة و$ageMonths شهر';
    return '$ageYears سنة';
  }

  /// العمر المحفوظ، أو المحسوب من تاريخ الميلاد إن لم يُحفظ العمر.
  String get resolvedAgeDisplay {
    var years = ageYears;
    var months = ageMonths;
    if (years == 0 && months == 0) {
      final birth = AppDateUtils.parseIso(birthDate);
      if (birth != null) {
        final age = AppDateUtils.calculateAge(birth);
        years = age['years'] ?? 0;
        months = age['months'] ?? 0;
      }
    }
    if (years == 0 && months == 0) return '';
    return AppDateUtils.formatAge(years, months);
  }

  @override
  String toString() => 'PatientModel(id: $id, fullName: $fullName)';
}
