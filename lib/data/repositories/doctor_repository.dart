import 'package:flutter/foundation.dart';
import '../database/database_helper.dart';
import '../models/doctor_model.dart';
import '../../core/constants/app_config.dart';

class DoctorRepository extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  DoctorModel? _doctor;
  bool _isLoading = false;
  String? _error;

  DoctorModel? get doctor => _doctor;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadDoctor() async {
    _isLoading = true;
    notifyListeners();
    try {
      final maps = await _db.query('doctors', orderBy: 'id ASC', limit: 1);
      if (maps.isNotEmpty) {
        _doctor = DoctorModel.fromMap(maps.first).copyWith(
          fullName: AppConfig.doctorName,
          specialization: AppConfig.doctorSpecialization,
          clinicName: AppConfig.clinicName,
        );
      } else {
        _doctor = DoctorModel.defaultDoctor.copyWith(
          fullName: AppConfig.doctorName,
          specialization: AppConfig.doctorSpecialization,
          clinicName: AppConfig.clinicName,
        );
      }
      _error = null;
    } catch (e) {
      _error = e.toString();
      _doctor = DoctorModel.defaultDoctor.copyWith(
        fullName: AppConfig.doctorName,
        specialization: AppConfig.doctorSpecialization,
        clinicName: AppConfig.clinicName,
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveDoctor(DoctorModel doctor) async {
    _isLoading = true;
    notifyListeners();
    try {
      final now = DateTime.now().toIso8601String();
      // تأكيد قيم الكونفج عند الحفظ حتى لا تتغير بالخطأ
      final enforcedDoctor = doctor.copyWith(
        fullName: AppConfig.doctorName,
        specialization: AppConfig.doctorSpecialization,
        clinicName: AppConfig.clinicName,
        updatedAt: now,
      );
      
      if (doctor.id != null) {
        await _db.update(
          'doctors',
          enforcedDoctor.toMap(),
          'id = ?',
          [doctor.id],
        );
      } else {
        await _db.insert('doctors', enforcedDoctor.copyWith(createdAt: now).toMap());
      }
      await loadDoctor();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
