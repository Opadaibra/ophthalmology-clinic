import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class OptionsRepository extends ChangeNotifier {
  final _db = DatabaseHelper.instance;

  // Cache for options
  Map<String, List<String>> _optionsCache = {};

  Future<void> loadOptions(String category) async {
    final results = await _db.query(
      'custom_options',
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'id ASC',
    );
    _optionsCache[category] = results.map((e) => e['value'] as String).toList();
    notifyListeners();
  }

  List<String> getOptions(String category) {
    return _optionsCache[category] ?? [];
  }

  void rememberList(String category, String text) {
    for (final part in text.split(RegExp(r'[،,\n]+'))) {
      addOption(category, part);
    }
  }

  void rememberText(String category, String text, {int? limit}) {
    _rememberText(category, text, limit: limit);
  }

  Future<void> _rememberText(String category, String text, {int? limit}) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    if (limit == null) {
      await addOption(category, trimmed);
      return;
    }

    await _db.delete(
      'custom_options',
      'category = ? AND value = ?',
      [category, trimmed],
    );
    try {
      await _db.insert('custom_options', {
        'category': category,
        'value': trimmed,
      });
    } catch (_) {}

    final rows = await _db.query(
      'custom_options',
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'id DESC',
    );
    if (rows.length > limit) {
      for (final row in rows.skip(limit)) {
        await _db.delete('custom_options', 'id = ?', [row['id']]);
      }
    }
    await loadOptions(category);
  }

  Future<void> deleteOption(String category, String value) async {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return;
    await _db.delete(
      'custom_options',
      'category = ? AND value = ?',
      [category, trimmed],
    );
    await loadOptions(category);
  }

  Future<void> clearCategory(String category) async {
    await _db.delete('custom_options', 'category = ?', [category]);
    await loadOptions(category);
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
