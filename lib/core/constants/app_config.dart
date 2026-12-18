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
  //
  // عيادة نساء وتوليد:
  //   flutter run -d windows --dart-define=CLINIC_TYPE=gyn
  //   flutter build windows --dart-define=CLINIC_TYPE=gyn
  // ---------------------------------------------------------

  static const String clinicType =
      String.fromEnvironment('CLINIC_TYPE', defaultValue: 'eye');

  static const String gynLogoAsset =
      'assets/Mother and Baby Healthcare Emblem.png';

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

  static bool get isGynecology {
    switch (clinicType.toLowerCase()) {
      case 'gyn':
      case 'gynecology':
      case 'obgyn':
      case 'women':
      case 'نساء':
      case 'نسائية':
        return true;
      default:
        return false;
    }
  }

  static bool get isEye => !isOrthopedic && !isGynecology;

  static String get doctorName {
    if (isGynecology) return 'د. رؤى منهل عياش';
    if (isOrthopedic) return 'د. مالك أنس المسالمة';
    return 'د.معاذ محمد إبراهيم';
  }

  static String get doctorSpecialization {
    if (isGynecology) return 'استشارية أمراض النساء والتوليد';
    if (isOrthopedic) return 'استشاري جراحة العظام';
    return 'استشاري طب وجراحة العيون';
  }

  static String get clinicName {
    if (isGynecology) return 'عيادة النساء والتوليد';
    if (isOrthopedic) return 'عيادة طب العظام';
    return 'عيادة طب العيون';
  }

  static String get appTitle {
    if (isGynecology) return 'عيادة النساء والتوليد';
    if (isOrthopedic) return 'Malik';
    return 'إدارة العيادة العينية';
  }

  static String get logoAsset {
    if (isGynecology) return gynLogoAsset;
    if (isOrthopedic) return 'assets/icon.png';
    return 'assets/eye_icon.png';
  }

  static String get brandCardAsset =>
      isGynecology ? gynLogoAsset : 'assets/brand/clinic_card.png';

  static String get newVisitLabel => isEye ? 'فحص جديد' : 'معاينة جديدة';

  static String get editVisitLabel => isEye ? 'تعديل الفحص' : 'تعديل المعاينة';

  static String get saveVisitLabel => isEye ? 'حفظ الفحص' : 'حفظ المعاينة';

  static String get visitsLogLabel => isEye ? 'سجل الفحوصات' : 'سجل المعاينات';

  static String get dbFileName {
    if (isGynecology) return 'gynecology_clinic.db';
    if (isOrthopedic) return 'orthopedic_clinic.db';
    return 'ophthalmology_clinic.db';
  }

  static String get dbFolder {
    if (isGynecology) return 'gynecology_clinic';
    if (isOrthopedic) return 'orthopedic_clinic';
    return 'ophthalmology_clinic';
  }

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

  static String get username => isGynecology ? 'Rouaa' : 'Malik';

  static String get password => isGynecology ? 'R@123' : 'm@123';
}
