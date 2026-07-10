class DoctorModel {
  final int? id;
  final String fullName;
  final String? specialization;
  final String? licenseNumber;
  final String? phone;
  final String? email;
  final String? address;
  final String? clinicName;
  final String? clinicPhone;
  final String? clinicAddress;
  final String? signaturePath;
  final String? profileImagePath;
  final String? bio;
  final String? createdAt;
  final String? updatedAt;

  const DoctorModel({
    this.id,
    required this.fullName,
    this.specialization,
    this.licenseNumber,
    this.phone,
    this.email,
    this.address,
    this.clinicName,
    this.clinicPhone,
    this.clinicAddress,
    this.signaturePath,
    this.profileImagePath,
    this.bio,
    this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'full_name': fullName,
      'specialization': specialization,
      'license_number': licenseNumber,
      'phone': phone,
      'email': email,
      'address': address,
      'clinic_name': clinicName,
      'clinic_phone': clinicPhone,
      'clinic_address': clinicAddress,
      'signature_path': signaturePath,
      'profile_image_path': profileImagePath,
      'bio': bio,
      'created_at': createdAt ?? DateTime.now().toIso8601String(),
      'updated_at': updatedAt ?? DateTime.now().toIso8601String(),
    };
  }

  factory DoctorModel.fromMap(Map<String, dynamic> map) {
    return DoctorModel(
      id: map['id'] as int?,
      fullName: map['full_name'] as String? ?? '',
      specialization: map['specialization'] as String?,
      licenseNumber: map['license_number'] as String?,
      phone: map['phone'] as String?,
      email: map['email'] as String?,
      address: map['address'] as String?,
      clinicName: map['clinic_name'] as String?,
      clinicPhone: map['clinic_phone'] as String?,
      clinicAddress: map['clinic_address'] as String?,
      signaturePath: map['signature_path'] as String?,
      profileImagePath: map['profile_image_path'] as String?,
      bio: map['bio'] as String?,
      createdAt: map['created_at'] as String?,
      updatedAt: map['updated_at'] as String?,
    );
  }

  DoctorModel copyWith({
    int? id,
    String? fullName,
    String? specialization,
    String? licenseNumber,
    String? phone,
    String? email,
    String? address,
    String? clinicName,
    String? clinicPhone,
    String? clinicAddress,
    String? signaturePath,
    String? profileImagePath,
    String? bio,
    String? createdAt,
    String? updatedAt,
  }) {
    return DoctorModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      specialization: specialization ?? this.specialization,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      clinicName: clinicName ?? this.clinicName,
      clinicPhone: clinicPhone ?? this.clinicPhone,
      clinicAddress: clinicAddress ?? this.clinicAddress,
      signaturePath: signaturePath ?? this.signaturePath,
      profileImagePath: profileImagePath ?? this.profileImagePath,
      bio: bio ?? this.bio,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now().toIso8601String(),
    );
  }

  static DoctorModel get defaultDoctor => const DoctorModel(
    fullName: 'د. اسم الطبيب',
    specialization: 'استشاري طب وجراحة العيون',
    clinicName: 'عيادة طب العيون',
  );
}
