# ophthalmology_clinic

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## الجلسة الدائمة

بعد تسجيل الدخول تُحفظ الجلسة محلياً (`session_logged_in` و`session_logged_at`) ولا تنتهي بمرور الوقت ولا بالخمول. لا تُطلب بيانات الدخول مرة أخرى إلا بعد الضغط على «تسجيل الخروج».

إذا ظهرت شاشة الدخول من دون أن يضغط المستخدم على تسجيل الخروج، راجع السجل:

`Documents/<مجلد قاعدة العيادة>/logs/app_YYYY-MM-DD.log`

يُحتفظ بآخر 14 يوماً. سطر `app_start` يعني أن العملية أُعيد تشغيلها. أخطاء غير معالجة تُسجَّل ولا تُغلق التطبيق.

### ملاحظة أمنية

بيانات الدخول ثابتة في `AppConfig` (`Malik` / `m@123`) وهي نفسها لكل العيادات. الجلسة الدائمة تعني أن من يفتح الجهاز يرى بيانات المرضى. لاحقاً يمكن جعل كلمة المرور خاصة بكل عيادة، وإضافة خيار «قفل بعد خمول» يكون **معطّلاً افتراضياً**.
