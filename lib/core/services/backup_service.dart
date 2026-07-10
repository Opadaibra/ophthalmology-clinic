import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import 'package:sqflite/sqflite.dart';
import '../../data/database/database_helper.dart';

class BackupService {
  final DatabaseHelper _db = DatabaseHelper.instance;

  Future<String?> exportData() async {
    try {
      final tables = [
        'patients',
        'examinations',
        'prescriptions',
        'custom_options',
        'drugs',
        'doctors'
      ];
      
      final Map<String, dynamic> backupData = {};
      
      for (final table in tables) {
        final rows = await _db.query(table);
        backupData[table] = rows;
      }
      
      final String jsonStr = jsonEncode(backupData);
      
      String? outputFile = await FilePicker.saveFile(
        dialogTitle: 'احفظ النسخة الاحتياطية',
        fileName: 'ophthalmology_clinic_backup_${DateTime.now().millisecondsSinceEpoch}.json',
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      
      if (outputFile == null) {
        return null; // User canceled
      }
      
      final File file = File(outputFile);
      await file.writeAsString(jsonStr);
      
      return outputFile;
    } catch (e) {
      debugPrint('Export Error: $e');
      throw Exception('فشل في تصدير البيانات: $e');
    }
  }

  Future<bool> importData() async {
    try {
      FilePickerResult? result = await FilePicker.pickFiles(
        dialogTitle: 'اختر ملف النسخة الاحتياطية',
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      
      if (result == null || result.files.single.path == null) {
        return false; // User canceled
      }
      
      final File file = File(result.files.single.path!);
      final String jsonStr = await file.readAsString();
      final Map<String, dynamic> backupData = jsonDecode(jsonStr);
      
      final database = await _db.database;
      
      await database.transaction((txn) async {
        // Disable foreign keys temporarily
        await txn.execute('PRAGMA foreign_keys = OFF');
        
        final tables = [
          'patients',
          'examinations',
          'prescriptions',
          'custom_options',
          'drugs',
          'doctors'
        ];
        
        for (final table in tables) {
          if (backupData.containsKey(table)) {
            // Clear existing data
            await txn.delete(table);
            
            // Insert new data
            final List<dynamic> rows = backupData[table];
            for (final row in rows) {
              await txn.insert(table, Map<String, dynamic>.from(row), conflictAlgorithm: ConflictAlgorithm.replace);
            }
          }
        }
        
        await txn.execute('PRAGMA foreign_keys = ON');
      });
      
      return true;
    } catch (e) {
      debugPrint('Import Error: $e');
      throw Exception('فشل في استيراد البيانات: تأكد من صحة الملف');
    }
  }
}
