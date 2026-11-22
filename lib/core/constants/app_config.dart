class AppConfig {
  // ---------------------------------------------------------
  // نوع العيادة يُحدَّد عند التشغيل أو البناء عبر --dart-define
  //
  // عيادة عينية (الافتراضي):
  //   flutter run -d windows --dart-define=CLINIC_TYPE=eye
  //   flutter build windows --dart-define=CLINIC_TYPE=eye
  //
  // عيادة عظمية:
  //   flutter run -d windows --dart-define=CLINIC_TYPE=ortho
  //   flutter build windows --dart-define=CLINIC_TYPE=ortho
  // ---------------------------------------------------------

  static const String clinicType =
      String.fromEnvironment('CLINIC_TYPE', defaultValue: 'eye');

  static bool get isOrthopedic {
    switch (clinicType.toLowerCase()) {
      case 'ortho':
      case 'orthopedic':
      case 'bone':
      case 'عظام':
      case 'عظمية':
        return true;
      default:
        return false;
    }
  }

  static String get doctorName => isOrthopedic
      ? 'د. مالك أنس المسالمة'
      : 'د.معاذ محمد إبراهيم';

  static String get doctorSpecialization => isOrthopedic
      ? 'استشاري جراحة العظام'
      : 'استشاري طب وجراحة العيون';

  static String get clinicName =>
      isOrthopedic ? 'عيادة طب العظام' : 'عيادة طب العيون';

  static String get appTitle => isOrthopedic ? 'Malik' : 'إدارة العيادة العينية';

  static String get logoAsset =>
      isOrthopedic ? 'assets/icon.png' : 'assets/eye_icon.png';

  static const String brandCardAsset = 'assets/brand/clinic_card.png';

  static String get newVisitLabel =>
      isOrthopedic ? 'معاينة جديدة' : 'فحص جديد';

  static String get editVisitLabel =>
      isOrthopedic ? 'تعديل المعاينة' : 'تعديل الفحص';

  static String get saveVisitLabel =>
      isOrthopedic ? 'حفظ المعاينة' : 'حفظ الفحص';

  static String get visitsLogLabel =>
      isOrthopedic ? 'سجل المعاينات' : 'سجل الفحوصات';

  static String get dbFileName => isOrthopedic
      ? 'orthopedic_clinic.db'
      : 'ophthalmology_clinic.db';

  static String get dbFolder =>
      isOrthopedic ? 'orthopedic_clinic' : 'ophthalmology_clinic';

  static const String clinicDamascus = 'دمشق';
  static const String clinicDaraa = 'درعا';
  static const List<String> clinicBranches = [clinicDamascus, clinicDaraa];

  static String clinicLabel(String? branch) {
    final value = (branch == null || branch.trim().isEmpty)
        ? clinicDamascus
        : branch.trim();
    if (value == clinicDamascus) return 'الشام';
    return value;
  }

  static const String username = 'Malik';

  static const String password = 'm@123';
}
