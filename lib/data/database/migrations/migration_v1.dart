// migration_v1.dart
// الهجرة الأولى لقاعدة البيانات - إنشاء جميع الجداول
// يتم استدعاؤها تلقائياً من DatabaseHelper عند إنشاء قاعدة البيانات لأول مرة

class MigrationV1 {
  static const int version = 1;

  static const String createPatientsTable = '''
    CREATE TABLE IF NOT EXISTS patients (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      full_name TEXT NOT NULL,
      national_id TEXT UNIQUE NOT NULL,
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
  ''';

  static const String createExaminationsTable = '''
    CREATE TABLE IF NOT EXISTS examinations (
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
  ''';

  static const String createPrescriptionsTable = '''
    CREATE TABLE IF NOT EXISTS prescriptions (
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
  ''';

  static const String createAuditLogTable = '''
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
  ''';

  static const String createDoctorsTable = '''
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
  ''';
}
