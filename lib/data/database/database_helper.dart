import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../../core/constants/app_config.dart';

class DatabaseHelper {
  static String get _dbName => AppConfig.dbFileName;
  static const int _dbVersion = 11;

  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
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
    );
  }

  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _onCreate(Database db, int version) async {
    await _createTables(db);
    await _insertDefaultDoctor(db);
    if (!AppConfig.isOrthopedic) {
      await _insertDefaultDrugs(db);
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
        name TEXT UNIQUE NOT NULL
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

  Future<void> _insertDefaultDrugs(Database db) async {
    const drugs = [
      'Tobradex',
      'Optive',
      'Hyfresh',
      'Systane',
      'Cosopt',
      'Alphagan',
      'Xalatan',
      'Vigamox',
      'FML',
      'Nevanac',
      'Lumigan',
      'Combigan',
      'Maxitrol'
    ];
    for (final drug in drugs) {
      try {
        await db.insert('drugs', {'name': drug}, conflictAlgorithm: ConflictAlgorithm.ignore);
      } catch (_) {}
    }
  }

  // ======== عمليات عامة ========

  Future<int> insert(String table, Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert(table, data, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> update(String table, Map<String, dynamic> data, String where, List<dynamic> whereArgs) async {
    final db = await database;
    return await db.update(table, data, where: where, whereArgs: whereArgs);
  }

  Future<int> delete(String table, String where, List<dynamic> whereArgs) async {
    final db = await database;
    return await db.delete(table, where: where, whereArgs: whereArgs);
  }

  Future<List<Map<String, dynamic>>> query(
    String table, {
    String? where,
    List<dynamic>? whereArgs,
    String? orderBy,
    int? limit,
    int? offset,
    List<String>? columns,
  }) async {
    final db = await database;
    return await db.query(
      table,
      columns: columns,
      where: where,
      whereArgs: whereArgs,
      orderBy: orderBy,
      limit: limit,
      offset: offset,
    );
  }

  Future<List<Map<String, dynamic>>> rawQuery(String sql, [List<dynamic>? args]) async {
    final db = await database;
    return await db.rawQuery(sql, args);
  }

  Future<int> rawUpdate(String sql, [List<dynamic>? args]) async {
    final db = await database;
    return await db.rawUpdate(sql, args);
  }

  Future<int> count(String table, {String? where, List<dynamic>? whereArgs}) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM $table${where != null ? ' WHERE $where' : ''}',
      whereArgs,
    );
    return result.first['count'] as int? ?? 0;
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
