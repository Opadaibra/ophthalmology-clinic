class AppStrings {
  AppStrings._();

  // اسم التطبيق
  static const String appName = 'عيادة طب العيون';
  static const String appSubtitle = 'نظام إدارة المرضى والفحوصات';

  // الشاشة الرئيسية
  static const String home = 'الرئيسية';
  static const String patients = 'المرضى';
  static const String newExamination = 'فحص جديد';
  static const String reports = 'التقارير';
  static const String settings = 'الإعدادات';

  // المرضى
  static const String addPatient = 'إضافة مريض جديد';
  static const String editPatient = 'تعديل بيانات المريض';
  static const String patientDetails = 'بيانات المريض';
  static const String patientsList = 'قائمة المرضى';
  static const String searchPatient = 'البحث عن مريض';
  static const String searchHint = 'ابحث بالاسم أو رقم الهوية أو الهاتف...';
  static const String noPatients = 'لا يوجد مرضى مسجلون';
  static const String noResults = 'لا توجد نتائج للبحث';

  // حقول المريض
  static const String fullName = 'الاسم الكامل';
  static const String nationalId = 'رقم الهوية';
  static const String birthDate = 'تاريخ الميلاد';
  static const String age = 'العمر';
  static const String gender = 'الجنس';
  static const String male = 'ذكر';
  static const String female = 'أنثى';
  static const String occupation = 'المهنة';
  static const String phone = 'رقم الجوال';
  static const String alternatePhone = 'رقم بديل';
  static const String email = 'البريد الإلكتروني';
  static const String address = 'العنوان';
  static const String chronicDiseases = 'الأمراض المزمنة';
  static const String drugAllergies = 'الحساسية الدوائية';
  static const String surgicalHistory = 'السوابق الجراحية';
  static const String familyHistory = 'التاريخ العائلي';

  // الفحص
  static const String examination = 'الفحص';
  static const String examinationDate = 'تاريخ الفحص';
  static const String chiefComplaint = 'الشكاية الرئيسية';
  static const String symptomDuration = 'مدة الأعراض';
  static const String diagnosis = 'التشخيص';
  static const String diagnosisCode = 'رمز التشخيص (ICD-11)';
  static const String diagnosisType = 'نوع التشخيص';
  static const String diagnosisNotes = 'ملاحظات التشخيص';
  static const String notes = 'ملاحظات إضافية';

  // فحص العيون
  static const String rightEye = 'العين اليمنى (OD)';
  static const String leftEye = 'العين اليسرى (OS)';
  static const String ucvaFar = 'حدة النظر بدون تصحيح (بعيد)';
  static const String ucvaNear = 'حدة النظر بدون تصحيح (قريب)';
  static const String presentingVaFar = 'النظر بالنظارة الحالية (بعيد)';
  static const String presentingVaNear = 'النظر بالنظارة الحالية (قريب)';
  static const String autorefractor = 'قراءة الجهاز (Auto-Refractor)';
  static const String subjective = 'الوصفة المعتمدة';
  static const String sphere = 'الكرة (Sph)';
  static const String cylinder = 'الأسطوانة (Cyl)';
  static const String axis = 'المحور (Axis)';
  static const String add = 'الإضافة (Add)';

  // فحوصات متخصصة
  static const String iop = 'ضغط العين (IOP)';
  static const String iopDevice = 'جهاز القياس';
  static const String iopTime = 'وقت القياس';
  static const String slitLamp = 'فحص المصباح الشقي';
  static const String fundus = 'فحص قاع العين';
  static const String opticDisc = 'العصب البصري';
  static const String cupDiscRatio = 'نسبة الكأس/القرص (C/D)';
  static const String macula = 'اللطخة الصفراء';
  static const String retinaVessels = 'الأوعية الدموية الشبكية';

  // الروشتة
  static const String prescription = 'الوصفة الطبية';
  static const String drugName = 'اسم الدواء';
  static const String dosage = 'الجرعة';
  static const String frequency = 'التكرار';
  static const String duration = 'المدة';
  static const String addDrug = 'إضافة دواء';
  static const String prescriptions = 'الأدوية الموصوفة';

  // الطبيب
  static const String doctorInfo = 'معلومات الطبيب';
  static const String doctorName = 'الاسم الكامل';
  static const String specialization = 'التخصص';
  static const String licenseNumber = 'رقم الترخيص الطبي';
  static const String clinicName = 'اسم العيادة';
  static const String clinicPhone = 'هاتف العيادة';
  static const String clinicAddress = 'عنوان العيادة';
  static const String signature = 'التوقيع';
  static const String profileImage = 'صورة الطبيب';
  static const String bio = 'نبذة عن الطبيب';

  // أزرار
  static const String save = 'حفظ';
  static const String cancel = 'إلغاء';
  static const String edit = 'تعديل';
  static const String delete = 'حذف';
  static const String search = 'بحث';
  static const String print = 'طباعة';
  static const String printPrescription = 'طباعة الروشتة';
  static const String saveExamination = 'حفظ الفحص';
  static const String saveChanges = 'حفظ التغييرات';
  static const String selectImage = 'اختيار صورة';
  static const String clear = 'مسح';
  static const String back = 'رجوع';
  static const String confirm = 'تأكيد';
  static const String yes = 'نعم';
  static const String no = 'لا';

  // إحصائيات
  static const String todayStats = 'إحصائيات اليوم';
  static const String examinations = 'الفحوصات';
  static const String newPatients = 'مرضى جدد';
  static const String prescriptionsCount = 'روشتات';
  static const String recentExaminations = 'آخر الفحوصات';
  static const String totalPatients = 'إجمالي المرضى';

  // الإعدادات
  static const String clinic = 'العيادة';
  static const String doctor = 'الطبيب';
  static const String data = 'البيانات';
  static const String general = 'عام';
  static const String backup = 'نسخ احتياطي';
  static const String restore = 'استعادة';
  static const String exportData = 'تصدير البيانات';
  static const String importData = 'استيراد البيانات';

  // رسائل
  static const String savedSuccessfully = 'تم الحفظ بنجاح';
  static const String deletedSuccessfully = 'تم الحذف بنجاح';
  static const String errorOccurred = 'حدث خطأ';
  static const String confirmDelete = 'هل تريد حذف هذا السجل؟';
  static const String requiredField = 'هذا الحقل إلزامي';
  static const String invalidPhone = 'رقم الهاتف غير صحيح';
  static const String invalidEmail = 'البريد الإلكتروني غير صحيح';
  static const String duplicateNationalId = 'رقم الهوية مسجل مسبقاً';
  static const String loading = 'جارٍ التحميل...';
  static const String noExaminations = 'لا توجد فحوصات سابقة';

  // تنسيقات
  static const String dateFormat = 'dd/MM/yyyy';
  static const String timeFormat = 'HH:mm';
  static const String dateTimeFormat = 'dd/MM/yyyy HH:mm';

  // وحدات
  static const String mmHg = 'mmHg';
  static const String years = 'سنة';
  static const String months = 'شهر';
  static const String days = 'يوم';
}
