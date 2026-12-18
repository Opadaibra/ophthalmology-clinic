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
  List<DrugOption> _drugOptions = [];
  List<String> get drugs => _drugOptions.map((d) => d.name).toList();

  List<DrugOption> drugsIn(String category) {
    return _drugOptions.where((d) => d.category == category).toList();
  }

  List<DrugOption> get uncategorizedDrugs =>
      _drugOptions.where((d) => d.category == null || d.category!.isEmpty).toList();

  Future<void> loadDrugs() async {
    final results = await _db.query('drugs', orderBy: 'name ASC');
    _drugOptions = results
        .map((e) => DrugOption(
              name: e['name'] as String,
              category: e['category'] as String?,
            ))
        .toList();
    notifyListeners();
  }

  Future<void> addDrug(String name, {String? category}) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final existing = _drugOptions.where((d) => d.name == trimmed).toList();
    try {
      if (existing.isEmpty) {
        await _db.insert('drugs', {'name': trimmed, 'category': category});
      } else if (category != null &&
          category.isNotEmpty &&
          existing.first.category != category) {
        await _db.update('drugs', {'category': category}, 'name = ?', [trimmed]);
      } else {
        return;
      }
      await loadDrugs();
    } catch (_) {}
  }

  Future<void> deleteDrug(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    await _db.delete('drugs', 'name = ?', [trimmed]);
    await loadDrugs();
  }

  Future<void> deleteDrugsInCategory(String category) async {
    final names = drugsIn(category).map((d) => d.name).toList();
    for (final name in names) {
      await _db.delete('drugs', 'name = ?', [name]);
    }
    if (names.isNotEmpty) await loadDrugs();
  }
}

class DrugOption {
  final String name;
  final String? category;

  const DrugOption({required this.name, this.category});
}
