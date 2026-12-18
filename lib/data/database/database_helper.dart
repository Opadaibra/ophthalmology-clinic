import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../../core/constants/app_config.dart';
import '../../core/services/app_logger.dart';

class DatabaseHelper {
  static String get _dbName => AppConfig.dbFileName;
  static const int _dbVersion = 13;

  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;
  static Future<Database>? _opening;

  Future<Database> get database async {
    final current = _database;
    if (current != null && current.isOpen) return current;
    return _opening ??= _openFresh();
  }

  Future<Database> _openFresh() async {
    try {
      if (_database != null) {
        await AppLogger.log('db', 'connection closed, reopening');
        _database = null;
      }
      final db = await _initDatabase();
      _database = db;
      await AppLogger.log('db', 'opened ${AppConfig.dbFileName}');
      return db;
    } catch (e, st) {
      _database = null;
      await AppLogger.log('db', 'open failed: $e\n$st');
      rethrow;
    } finally {
      _opening = null;
    }
  }

  bool _isClosedError(Object error) {
    final text = error.toString().toLowerCase();
    return text.contains('database_closed') ||
        text.contains('database is closed');
  }

  Future<void> _dropClosed() async {
    final db = _database;
    _database = null;
    if (db == null) return;
    try {
      if (db.isOpen) await db.close();
    } catch (e) {
      await AppLogger.log('db', 'close after failure: $e');
    }
  }

  Future<T> _run<T>(String op, Future<T> Function(Database db) action) async {
    try {
      final db = await database;
      return await action(db);
    } catch (e, st) {
      if (!_isClosedError(e)) {
        await AppLogger.log('db', '$op failed: $e\n$st');
        rethrow;
      }
      await AppLogger.log('db', '$op database_closed, reopening once: $e');
      await _dropClosed();
      try {
        final db = await database;
        return await action(db);
      } catch (e2, st2) {
        await AppLogger.log('db', '$op failed after reopen: $e2\n$st2');
        rethrow;
      }
    }
  }

  Future<Database> _initDatabase() async {
    final documentsDir = await getApplicationDocumentsDirectory();
    final dbPath = join(documentsDir.path, AppConfig.dbFolder, _dbName);
    return await openDatabase(
      dbPath,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onConfigure: _onConfigure,
      onOpen: _ensureMedicineColumns,
    );
  }

  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _ensureMedicineColumns(Database db) async {
    try {
      await db.execute('ALTER TABLE drugs ADD COLUMN category TEXT');
    } catch (_) {}
    try {
      await db.execute('ALTER TABLE prescriptions ADD COLUMN category TEXT');
    } catch (_) {}
  }

  Future<void> _onCreate(Database db, int version) async {
    await _createTables(db);
    await _insertDefaultDoctor(db);
    if (AppConfig.isEye) {
      await _insertDefaultDrugs(db);
      await _seedFindingOptions(db);
    }
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // 1. Remove UNIQUE NOT NULL from national_id in patients table
      await db.execute('ALTER TABLE patients RENAME TO patients_old');
      await db.execute('''
        CREATE TABLE patients (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          full_name TEXT NOT NULL,
          national_id TEXT,
          birth_date TEXT,
          age_years INTEGER DEFAULT 0,
          age_months INTEGER DEFAULT 0,
          gender TEXT DEFAULT 'ذكر',
          occupation TEXT,
          phone TEXT NOT NULL,
          alternate_phone TEXT,
          email TEXT,
          address TEXT,
          chronic_diseases TEXT,
          drug_allergies TEXT,
          surgical_history TEXT,
          family_history TEXT,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL,
          is_active INTEGER DEFAULT 1
        )
      ''');
      await db.execute('INSERT INTO patients SELECT * FROM patients_old');
      await db.execute('DROP TABLE patients_old');

      // 2. Create custom_options table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS custom_options (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          category TEXT NOT NULL,
          value TEXT NOT NULL,
          UNIQUE(category, value)
        )
      ''');

      // 3. Create drugs table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS drugs (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT UNIQUE NOT NULL
        )
      ''');
    }

    if (oldVersion < 3) {
      // 1. Recreate patients table to remove national_id and add blood_group
      await db.execute('ALTER TABLE patients RENAME TO patients_old2');
      await db.execute('''
        CREATE TABLE patients (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          full_name TEXT NOT NULL,
          blood_group TEXT,
          birth_date TEXT,
          age_years INTEGER DEFAULT 0,
          age_months INTEGER DEFAULT 0,
          gender TEXT DEFAULT 'ذكر',
          occupation TEXT,
          phone TEXT NOT NULL,
          alternate_phone TEXT,
          email TEXT,
          address TEXT,
          chronic_diseases TEXT,
          drug_allergies TEXT,
          surgical_history TEXT,
          family_history TEXT,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL,
          is_active INTEGER DEFAULT 1
        )
      ''');
      await db.execute('''
        INSERT INTO patients (id, full_name, birth_date, age_years, age_months, gender, occupation, phone, alternate_phone, email, address, chronic_diseases, drug_allergies, surgical_history, family_history, created_at, updated_at, is_active)
        SELECT id, full_name, birth_date, age_years, age_months, gender, occupation, phone, alternate_phone, email, address, chronic_diseases, drug_allergies, surgical_history, family_history, created_at, updated_at, is_active
        FROM patients_old2
      ''');
      await db.execute('DROP TABLE patients_old2');

      // 2. Add missing columns to examinations if they don't exist
      // Since SQLite ALTER TABLE ADD COLUMN might fail if column exists (though not natively), we use a safe approach or just try/catch
      try {
        await db.execute('ALTER TABLE examinations ADD COLUMN od_add REAL');
      } catch (_) {}
      try {
        await db.execute('ALTER TABLE examinations ADD COLUMN os_add REAL');
      } catch (_) {}
    }

    if (oldVersion < 7) {
      try {
        await db.execute('ALTER TABLE examinations ADD COLUMN od_near_cyl REAL');
        await db.execute('ALTER TABLE examinations ADD COLUMN od_near_axis REAL');
        await db.execute('ALTER TABLE examinations ADD COLUMN os_near_cyl REAL');
        await db.execute('ALTER TABLE examinations ADD COLUMN os_near_axis REAL');
        await db.execute('ALTER TABLE patients ADD COLUMN synced_at TEXT');
        await db.execute('ALTER TABLE examinations ADD COLUMN synced_at TEXT');
        await db.execute('ALTER TABLE prescriptions ADD COLUMN synced_at TEXT');
      } catch (_) {}
    }

    if (oldVersion < 8) {
      // Add independent cycloplegic refraction and autorefractor ADD columns
      try {
        await db.execute('ALTER TABLE examinations ADD COLUMN od_cyclo_sph REAL');
        await db.execute('ALTER TABLE examinations ADD COLUMN od_cyclo_cyl REAL');
        await db.execute('ALTER TABLE examinations ADD COLUMN od_cyclo_axis REAL');
        await db.execute('ALTER TABLE examinations ADD COLUMN od_auto_add REAL');
        await db.execute('ALTER TABLE examinations ADD COLUMN os_cyclo_sph REAL');
        await db.execute('ALTER TABLE examinations ADD COLUMN os_cyclo_cyl REAL');
        await db.execute('ALTER TABLE examinations ADD COLUMN os_cyclo_axis REAL');
        await db.execute('ALTER TABLE examinations ADD COLUMN os_auto_add REAL');
      } catch (_) {}
    }

    if (oldVersion < 4) {
      // Recreate examinations to fix broken foreign keys caused by table renames
      await db.execute('PRAGMA legacy_alter_table = ON'); // Try to prevent SQLite from updating foreign keys in child tables
      await db.execute('ALTER TABLE examinations RENAME TO examinations_old_v4');
      await db.execute('''
        CREATE TABLE examinations (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          patient_id INTEGER NOT NULL,
          examination_date TEXT NOT NULL,
          chief_complaint TEXT,
          symptom_duration TEXT,
          diagnosis_code TEXT,
          diagnosis_type TEXT,
          diagnosis_notes TEXT,
          od_ucva_far TEXT,
          od_ucva_near TEXT,
          od_presenting_va_far TEXT,
          od_presenting_va_near TEXT,
          od_autorefractor_sph REAL,
          od_autorefractor_cyl REAL,
          od_autorefractor_axis REAL,
          od_subjective_sph REAL,
          od_subjective_cyl REAL,
          od_subjective_axis REAL,
          od_add REAL,
          os_ucva_far TEXT,
          os_ucva_near TEXT,
          os_presenting_va_far TEXT,
          os_presenting_va_near TEXT,
          os_autorefractor_sph REAL,
          os_autorefractor_cyl REAL,
          os_autorefractor_axis REAL,
          os_subjective_sph REAL,
          os_subjective_cyl REAL,
          os_subjective_axis REAL,
          os_add REAL,
          iop_od REAL,
          iop_os REAL,
          iop_device TEXT,
          iop_time TEXT,
          slit_lamp_findings TEXT,
          fundus_findings TEXT,
          optic_disc_od TEXT,
          optic_disc_os TEXT,
          cup_disc_ratio_od REAL,
          cup_disc_ratio_os REAL,
          macula_od TEXT,
          macula_os TEXT,
          retina_vessels_od TEXT,
          retina_vessels_os TEXT,
          notes TEXT,
          created_at TEXT NOT NULL,
          FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE CASCADE
        )
      ''');
      await db.execute('INSERT INTO examinations SELECT * FROM examinations_old_v4');
      await db.execute('DROP TABLE examinations_old_v4');

      // Recreate prescriptions
      await db.execute('ALTER TABLE prescriptions RENAME TO prescriptions_old_v4');
      await db.execute('''
        CREATE TABLE prescriptions (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          examination_id INTEGER NOT NULL,
          drug_name TEXT NOT NULL,
          dosage TEXT,
          frequency TEXT,
          duration TEXT,
          notes TEXT,
          created_at TEXT NOT NULL,
          FOREIGN KEY (examination_id) REFERENCES examinations(id) ON DELETE CASCADE
        )
      ''');
      await db.execute('INSERT INTO prescriptions SELECT * FROM prescriptions_old_v4');
      await db.execute('DROP TABLE prescriptions_old_v4');
    }

    if (oldVersion < 5) {
      await _insertDefaultDrugs(db);
    }

    if (oldVersion < 9) {
      try {
        await db.execute('ALTER TABLE patients ADD COLUMN notes TEXT');
      } catch (_) {}
      try {
        await db.execute('ALTER TABLE examinations ADD COLUMN visit_summary TEXT');
      } catch (_) {}
      try {
        await db.execute('ALTER TABLE examinations ADD COLUMN investigations TEXT');
      } catch (_) {}
      try {
        await db.execute('ALTER TABLE examinations ADD COLUMN treatment TEXT');
      } catch (_) {}
    }

    if (oldVersion < 10 && AppConfig.isOrthopedic) {
      await db.delete(
        'custom_options',
        where: 'category = ?',
        whereArgs: ['chief_complaint'],
      );
    }

    if (oldVersion < 11) {
      try {
        await db.execute('ALTER TABLE examinations ADD COLUMN radiology_exam TEXT');
      } catch (_) {}
      try {
        await db.execute('ALTER TABLE examinations ADD COLUMN lab_exam TEXT');
      } catch (_) {}
    }

    if (oldVersion < 12) {
      const examColumns = [
        'eye_movements',
        'eye_movements_note',
        'eyelids_od',
        'eyelids_os',
        'conjunctiva_od',
        'conjunctiva_os',
        'anterior_chamber_od',
        'anterior_chamber_os',
        'lens_od',
        'lens_os',
        'vitreous_od',
        'vitreous_os',
        'retina_exam_od',
        'retina_exam_os',
        'optic_nerve_od',
        'optic_nerve_os',
        'cd_text_od',
        'cd_text_os',
        'iop_finding_od',
        'iop_finding_os',
      ];
      for (final column in examColumns) {
        try {
          await db.execute('ALTER TABLE examinations ADD COLUMN $column TEXT');
        } catch (_) {}
      }
      try {
        await db.execute(
            "ALTER TABLE patients ADD COLUMN clinic_branch TEXT DEFAULT 'دمشق'");
      } catch (_) {}
      try {
        await db.execute(
            "UPDATE patients SET clinic_branch = 'دمشق' WHERE clinic_branch IS NULL OR clinic_branch = ''");
      } catch (_) {}
      try {
        await db.execute('ALTER TABLE drugs ADD COLUMN category TEXT');
      } catch (_) {}
      try {
        await db.execute('ALTER TABLE prescriptions ADD COLUMN category TEXT');
      } catch (_) {}
      await _categorizeDefaultDrugs(db);
      if (AppConfig.isEye) {
        await _seedFindingOptions(db);
      }
    }
    if (oldVersion < 13) {
      try {
        await db.execute('ALTER TABLE patients ADD COLUMN marital_status TEXT');
      } catch (_) {}
      const examColumns = <String>[
        'vaginal_deliveries INTEGER',
        'cesarean_deliveries INTEGER',
        'miscarriages INTEGER',
        'menstrual_pattern TEXT',
        'lmp_date TEXT',
        'edd_date TEXT',
      ];
      for (final column in examColumns) {
        try {
          await db.execute('ALTER TABLE examinations ADD COLUMN $column');
        } catch (_) {}
      }
    }
  }
  Future<void> _createTables(Database db) async {
    // جدول المرضى
    await db.execute('''
      CREATE TABLE IF NOT EXISTS patients (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        full_name TEXT NOT NULL,
        blood_group TEXT,
        birth_date TEXT,
        age_years INTEGER DEFAULT 0,
        age_months INTEGER DEFAULT 0,
        gender TEXT DEFAULT 'ذكر',
        occupation TEXT,
        phone TEXT NOT NULL,
        alternate_phone TEXT,
        email TEXT,
        address TEXT,
        chronic_diseases TEXT,
        drug_allergies TEXT,
        surgical_history TEXT,
        family_history TEXT,
        notes TEXT,
        marital_status TEXT,
        clinic_branch TEXT DEFAULT 'دمشق',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        synced_at TEXT,
        is_active INTEGER DEFAULT 1
      )
    ''');

    // جدول الفحوصات
    await db.execute('''
      CREATE TABLE IF NOT EXISTS examinations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        patient_id INTEGER NOT NULL,
        examination_date TEXT NOT NULL,
        chief_complaint TEXT,
        symptom_duration TEXT,
        diagnosis_code TEXT,
        diagnosis_type TEXT,
        diagnosis_notes TEXT,
        visit_summary TEXT,
        radiology_exam TEXT,
        lab_exam TEXT,
        investigations TEXT,
        treatment TEXT,
        od_ucva_far TEXT,
        od_ucva_near TEXT,
        od_presenting_va_far TEXT,
        od_presenting_va_near TEXT,
        od_autorefractor_sph REAL,
        od_autorefractor_cyl REAL,
        od_autorefractor_axis REAL,
        od_subjective_sph REAL,
        od_subjective_cyl REAL,
        od_subjective_axis REAL,
        od_add REAL,
        od_near_cyl REAL,
        od_near_axis REAL,
        os_ucva_far TEXT,
        os_ucva_near TEXT,
        os_presenting_va_far TEXT,
        os_presenting_va_near TEXT,
        os_autorefractor_sph REAL,
        os_autorefractor_cyl REAL,
        os_autorefractor_axis REAL,
        os_subjective_sph REAL,
        os_subjective_cyl REAL,
        os_subjective_axis REAL,
        os_add REAL,
        os_near_cyl REAL,
        os_near_axis REAL,
        od_cyclo_sph REAL,
        od_cyclo_cyl REAL,
        od_cyclo_axis REAL,
        od_auto_add REAL,
        os_cyclo_sph REAL,
        os_cyclo_cyl REAL,
        os_cyclo_axis REAL,
        os_auto_add REAL,
        iop_od REAL,
        iop_os REAL,
        iop_device TEXT,
        iop_time TEXT,
        slit_lamp_findings TEXT,
        fundus_findings TEXT,
        optic_disc_od TEXT,
        optic_disc_os TEXT,
        cup_disc_ratio_od REAL,
        cup_disc_ratio_os REAL,
        macula_od TEXT,
        macula_os TEXT,
        retina_vessels_od TEXT,
        retina_vessels_os TEXT,
        notes TEXT,
        vaginal_deliveries INTEGER,
        cesarean_deliveries INTEGER,
        miscarriages INTEGER,
        menstrual_pattern TEXT,
        lmp_date TEXT,
        edd_date TEXT,
        eye_movements TEXT,
        eye_movements_note TEXT,
        eyelids_od TEXT,
        eyelids_os TEXT,
        conjunctiva_od TEXT,
        conjunctiva_os TEXT,
        anterior_chamber_od TEXT,
        anterior_chamber_os TEXT,
        lens_od TEXT,
        lens_os TEXT,
        vitreous_od TEXT,
        vitreous_os TEXT,
        retina_exam_od TEXT,
        retina_exam_os TEXT,
        optic_nerve_od TEXT,
        optic_nerve_os TEXT,
        cd_text_od TEXT,
        cd_text_os TEXT,
        iop_finding_od TEXT,
        iop_finding_os TEXT,
        created_at TEXT NOT NULL,
        synced_at TEXT,
        FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE CASCADE
      )
    ''');

    // جدول الروشتات
    await db.execute('''
      CREATE TABLE IF NOT EXISTS prescriptions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        examination_id INTEGER NOT NULL,
        drug_name TEXT NOT NULL,
        dosage TEXT,
        frequency TEXT,
        duration TEXT,
        notes TEXT,
        category TEXT,
        created_at TEXT NOT NULL,
        synced_at TEXT,
        FOREIGN KEY (examination_id) REFERENCES examinations(id) ON DELETE CASCADE
      )
    ''');

    // جدول سجل التدقيق
    await db.execute('''
      CREATE TABLE IF NOT EXISTS audit_log (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        table_name TEXT NOT NULL,
        record_id INTEGER NOT NULL,
        action TEXT NOT NULL,
        old_data TEXT,
        new_data TEXT,
        timestamp TEXT NOT NULL,
        user_id TEXT DEFAULT 'system'
      )
    ''');

    // جدول الطبيب
    await db.execute('''
      CREATE TABLE IF NOT EXISTS doctors (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        full_name TEXT NOT NULL,
        specialization TEXT,
        license_number TEXT,
        phone TEXT,
        email TEXT,
        address TEXT,
        clinic_name TEXT,
        clinic_phone TEXT,
        clinic_address TEXT,
        signature_path TEXT,
        profile_image_path TEXT,
        bio TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // فهارس للبحث السريع
    await db.execute('CREATE INDEX IF NOT EXISTS idx_patients_name ON patients(full_name)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_patients_phone ON patients(phone)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_examinations_patient ON examinations(patient_id)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_examinations_date ON examinations(examination_date)');

    // جدول الخيارات المخصصة
    await db.execute('''
      CREATE TABLE IF NOT EXISTS custom_options (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category TEXT NOT NULL,
        value TEXT NOT NULL,
        UNIQUE(category, value)
      )
    ''');

    // جدول الأدوية
    await db.execute('''
      CREATE TABLE IF NOT EXISTS drugs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT UNIQUE NOT NULL,
        category TEXT
      )
    ''');
  }

  Future<void> _insertDefaultDoctor(Database db) async {
    await db.insert('doctors', {
      'full_name': AppConfig.doctorName,
      'specialization': AppConfig.doctorSpecialization,
      'clinic_name': AppConfig.clinicName,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  static const Map<String, String> defaultDrugCategories = {
    'Vigamox': 'صادات',
    'Tobradex': 'صاد + كورتيزون',
    'Maxitrol': 'صاد + كورتيزون',
    'FML': 'صاد + كورتيزون',
    'Optive': 'ترطيب',
    'Hyfresh': 'ترطيب',
    'Systane': 'ترطيب',
    'Cosopt': 'ضغط عين',
    'Alphagan': 'ضغط عين',
    'Xalatan': 'ضغط عين',
    'Lumigan': 'ضغط عين',
    'Combigan': 'ضغط عين',
    'Nevanac': 'مسكنات',
  };

  Future<void> _insertDefaultDrugs(Database db) async {
    for (final entry in defaultDrugCategories.entries) {
      try {
        await db.insert(
          'drugs',
          {'name': entry.key, 'category': entry.value},
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      } catch (_) {
        try {
          await db.insert(
            'drugs',
            {'name': entry.key},
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
        } catch (_) {}
      }
    }
  }

  Future<void> _categorizeDefaultDrugs(Database db) async {
    for (final entry in defaultDrugCategories.entries) {
      try {
        await db.update(
          'drugs',
          {'category': entry.value},
          where: 'name = ? AND (category IS NULL OR category = ?)',
          whereArgs: [entry.key, ''],
        );
      } catch (_) {}
    }
  }

  static const Map<String, List<String>> defaultFindings = {
    'eyelids': ['طبيعي', 'تورم', 'التهاب'],
    'conjunctiva': ['طبيعي', 'احمرار', 'جفاف'],
    'anterior_chamber': ['هادئ', 'خلايا', 'ضيق'],
    'lens': ['شفافة', 'ساد بدئي', 'ساد ناضج'],
    'vitreous': ['رائق', 'عتمات'],
    'retina_exam': ['سليمة', 'اعتلال سكري'],
    'optic_nerve': ['سليم', 'شاحب'],
    'cd_ratio': ['0.2', '0.3', '0.4', '0.5', '0.6', '0.7'],
    'iop_finding': ['10', '12', '14', '16', '18', '20', '22'],
  };

  Future<void> _seedFindingOptions(Database db) async {
    for (final entry in defaultFindings.entries) {
      for (final value in entry.value) {
        try {
          await db.insert(
            'custom_options',
            {'category': entry.key, 'value': value},
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
        } catch (_) {}
      }
    }
  }

  // ======== عمليات عامة ========

  Future<int> insert(String table, Map<String, dynamic> data) {
    return _run(
      'insert $table',
      (db) => db.insert(table, data, conflictAlgorithm: ConflictAlgorithm.replace),
    );
  }

  Future<int> update(String table, Map<String, dynamic> data, String where, List<dynamic> whereArgs) {
    return _run(
      'update $table',
      (db) => db.update(table, data, where: where, whereArgs: whereArgs),
    );
  }

  Future<int> delete(String table, String where, List<dynamic> whereArgs) {
    return _run(
      'delete $table',
      (db) => db.delete(table, where: where, whereArgs: whereArgs),
    );
  }

  Future<List<Map<String, dynamic>>> query(
    String table, {
    String? where,
    List<dynamic>? whereArgs,
    String? orderBy,
    int? limit,
    int? offset,
    List<String>? columns,
  }) {
    return _run(
      'query $table',
      (db) => db.query(
        table,
        columns: columns,
        where: where,
        whereArgs: whereArgs,
        orderBy: orderBy,
        limit: limit,
        offset: offset,
      ),
    );
  }

  Future<List<Map<String, dynamic>>> rawQuery(String sql, [List<dynamic>? args]) {
    return _run('rawQuery', (db) => db.rawQuery(sql, args));
  }

  Future<int> rawUpdate(String sql, [List<dynamic>? args]) {
    return _run('rawUpdate', (db) => db.rawUpdate(sql, args));
  }

  Future<int> count(String table, {String? where, List<dynamic>? whereArgs}) {
    return _run('count $table', (db) async {
      final result = await db.rawQuery(
        'SELECT COUNT(*) as count FROM $table${where != null ? ' WHERE $where' : ''}',
        whereArgs,
      );
      return result.first['count'] as int? ?? 0;
    });
  }

  Future<void> close() async {
    try {
      final db = _database;
      if (db != null && db.isOpen) {
        await db.close();
        await AppLogger.log('db', 'closed');
      }
    } catch (e, st) {
      await AppLogger.log('db', 'close failed: $e\n$st');
      rethrow;
    } finally {
      _database = null;
    }
  }
}
