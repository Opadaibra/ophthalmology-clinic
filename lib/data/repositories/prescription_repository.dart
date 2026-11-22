import 'package:flutter/foundation.dart';
import '../database/database_helper.dart';
import '../models/prescription_model.dart';

class PrescriptionRepository extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<PrescriptionModel> _prescriptions = [];
  bool _isLoading = false;
  String? _error;

  List<PrescriptionModel> get prescriptions => _prescriptions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadForExamination(int examinationId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final maps = await _db.query(
        'prescriptions',
        where: 'examination_id = ?',
        whereArgs: [examinationId],
        orderBy: 'id ASC',
      );
      _prescriptions = maps.map((m) => PrescriptionModel.fromMap(m)).toList();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<PatientMedicine>> historyForPatient(int patientId) async {
    try {
      final maps = await _db.rawQuery('''
        SELECT p.drug_name, p.category, e.examination_date
        FROM prescriptions p
        INNER JOIN examinations e ON e.id = p.examination_id
        WHERE e.patient_id = ?
          AND TRIM(p.drug_name) != ''
        ORDER BY e.examination_date DESC, p.id ASC
      ''', [patientId]);
      return maps
          .map((m) => PatientMedicine(
                name: (m['drug_name'] as String? ?? '').trim(),
                category: m['category'] as String?,
                date: m['examination_date'] as String? ?? '',
              ))
          .where((m) => m.name.isNotEmpty)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<PrescriptionModel>> getByExaminationId(int examinationId) async {
    try {
      final maps = await _db.query(
        'prescriptions',
        where: 'examination_id = ?',
        whereArgs: [examinationId],
        orderBy: 'id ASC',
      );
      return maps.map((m) => PrescriptionModel.fromMap(m)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<bool> savePrescriptions(int examinationId, List<PrescriptionModel> items) async {
    try {
      await _db.delete('prescriptions', 'examination_id = ?', [examinationId]);
      for (final item in items) {
        if (!item.isEmpty) {
          await _db.insert('prescriptions', item.copyWith(examinationId: examinationId).toMap());
        }
      }
      await loadForExamination(examinationId);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  Future<int?> addPrescription(PrescriptionModel prescription) async {
    try {
      final id = await _db.insert('prescriptions', prescription.toMap());
      await loadForExamination(prescription.examinationId!);
      return id;
    } catch (e) {
      _error = e.toString();
      return null;
    }
  }

  Future<bool> deletePrescription(int id, int examinationId) async {
    try {
      await _db.delete('prescriptions', 'id = ?', [id]);
      await loadForExamination(examinationId);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }
}
