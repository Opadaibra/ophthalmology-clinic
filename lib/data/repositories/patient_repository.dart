import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../database/database_helper.dart';
import '../models/patient_model.dart';
import '../models/audit_log_model.dart';

class PatientRepository extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<PatientModel> _patients = [];
  List<PatientModel> _searchResults = [];
  bool _isLoading = false;
  String? _error;
  int _totalCount = 0;

  List<PatientModel> get patients => _patients;
  List<PatientModel> get searchResults => _searchResults;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get totalCount => _totalCount;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // ======== جلب المرضى ========

  Future<void> loadAllPatients({int? limit, int? offset, String? clinicBranch}) async {
    _setLoading(true);
    try {
      final branch = clinicBranch?.trim();
      final filterBranch = branch != null && branch.isNotEmpty;
      final where = filterBranch
          ? 'is_active = ? AND clinic_branch = ?'
          : 'is_active = ?';
      final args = filterBranch ? [1, branch] : [1];
      final maps = await _db.query(
        'patients',
        where: where,
        whereArgs: args,
        orderBy: 'full_name ASC',
        limit: limit,
        offset: offset,
      );
      _patients = maps.map((m) => PatientModel.fromMap(m)).toList();
      _totalCount = await _db.count('patients', where: where, whereArgs: args);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<PatientModel?> getPatientById(int id) async {
    try {
      final maps = await _db.query('patients', where: 'id = ?', whereArgs: [id]);
      if (maps.isEmpty) return null;
      return PatientModel.fromMap(maps.first);
    } catch (e) {
      _error = e.toString();
      return null;
    }
  }

  // ======== البحث ========

  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }
    _setLoading(true);
    try {
      final q = '%${query.trim()}%';
      final maps = await _db.rawQuery(
        '''SELECT * FROM patients 
           WHERE is_active = 1 AND (
             full_name LIKE ? OR 
             phone LIKE ? OR
             alternate_phone LIKE ?
           )
           ORDER BY full_name ASC
           LIMIT 10''',
        [q, q, q],
      );
      _searchResults = maps.map((m) => PatientModel.fromMap(m)).toList();
      _error = null;
    } catch (e) {
      _error = e.toString();
      _searchResults = [];
    } finally {
      _setLoading(false);
    }
  }

  Future<List<PatientModel>> searchSync(String query) async {
    if (query.trim().isEmpty) return [];
    try {
      final q = '%${query.trim()}%';
      final maps = await _db.rawQuery(
        '''SELECT * FROM patients 
           WHERE is_active = 1 AND (
             full_name LIKE ? OR phone LIKE ? OR alternate_phone LIKE ?
           )
           ORDER BY full_name ASC LIMIT 15''',
        [q, q, q],
      );
      return maps.map((m) => PatientModel.fromMap(m)).toList();
    } catch (_) {
      return [];
    }
  }

  void clearSearch() {
    _searchResults = [];
    notifyListeners();
  }

  // ======== إضافة وتعديل ========

  Future<int?> addPatient(PatientModel patient) async {
    _setLoading(true);
    try {
      final now = DateTime.now().toIso8601String();
      final map = patient.toMap()
        ..['created_at'] = now
        ..['updated_at'] = now;
      final id = await _db.insert('patients', map);
      await _logAudit(AuditLogModel.insert, 'patients', id, null, patient.toMap());
      await loadAllPatients();
      return id;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return null;
    }
  }

  Future<bool> updatePatient(PatientModel patient) async {
    _setLoading(true);
    try {
      final old = await getPatientById(patient.id!);
      final map = patient.toMap()..['updated_at'] = DateTime.now().toIso8601String();
      await _db.update('patients', map, 'id = ?', [patient.id]);
      await _logAudit(AuditLogModel.update, 'patients', patient.id!, old?.toMap(), map);
      await loadAllPatients();
      return true;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  Future<bool> deletePatient(int id) async {
    _setLoading(true);
    try {
      final old = await getPatientById(id);
      await _db.update('patients', {'is_active': 0, 'updated_at': DateTime.now().toIso8601String()}, 'id = ?', [id]);
      await _logAudit(AuditLogModel.delete, 'patients', id, old?.toMap(), null);
      await loadAllPatients();
      return true;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  // ======== إحصائيات ========

  Future<Map<String, int>> getTodayStats() async {
    try {
      final today = DateTime.now();
      final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
      final newPatients = await _db.rawQuery(
        "SELECT COUNT(*) as c FROM patients WHERE created_at LIKE ? AND is_active = 1",
        ['$todayStr%'],
      );
      final exams = await _db.rawQuery(
        "SELECT COUNT(*) as c FROM examinations WHERE examination_date LIKE ?",
        ['$todayStr%'],
      );
      final presc = await _db.rawQuery(
        "SELECT COUNT(*) as c FROM prescriptions WHERE created_at LIKE ?",
        ['$todayStr%'],
      );
      return {
        'new_patients': (newPatients.first['c'] as int?) ?? 0,
        'examinations': (exams.first['c'] as int?) ?? 0,
        'prescriptions': (presc.first['c'] as int?) ?? 0,
        'total_patients': _totalCount,
      };
    } catch (_) {
      return {'new_patients': 0, 'examinations': 0, 'prescriptions': 0, 'total_patients': 0};
    }
  }

  // ======== سجل التدقيق ========
  Future<void> _logAudit(String action, String table, int recordId,
      Map<String, dynamic>? oldData, Map<String, dynamic>? newData) async {
    try {
      await _db.insert('audit_log', {
        'table_name': table,
        'record_id': recordId,
        'action': action,
        'old_data': oldData != null ? jsonEncode(oldData) : null,
        'new_data': newData != null ? jsonEncode(newData) : null,
        'timestamp': DateTime.now().toIso8601String(),
        'user_id': 'system',
      });
    } catch (_) {}
  }
}
