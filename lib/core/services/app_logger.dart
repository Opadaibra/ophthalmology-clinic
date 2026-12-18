import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../constants/app_config.dart';

/// سجل نصي محلي لتشخيص إعادة التشغيل والأخطاء غير المعالجة.
/// الملفات: Documents/<dbFolder>/logs/app_YYYY-MM-DD.log — آخر 14 يوماً فقط.
class AppLogger {
  AppLogger._();

  static const int _keptDays = 14;
  static Future<void> _tail = Future<void>.value();
  static Directory? _dir;
  static String? _prunedForDay;

  static Future<void> init() {
    final next = _tail.then((_) async {
      try {
        final dir = await _directory();
        final now = DateTime.now();
        await _prune(dir, now);
        _prunedForDay = _day(now);
      } catch (_) {}
    });
    _tail = next;
    return next;
  }

  static Future<void> log(String tag, String message) {
    final next = _tail.then((_) async {
      try {
        await _write(tag, message);
      } catch (_) {}
    });
    _tail = next;
    return next;
  }

  static Future<void> _write(String tag, String message) async {
    final dir = await _directory();
    final now = DateTime.now();
    final day = _day(now);
    if (_prunedForDay != day) {
      await _prune(dir, now);
      _prunedForDay = day;
    }
    final file = File(p.join(dir.path, 'app_$day.log'));
    await file.writeAsString(_format(now, tag, message), mode: FileMode.append);
  }

  static Future<Directory> _directory() async {
    final cached = _dir;
    if (cached != null) return cached;
    final documents = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(documents.path, AppConfig.dbFolder, 'logs'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    _dir = dir;
    return dir;
  }

  static Future<void> _prune(Directory dir, DateTime now) async {
    final cutoff = DateTime(now.year, now.month, now.day)
        .subtract(const Duration(days: _keptDays - 1));
    await for (final entity in dir.list()) {
      if (entity is! File) continue;
      final name = p.basename(entity.path);
      final match = RegExp(r'^app_(\d{4}-\d{2}-\d{2})\.log$').firstMatch(name);
      if (match == null) continue;
      final date = DateTime.tryParse(match.group(1)!);
      if (date != null && date.isBefore(cutoff)) {
        try {
          await entity.delete();
        } catch (_) {}
      }
    }
  }

  static String _format(DateTime now, String tag, String message) {
    final lines = message.replaceAll('\r\n', '\n').split('\n');
    final buffer = StringBuffer('${_stamp(now)} [$tag] ${lines.first}\n');
    for (final line in lines.skip(1)) {
      buffer.writeln('    $line');
    }
    return buffer.toString();
  }

  static String _stamp(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${_day(d)} ${two(d.hour)}:${two(d.minute)}:${two(d.second)}';
  }

  static String _day(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year.toString().padLeft(4, '0')}-${two(d.month)}-${two(d.day)}';
  }
}
