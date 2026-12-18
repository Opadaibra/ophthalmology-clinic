import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_config.dart';
import 'app_logger.dart';

/// جلسة بلا انتهاء صلاحية. تنتهي فقط عند «تسجيل الخروج».
///
/// تُحفظ في SharedPreferences وفي ملف بجانب قاعدة بيانات العيادة،
/// حتى تبقى مفتوحة إذا أُعيد تشغيل العملية أو ضاع أحد المخزنين.
class SessionService extends ChangeNotifier {
  static const loggedInKey = 'session_logged_in';
  static const loggedAtKey = 'session_logged_at';

  bool _isLoggedIn = false;

  bool get isLoggedIn => _isLoggedIn;

  Future<File?> _sessionFile() async {
    final documentsDir = await getApplicationDocumentsDirectory()
        .timeout(const Duration(seconds: 3));
    final folder = Directory(p.join(documentsDir.path, AppConfig.dbFolder));
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }
    return File(p.join(folder.path, 'session.json'));
  }

  Future<bool> _readSessionFile() async {
    try {
      final file = await _sessionFile();
      if (file == null || !await file.exists()) return false;
      final decoded = jsonDecode(await file.readAsString());
      return decoded is Map && decoded['loggedIn'] == true;
    } catch (e) {
      await AppLogger.log('session', 'read file failed: $e');
      return false;
    }
  }

  Future<void> _writeSessionFile(bool loggedIn) async {
    try {
      final file = await _sessionFile();
      if (file == null) return;
      await file.writeAsString(jsonEncode({
        'loggedIn': loggedIn,
        'loggedAt': DateTime.now().toIso8601String(),
        'clinic': AppConfig.clinicType,
      }));
    } catch (e) {
      await AppLogger.log('session', 'write file failed: $e');
    }
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final fromPrefs = prefs.getBool(loggedInKey) ?? false;
    final fromFile = await _readSessionFile();
    _isLoggedIn = fromPrefs || fromFile;
    if (_isLoggedIn && !fromPrefs) {
      await prefs.setBool(loggedInKey, true);
    }
    if (_isLoggedIn && !fromFile) {
      await _writeSessionFile(true);
    }
    await AppLogger.log(
      'session',
      'init loggedIn=$_isLoggedIn prefs=$fromPrefs file=$fromFile clinic=${AppConfig.clinicType}',
    );
  }

  Future<void> login() async {
    final prefs = await SharedPreferences.getInstance();
    final at = DateTime.now().toIso8601String();
    await prefs.setBool(loggedInKey, true);
    await prefs.setString(loggedAtKey, at);
    await _writeSessionFile(true);
    _isLoggedIn = true;
    await AppLogger.log('session', 'login at=$at clinic=${AppConfig.clinicType}');
    notifyListeners();
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(loggedInKey, false);
    await prefs.remove(loggedAtKey);
    await _writeSessionFile(false);
    _isLoggedIn = false;
    await AppLogger.log('session', 'logout clinic=${AppConfig.clinicType}');
    notifyListeners();
  }
}
