import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class OptionsRepository extends ChangeNotifier {
  final _db = DatabaseHelper.instance;

  // Cache for options
  Map<String, List<String>> _optionsCache = {};

  Future<void> loadOptions(String category) async {
    final results = await _db.query('custom_options', where: 'category = ?', whereArgs: [category]);
    _optionsCache[category] = results.map((e) => e['value'] as String).toList();
    notifyListeners();
  }

  List<String> getOptions(String category) {
    return _optionsCache[category] ?? [];
  }

  Future<void> addOption(String category, String value) async {
    if (value.trim().isEmpty) return;
    
    // Check if it already exists
    if (_optionsCache[category]?.contains(value.trim()) ?? false) return;

    try {
      await _db.insert('custom_options', {
        'category': category,
        'value': value.trim(),
      });
      // Reload options
      await loadOptions(category);
    } catch (e) {
      // Might be a unique constraint violation, which is fine
    }
  }

  // --- Drugs ---
  List<String> _drugsCache = [];
  List<String> get drugs => _drugsCache;

  Future<void> loadDrugs() async {
    final results = await _db.query('drugs');
    _drugsCache = results.map((e) => e['name'] as String).toList();
    notifyListeners();
  }

  Future<void> addDrug(String name) async {
    if (name.trim().isEmpty) return;
    if (_drugsCache.contains(name.trim())) return;

    try {
      await _db.insert('drugs', {'name': name.trim()});
      await loadDrugs();
    } catch (e) {
      // Unique constraint
    }
  }
}
