import 'package:flutter/foundation.dart';
import '../database/database_helper.dart';
import '../models/examination_model.dart';

class ExaminationRepository extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<ExaminationModel> _examinations = [];
  bool _isLoading = false;
  String? _error;

  List<ExaminationModel> get examinations => _examinations;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }

  Future<void> loadForPatient(int patientId) async {
    _setLoading(true);
    try {
      final maps = await _db.query(
        'examinations',
        where: 'patient_id = ?',
        whereArgs: [patientId],
        orderBy: 'examination_date DESC',
      );
      _examinations = maps.map((m) => ExaminationModel.fromMap(m)).toList();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }



  Future<ExaminationModel?> getLastExamination(int patientId) async {
    try {
      final maps = await _db.query(
        'examinations',
        where: 'patient_id = ?',
        whereArgs: [patientId],
        orderBy: 'examination_date DESC, id DESC',
        limit: 1,
      );
      if (maps.isEmpty) return null;
      return ExaminationModel.fromMap(maps.first);
    } catch (_) {
      return null;
    }
  }

  Future<List<ExaminationModel>> getRecentExaminations({int limit = 10}) async {
    try {
      final maps = await _db.rawQuery('''
        SELECT e.*, p.full_name as patient_name
        FROM examinations e
        JOIN patients p ON e.patient_id = p.id
        ORDER BY e.created_at DESC
        LIMIT ?
      ''', [limit]);
      return maps.map((m) => ExaminationModel.fromMap(m)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<ExaminationModel?> getById(int id) async {
    try {
      final maps = await _db.query('examinations', where: 'id = ?', whereArgs: [id]);
      if (maps.isEmpty) return null;
      return ExaminationModel.fromMap(maps.first);
    } catch (_) {
      return null;
    }
  }

  Future<int?> addExamination(ExaminationModel exam) async {
    _setLoading(true);
    try {
      final map = exam.toMap()..['created_at'] = DateTime.now().toIso8601String();
      final id = await _db.insert('examinations', map);
      await loadForPatient(exam.patientId);
      return id;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return null;
    }
  }

  Future<bool> updateExamination(ExaminationModel exam) async {
    _setLoading(true);
    try {
      await _db.update('examinations', exam.toMap(), 'id = ?', [exam.id]);
      await loadForPatient(exam.patientId);
      return true;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  Future<bool> deleteExamination(int id, int patientId) async {
    _setLoading(true);
    try {
      await _db.delete('examinations', 'id = ?', [id]);
      await loadForPatient(patientId);
      return true;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  Future<int> countForPatient(int patientId) async {
    return await _db.count('examinations', where: 'patient_id = ?', whereArgs: [patientId]);
  }
}
