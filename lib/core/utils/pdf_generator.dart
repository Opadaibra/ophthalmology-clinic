import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../core/constants/app_config.dart';
import '../../data/models/patient_model.dart';
import '../../data/models/examination_model.dart';
import '../../data/models/prescription_model.dart';
import '../../data/models/doctor_model.dart';
import '../../data/repositories/doctor_repository.dart';
import 'date_utils.dart';

class PdfGenerator {
  static Future<void> printPatientDetails(PatientModel patient, DoctorModel? doctor) async {
    final font = await PdfGoogleFonts.tajawalRegular();
    final fontBold = await PdfGoogleFonts.tajawalBold();

    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        textDirection: pw.TextDirection.rtl,
        theme: pw.ThemeData.withFont(base: font, bold: fontBold),
        header: (context) => _buildHeader(doctor, 'سجل المريض'),
        build: (context) => AppConfig.isGynecology
            ? [
                _buildSectionTitle('البيانات الشخصية', fontBold),
                _buildRow(
                  'الاسم:',
                  patient.fullName,
                  'العمر:',
                  patient.ageYears == 0 && patient.ageMonths == 0
                      ? '-'
                      : AppDateUtils.formatAge(patient.ageYears, patient.ageMonths),
                ),
                _buildRow(
                  'تاريخ الميلاد:',
                  patient.birthDate != null
                      ? AppDateUtils.formatDate(AppDateUtils.parseIso(patient.birthDate!))
                      : '-',
                  'الوضع العائلي:',
                  patient.maritalStatus ?? '-',
                ),
                _buildFullRow('الهاتف:', patient.phone ?? '-'),
                pw.SizedBox(height: 20),
                _buildSectionTitle('السوابق والملاحظات', fontBold),
                _buildFullRow('سوابق مرضية:', patient.chronicDiseases ?? 'لا يوجد'),
                _buildFullRow('سوابق جراحية:', patient.surgicalHistory ?? 'لا يوجد'),
                _buildFullRow('ملاحظات:', patient.notes ?? 'لا يوجد'),
              ]
            : AppConfig.isOrthopedic
            ? [
                _buildSectionTitle('البيانات الشخصية', fontBold),
                _buildRow('الاسم:', patient.fullName, 'العمر:', AppDateUtils.formatAge(patient.ageYears, patient.ageMonths)),
                _buildRow(
                  'تاريخ الميلاد:',
                  patient.birthDate != null ? AppDateUtils.formatDate(AppDateUtils.parseIso(patient.birthDate!)) : '-',
                  'الجنس:',
                  patient.gender,
                ),
                _buildFullRow('الهاتف:', patient.phone ?? '-'),
                pw.SizedBox(height: 20),
                _buildSectionTitle('السوابق والملاحظات', fontBold),
                _buildFullRow('سوابق مرضية:', patient.chronicDiseases ?? 'لا يوجد'),
                _buildFullRow('سوابق جراحية:', patient.surgicalHistory ?? 'لا يوجد'),
                _buildFullRow('ملاحظات:', patient.notes ?? 'لا يوجد'),
              ]
            : [
          _buildSectionTitle('البيانات الشخصية', fontBold),
          _buildRow('الاسم:', patient.fullName, 'العمر:', AppDateUtils.formatAge(patient.ageYears, patient.ageMonths)),
          _buildRow('تاريخ الميلاد:', patient.birthDate != null ? AppDateUtils.formatDate(AppDateUtils.parseIso(patient.birthDate!)) : '-', 'الجنس:', patient.gender),
          _buildRow('المهنة:', patient.occupation ?? '-', 'رقم الجوال:', patient.phone ?? '-'),
          _buildRow('جوال بديل:', patient.alternatePhone ?? '-', 'العنوان:', patient.address ?? '-'),
          
          pw.SizedBox(height: 20),
          _buildSectionTitle('التاريخ الطبي', fontBold),
          _buildFullRow('الأمراض المزمنة:', patient.chronicDiseases ?? 'لا يوجد'),
          _buildFullRow('الحساسية الدوائية:', patient.drugAllergies ?? 'لا يوجد'),
          _buildFullRow('السوابق الجراحية:', patient.surgicalHistory ?? 'لا يوجد'),
          _buildFullRow('التاريخ العائلي:', patient.familyHistory ?? 'لا يوجد'),
        ],
        footer: (context) => _buildFooter(doctor),
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Patient_${patient.fullName}.pdf',
    );
  }

  static Future<void> printExaminationDetails({
    required PatientModel patient,
    required ExaminationModel exam,
    required List<PrescriptionModel> prescriptions,
    required DoctorModel? doctor,
  }) async {
    final font = await PdfGoogleFonts.tajawalRegular();
    final fontBold = await PdfGoogleFonts.tajawalBold();

    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        textDirection: pw.TextDirection.rtl,
        theme: pw.ThemeData.withFont(base: font, bold: fontBold),
        header: (context) => _buildHeader(
          doctor,
          AppConfig.isGynecology
              ? 'تقرير معاينة نساء'
              : AppConfig.isOrthopedic
                  ? 'تقرير المعاينة'
                  : 'تقرير فحص عيون',
        ),
        build: (context) => AppConfig.isGynecology
            ? _gynecologyExamSections(patient, exam, fontBold, prescriptions)
            : AppConfig.isOrthopedic
            ? [
                _buildRow(
                  'اسم المريض:',
                  patient.fullName,
                  'التاريخ:',
                  AppDateUtils.formatArabicDate(AppDateUtils.parseIso(exam.examinationDate)),
                ),
                pw.Divider(),
                pw.SizedBox(height: 10),
                if (exam.chiefComplaint?.isNotEmpty == true) ...[
                  _buildSectionTitle('الشكوى الرئيسية', fontBold),
                  pw.Text(exam.chiefComplaint!),
                  pw.SizedBox(height: 12),
                ],
                if (exam.visitSummary?.isNotEmpty == true) ...[
                  _buildSectionTitle('الفحص السريري', fontBold),
                  pw.Text(exam.visitSummary!),
                  pw.SizedBox(height: 12),
                ],
                if (exam.radiologyExam?.isNotEmpty == true) ...[
                  _buildSectionTitle('الفحص الشعاعي', fontBold),
                  pw.Text(exam.radiologyExam!),
                  pw.SizedBox(height: 12),
                ],
                if (exam.labExam?.isNotEmpty == true) ...[
                  _buildSectionTitle('الفحص المخبري', fontBold),
                  pw.Text(exam.labExam!),
                  pw.SizedBox(height: 12),
                ],
                if (exam.investigations?.isNotEmpty == true) ...[
                  _buildSectionTitle('استقصاءات متممة', fontBold),
                  pw.Text(exam.investigations!),
                  pw.SizedBox(height: 12),
                ],
                if (exam.treatment?.isNotEmpty == true) ...[
                  _buildSectionTitle('العلاج', fontBold),
                  pw.Text(exam.treatment!),
                  pw.SizedBox(height: 12),
                ],
                if (exam.notes?.isNotEmpty == true) ...[
                  _buildSectionTitle('ملاحظات', fontBold),
                  pw.Text(exam.notes!),
                ],
              ]
            : [
          _buildRow('اسم المريض:', patient.fullName, 'تاريخ الفحص:', AppDateUtils.formatDate(AppDateUtils.parseIso(exam.examinationDate))),
          pw.Divider(),
          pw.SizedBox(height: 10),
          
          if (exam.chiefComplaint != null && exam.chiefComplaint!.isNotEmpty) ...[
            _buildSectionTitle('الشكوى الرئيسية', fontBold),
            pw.Text(exam.chiefComplaint!),
            pw.SizedBox(height: 15),
          ],
          if (exam.eyeMovements?.isNotEmpty == true) ...[
            _buildSectionTitle('حركات العين', fontBold),
            pw.Text([
              exam.eyeMovements,
              if (exam.eyeMovementsNote?.isNotEmpty == true) exam.eyeMovementsNote,
            ].join(' — ')),
            pw.SizedBox(height: 12),
          ],

          _buildSectionTitle('الفحص الانكساري', fontBold),
          _buildEyeTable(exam, fontBold),
          pw.SizedBox(height: 15),

          _buildSectionTitle('الفحوصات المتخصصة', fontBold),
          if (exam.eyelidsOd != null || exam.eyelidsOs != null)
            _buildFullRow('الأجفان:', 'يمين ${exam.eyelidsOd ?? '-'} | يسار ${exam.eyelidsOs ?? '-'}'),
          if (exam.conjunctivaOd != null || exam.conjunctivaOs != null)
            _buildFullRow('ملتحمة القرنية:', 'يمين ${exam.conjunctivaOd ?? '-'} | يسار ${exam.conjunctivaOs ?? '-'}'),
          if (exam.anteriorChamberOd != null || exam.anteriorChamberOs != null)
            _buildFullRow('البيت الأمامي:', 'يمين ${exam.anteriorChamberOd ?? '-'} | يسار ${exam.anteriorChamberOs ?? '-'}'),
          if (exam.lensOd != null || exam.lensOs != null)
            _buildFullRow('العدسة:', 'يمين ${exam.lensOd ?? '-'} | يسار ${exam.lensOs ?? '-'}'),
          if (exam.vitreousOd != null || exam.vitreousOs != null)
            _buildFullRow('الجسم الزجاجي:', 'يمين ${exam.vitreousOd ?? '-'} | يسار ${exam.vitreousOs ?? '-'}'),
          if (exam.retinaExamOd != null || exam.retinaExamOs != null)
            _buildFullRow('الشبكية:', 'يمين ${exam.retinaExamOd ?? '-'} | يسار ${exam.retinaExamOs ?? '-'}'),
          if (exam.opticNerveOd != null || exam.opticNerveOs != null)
            _buildFullRow('العصب البصري:', 'يمين ${exam.opticNerveOd ?? '-'} | يسار ${exam.opticNerveOs ?? '-'}'),
          if (exam.cdTextOd != null || exam.cdTextOs != null)
            _buildFullRow('C/D:', 'يمين ${exam.cdTextOd ?? '-'} | يسار ${exam.cdTextOs ?? '-'}'),
          if (exam.iopFindingOd != null || exam.iopFindingOs != null)
            _buildFullRow('ضغط العين:', 'يمين ${exam.iopFindingOd ?? '-'} | يسار ${exam.iopFindingOs ?? '-'}'),
          if (exam.slitLampFindings != null) _buildFullRow('المصباح الشقي:', exam.slitLampFindings!),
          if (exam.fundusFindings != null) _buildFullRow('قاع العين:', exam.fundusFindings!),
          pw.SizedBox(height: 15),

          if (prescriptions.isNotEmpty) ...[
            _buildSectionTitle('الوصفة الطبية (الأدوية)', fontBold),
            pw.Wrap(
              runSpacing: 8,
              children: prescriptions.map((p) => pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(8),
                decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey300), borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4))),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('• ${p.category == null || p.category!.isEmpty ? '' : '${p.category}: '}${p.drugName}', style: pw.TextStyle(font: fontBold)),
                    if (p.dosage != null || p.frequency != null || p.duration != null)
                      pw.Text('الجرعة: ${p.dosage ?? '-'} | التكرار: ${p.frequency ?? '-'} | المدة: ${p.duration ?? '-'}'),
                    if (p.notes != null && p.notes!.isNotEmpty)
                      pw.Text('ملاحظات: ${p.notes}'),
                  ]
                )
              )).toList(),
            ),
          ],
        ],
        footer: (context) => _buildFooter(doctor),
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Exam_${patient.fullName}_${exam.examinationDate.substring(0, 10)}.pdf',
    );
  }

  static List<pw.Widget> _gynecologyExamSections(
      PatientModel patient,
      ExaminationModel exam,
      pw.Font fontBold,
      List<PrescriptionModel> prescriptions) {
    String? dateText(String? iso) {
      final parsed = AppDateUtils.parseIso(iso);
      if (parsed == null) return null;
      return AppDateUtils.formatDate(parsed);
    }

    pw.Widget block(String title, String value) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _buildSectionTitle(title, fontBold),
            pw.Text(value),
            pw.SizedBox(height: 12),
          ],
        );

    return [
      _buildRow(
        'اسم المريضة:',
        patient.fullName,
        'التاريخ:',
        AppDateUtils.formatArabicDate(AppDateUtils.parseIso(exam.examinationDate)),
      ),
      pw.Divider(),
      pw.SizedBox(height: 10),
      if (exam.chiefComplaint?.isNotEmpty == true)
        block('سبب الزيارة', exam.chiefComplaint!),
      if (exam.vaginalDeliveries != null || exam.cesareanDeliveries != null)
        block('عدد الولادات', '${exam.deliveryCount}'),
      if (exam.cesareanDeliveries != null)
        block('قيصري', '${exam.cesareanDeliveries}'),
      if (exam.vaginalDeliveries != null) block('طبيعي', '${exam.vaginalDeliveries}'),
      if (exam.miscarriages != null) block('عدد الإسقاطات', '${exam.miscarriages}'),
      if (exam.radiologyExam?.isNotEmpty == true) block('الإيكو', exam.radiologyExam!),
      if (exam.menstrualPattern?.isNotEmpty == true)
        block('الفحص النسائي', exam.menstrualPattern!),
      if (prescriptions.isNotEmpty)
        block(
          'الأدوية',
          prescriptions
              .map((p) => p.category == null || p.category!.isEmpty
                  ? '• ${p.drugName}'
                  : '• ${p.category}: ${p.drugName}')
              .join('\n'),
        ),
      if (dateText(exam.lmpDate) != null) block('LMP', dateText(exam.lmpDate)!),
      if (dateText(exam.eddDate) != null) block('EDD', dateText(exam.eddDate)!),
      if (exam.treatment?.isNotEmpty == true) block('الخطة العلاجية', exam.treatment!),
      if (exam.notes?.isNotEmpty == true) block('ملاحظات', exam.notes!),
    ];
  }

  static pw.Widget _buildHeader(DoctorModel? doctor, String title) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        pw.Text(doctor?.clinicName ?? AppConfig.clinicName, style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('#2196F3'))),
        if (doctor != null) pw.Text('${_formatDoctorName(doctor.fullName)} - ${doctor.specialization ?? ''}', style: const pw.TextStyle(fontSize: 14)),
        pw.SizedBox(height: 10),
        pw.Text(title, style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
        pw.Divider(),
        pw.SizedBox(height: 10),
      ],
    );
  }

  static String _formatDoctorName(String fullName) {
    final name = fullName.trim();
    if (name.startsWith('د')) return name;
    return 'د. $name';
  }

  static pw.Widget _buildFooter(DoctorModel? doctor) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        pw.Divider(),
        if (doctor != null) ...[
          pw.Text('العنوان: ${doctor.clinicAddress ?? '-'} | هاتف: ${doctor.clinicPhone ?? '-'}', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
        ],
        pw.Text('تم إنشاء هذا التقرير بواسطة نظام إدارة العيادات', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey500)),
      ],
    );
  }

  static pw.Widget _buildSectionTitle(String title, pw.Font fontBold) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 8),
      padding: const pw.EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      decoration: const pw.BoxDecoration(color: PdfColors.grey200, borderRadius: pw.BorderRadius.all(pw.Radius.circular(4))),
      child: pw.Text(title, style: pw.TextStyle(font: fontBold, fontSize: 14)),
    );
  }

  static pw.Widget _buildRow(String lbl1, String val1, String lbl2, String val2) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 6),
      child: pw.Row(
        children: [
          pw.Expanded(child: pw.Text('$lbl1 $val1')),
          pw.Expanded(child: pw.Text('$lbl2 $val2')),
        ],
      ),
    );
  }

  static pw.Widget _buildFullRow(String lbl, String val) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 6),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(width: 100, child: pw.Text(lbl, style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
          pw.Expanded(child: pw.Text(val)),
        ],
      ),
    );
  }

  static pw.Widget _buildEyeTable(ExaminationModel exam, pw.Font fontBold) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey400),
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey100),
          children: [
            pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text('العين', textAlign: pw.TextAlign.center, style: pw.TextStyle(font: fontBold))),
            pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text('الكرة (Sph)', textAlign: pw.TextAlign.center, style: pw.TextStyle(font: fontBold))),
            pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text('الأسطوانة (Cyl)', textAlign: pw.TextAlign.center, style: pw.TextStyle(font: fontBold))),
            pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text('المحور (Axis)', textAlign: pw.TextAlign.center, style: pw.TextStyle(font: fontBold))),
            pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text('الإضافة (Add)', textAlign: pw.TextAlign.center, style: pw.TextStyle(font: fontBold))),
          ]
        ),
        pw.TableRow(
          children: [
            pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text('يمنى (OD)', textAlign: pw.TextAlign.center)),
            pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text(exam.odSubjectiveSph?.toStringAsFixed(2) ?? '-', textAlign: pw.TextAlign.center)),
            pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text(exam.odSubjectiveCyl?.toStringAsFixed(2) ?? '-', textAlign: pw.TextAlign.center)),
            pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text(exam.odSubjectiveAxis?.toString() ?? '-', textAlign: pw.TextAlign.center)),
            pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text(exam.odAdd?.toStringAsFixed(2) ?? '-', textAlign: pw.TextAlign.center)),
          ]
        ),
        pw.TableRow(
          children: [
            pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text('يسرى (OS)', textAlign: pw.TextAlign.center)),
            pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text(exam.osSubjectiveSph?.toStringAsFixed(2) ?? '-', textAlign: pw.TextAlign.center)),
            pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text(exam.osSubjectiveCyl?.toStringAsFixed(2) ?? '-', textAlign: pw.TextAlign.center)),
            pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text(exam.osSubjectiveAxis?.toString() ?? '-', textAlign: pw.TextAlign.center)),
            pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text(exam.osAdd?.toStringAsFixed(2) ?? '-', textAlign: pw.TextAlign.center)),
          ]
        ),
      ]
    );
  }
}
