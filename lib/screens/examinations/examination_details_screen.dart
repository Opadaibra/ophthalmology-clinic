import 'package:flutter/material.dart';
import 'package:ophthalmology_clinic/data/repositories/examination_repository.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_config.dart';
import '../../core/utils/date_utils.dart';
import '../../core/constants/examination_constants.dart';
import '../../data/models/examination_model.dart';
import '../../data/models/patient_model.dart';
import '../../data/models/prescription_model.dart';
import '../../data/repositories/prescription_repository.dart';
import '../../data/repositories/doctor_repository.dart';
import '../../core/utils/pdf_generator.dart';
import 'new_examination_screen.dart';

class ExaminationDetailsScreen extends StatefulWidget {
  final ExaminationModel examination;
  final PatientModel patient;

  ExaminationDetailsScreen({
    super.key,
    required this.examination,
    required this.patient,
  });

  @override
  State<ExaminationDetailsScreen> createState() =>
      _ExaminationDetailsScreenState();
}

class _ExaminationDetailsScreenState extends State<ExaminationDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.examination.id != null) {
        context
            .read<PrescriptionRepository>()
            .loadForExamination(widget.examination.id!);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.examination;
    final prescriptions = context.watch<PrescriptionRepository>().prescriptions;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        toolbarHeight: AppConfig.isGynecology ? 92 : kToolbarHeight,
        title: AppConfig.isGynecology
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'تفاصيل المعاينة',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 14,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    widget.patient.fullName,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 13,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    widget.patient.resolvedAgeDisplay.isEmpty
                        ? 'العمر غير محدد'
                        : widget.patient.resolvedAgeDisplay,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12,
                      height: 1.2,
                      color: Colors.white70,
                    ),
                  ),
                ],
              )
            : Text(
                '${AppConfig.isEye ? 'تفاصيل الفحص' : 'تفاصيل المعاينة'} - ${widget.patient.fullName}'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          TextButton.icon(
            onPressed: () async {
              final docRepo = context.read<DoctorRepository>();
              await docRepo.loadDoctor();
              await PdfGenerator.printExaminationDetails(
                patient: widget.patient,
                exam: e,
                prescriptions: prescriptions,
                doctor: docRepo.doctor,
              );
            },
            icon: Icon(Icons.print_outlined, color: Colors.white, size: 16),
            label: Text('طباعة',
                style: TextStyle(fontFamily: 'Cairo', color: Colors.white)),
          ),
          TextButton.icon(
            onPressed: () => _confirmDelete(context, e.id!),
            icon: Icon(Icons.delete_outline, color: AppColors.danger, size: 16),
            label: Text('حذف',
                style: TextStyle(fontFamily: 'Cairo', color: AppColors.danger)),
          ),
          TextButton.icon(
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => NewExaminationScreen(
                  patient: widget.patient,
                  existingExam: e,
                ),
              ),
            ),
            icon: Icon(Icons.edit_outlined, color: Colors.white, size: 16),
            label: Text('تعديل',
                style: TextStyle(fontFamily: 'Cairo', color: Colors.white)),
          ),
          SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: AppConfig.isGynecology
            ? _buildGynecologyDetails(e, prescriptions)
            : AppConfig.isOrthopedic
            ? _buildOrthopedicDetails(e, prescriptions)
            : Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // رأس الفحص
            _buildHeader(e),
            SizedBox(height: 16),
            // العيون
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildEyeCard('العين اليمنى (OD)', e, true)),
                SizedBox(width: 16),
                Expanded(child: _buildEyeCard('العين اليسرى (OS)', e, false)),
              ],
            ),
            SizedBox(height: 16),
            // الفحوصات المتخصصة
            _buildSpecializedCard(e),
            SizedBox(height: 16),
            // الروشتة
            if (prescriptions.isNotEmpty) _buildPrescriptionCard(prescriptions),
          ],
        ),
      ),
    );
  }

  Widget _buildOrthopedicDetails(
      ExaminationModel e, List<PrescriptionModel> prescriptions) {
    final date = DateTime.tryParse(e.examinationDate);
    final rows = <MapEntry<String, String>>[
      if (e.chiefComplaint?.isNotEmpty == true)
        MapEntry('الشكوى الرئيسية', e.chiefComplaint!),
      if (e.visitSummary?.isNotEmpty == true)
        MapEntry('الفحص السريري', e.visitSummary!),
      if (e.radiologyExam?.isNotEmpty == true)
        MapEntry('الفحص الشعاعي', e.radiologyExam!),
      if (e.labExam?.isNotEmpty == true)
        MapEntry('الفحص المخبري', e.labExam!),
      if (e.investigations?.isNotEmpty == true)
        MapEntry('استقصاءات متممة', e.investigations!),
      if (e.treatment?.isNotEmpty == true) MapEntry('العلاج', e.treatment!),
      if (e.notes?.isNotEmpty == true) MapEntry('ملاحظات', e.notes!),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(color: AppColors.shadow, blurRadius: 4, offset: Offset(0, 2))
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                date == null
                    ? e.examinationDate
                    : AppDateUtils.formatArabicDate(date),
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${widget.patient.fullName}  •  ${widget.patient.ageDisplay}  •  ${widget.patient.gender}',
                style: const TextStyle(
                    fontFamily: 'Cairo', fontSize: 13, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ...rows.map((row) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                        color: AppColors.shadow, blurRadius: 4, offset: Offset(0, 2))
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      row.key,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      row.value,
                      style: const TextStyle(fontFamily: 'Cairo', fontSize: 14, height: 1.6),
                    ),
                  ],
                ),
              ),
            )),
        if (prescriptions.isNotEmpty) ...[
          const SizedBox(height: 4),
          _buildPrescriptionCard(prescriptions),
        ],
      ],
    );
  }

  Widget _buildGynecologyDetails(
      ExaminationModel e, List<PrescriptionModel> prescriptions) {
    String? dateText(String? iso) {
      final parsed = AppDateUtils.parseIso(iso);
      if (parsed == null) return null;
      return AppDateUtils.formatDate(parsed);
    }

    final rows = <MapEntry<String, String>>[
      if (e.chiefComplaint?.isNotEmpty == true)
        MapEntry('سبب الزيارة', e.chiefComplaint!),
      if (e.vaginalDeliveries != null || e.cesareanDeliveries != null)
        MapEntry('عدد الولادات', '${e.deliveryCount}'),
      if (e.cesareanDeliveries != null) MapEntry('قيصري', '${e.cesareanDeliveries}'),
      if (e.vaginalDeliveries != null) MapEntry('طبيعي', '${e.vaginalDeliveries}'),
      if (e.miscarriages != null) MapEntry('عدد الإسقاطات', '${e.miscarriages}'),
      if (e.radiologyExam?.isNotEmpty == true) MapEntry('الإيكو', e.radiologyExam!),
      if (e.menstrualPattern?.isNotEmpty == true)
        MapEntry('الفحص النسائي', e.menstrualPattern!),
      if (dateText(e.lmpDate) != null) MapEntry('LMP', dateText(e.lmpDate)!),
      if (dateText(e.eddDate) != null) MapEntry('EDD', dateText(e.eddDate)!),
      if (e.treatment?.isNotEmpty == true) MapEntry('الخطة العلاجية', e.treatment!),
      if (e.notes?.isNotEmpty == true) MapEntry('ملاحظات', e.notes!),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _labeledVisit(e, rows),
        if (prescriptions.isNotEmpty) ...[
          const SizedBox(height: 4),
          _buildPrescriptionCard(prescriptions),
        ],
      ],
    );
  }

  Widget _labeledVisit(ExaminationModel e, List<MapEntry<String, String>> rows) {
    final date = DateTime.tryParse(e.examinationDate);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(color: AppColors.shadow, blurRadius: 4, offset: Offset(0, 2))
            ],
          ),
          child: Text(
            date == null ? e.examinationDate : AppDateUtils.formatArabicDate(date),
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(height: 16),
        ...rows.map((row) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                        color: AppColors.shadow, blurRadius: 4, offset: Offset(0, 2))
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      row.key,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      row.value,
                      style: const TextStyle(
                          fontFamily: 'Cairo', fontSize: 14, height: 1.6),
                    ),
                  ],
                ),
              ),
            )),
      ],
    );
  }

  Widget _buildHeader(ExaminationModel e) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: AppColors.shadow, blurRadius: 4, offset: Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                    color: AppColors.primaryVeryLight,
                    borderRadius: BorderRadius.circular(8)),
                child: Text(
                  e.examinationDate.length >= 10
                      ? e.examinationDate.substring(0, 10)
                      : e.examinationDate,
                  style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary),
                ),
              ),
              SizedBox(width: 8),
              if (e.diagnosisType?.isNotEmpty == true)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                      color: AppColors.successLight,
                      borderRadius: BorderRadius.circular(8)),
                  child: Text(e.diagnosisType!,
                      style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12,
                          color: AppColors.success,
                          fontWeight: FontWeight.w600)),
                ),
            ],
          ),
          if (e.chiefComplaint?.isNotEmpty == true) ...[
            SizedBox(height: 12),
            _infoRow('الشكاية', e.chiefComplaint!, Icons.chat_bubble_outline),
          ],
          if (e.eyeMovements?.isNotEmpty == true)
            _infoRow(
              'حركات العين',
              [
                e.eyeMovements,
                if (e.eyeMovementsNote?.isNotEmpty == true) e.eyeMovementsNote,
              ].join(' — '),
              Icons.swap_horiz_rounded,
            ),
          if (e.symptomDuration?.isNotEmpty == true)
            _infoRow('مدة الأعراض', e.symptomDuration!, Icons.timer_outlined),
          if (e.diagnosisCode?.isNotEmpty == true)
            _infoRow('رمز التشخيص', e.diagnosisCode!, Icons.code),
          if (e.diagnosisNotes?.isNotEmpty == true)
            _infoRow('ملاحظات التشخيص', e.diagnosisNotes!, Icons.notes),
          if (e.notes?.isNotEmpty == true)
            _infoRow('ملاحظات إضافية', e.notes!, Icons.note_alt_outlined),
        ],
      ),
    );
  }

  Widget _buildEyeCard(String title, ExaminationModel e, bool isOd) {
    final color = isOd ? AppColors.odColor : AppColors.osColor;
    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border(right: BorderSide(color: color, width: 4)),
        boxShadow: [
          BoxShadow(
              color: AppColors.shadow, blurRadius: 4, offset: Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: color)),
          Divider(height: 16),
          _eyeSection('حدة النظر (UCVA)', [
            _eyeRow('بعيد', isOd ? e.odUcvaFar : e.osUcvaFar),
            _eyeRow('قريب', isOd ? e.odUcvaNear : e.osUcvaNear),
          ]),
          _eyeSection('النظر بالنظارة', [
            _eyeRow('بعيد', isOd ? e.odPresentingVaFar : e.osPresentingVaFar),
            _eyeRow('قريب', isOd ? e.odPresentingVaNear : e.osPresentingVaNear),
          ]),
          _eyeSection('جهاز الكمبيوتر', [
            _eyeRow(
                'الكرة (Sph)',
                ExaminationConstants.formatSphCyl(
                    isOd ? e.odAutorefractorSph : e.osAutorefractorSph)),
            _eyeRow(
                'الأسطوانة (Cyl)',
                (isOd ? e.odAutorefractorCyl : e.osAutorefractorCyl)
                    ?.toStringAsFixed(2)),
            _eyeRow(
                'المحور (Axis)',
                (isOd ? e.odAutorefractorAxis : e.osAutorefractorAxis) != null
                    ? '${(isOd ? e.odAutorefractorAxis : e.osAutorefractorAxis)!.toInt()}°'
                    : null),
          ]),
          _eyeSection('الوصفة المعتمدة (Distance)', [
            _eyeRow(
                'الكرة (Sph)',
                ExaminationConstants.formatSphCyl(
                    isOd ? e.odSubjectiveSph : e.osSubjectiveSph)),
            _eyeRow(
                'الأسطوانة (Cyl)',
                (isOd ? e.odSubjectiveCyl : e.osSubjectiveCyl)
                    ?.toStringAsFixed(2)),
            _eyeRow(
                'المحور (Axis)',
                (isOd ? e.odSubjectiveAxis : e.osSubjectiveAxis) != null
                    ? '${(isOd ? e.odSubjectiveAxis : e.osSubjectiveAxis)!.toInt()}°'
                    : null),
            _eyeRow(
                'الإضافة - Near (Add)',
                (isOd ? e.odAdd : e.osAdd) != null
                    ? '+${(isOd ? e.odAdd : e.osAdd)!.toStringAsFixed(2)}'
                    : null),
          ]),
          _eyeSection('بعد شلل المطابقة (Cycloplegic)', [
            _eyeRow(
                'الكرة (Sph)',
                ExaminationConstants.formatSphCyl(
                    isOd ? e.odCycloSph : e.osCycloSph)),
            _eyeRow(
                'الأسطوانة (Cyl)',
                (isOd ? e.odCycloCyl : e.osCycloCyl)
                    ?.toStringAsFixed(2)),
            _eyeRow(
                'المحور (Axis)',
                (isOd ? e.odCycloAxis : e.osCycloAxis) != null
                    ? '${(isOd ? e.odCycloAxis : e.osCycloAxis)!.toInt()}°'
                    : null),
            _eyeRow(
                'الإضافة - Auto (Add)',
                (isOd ? e.odAutoAdd : e.osAutoAdd) != null
                    ? '+${(isOd ? e.odAutoAdd : e.osAutoAdd)!.toStringAsFixed(2)}'
                    : null),
          ]),
        ],
      ),
    );
  }

  Widget _eyeSection(String title, List<Widget> rows) {
    final hasData =
        rows.any((w) => w is _EyeRowWidget && w.value?.isNotEmpty == true);
    if (!hasData) return SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 8, bottom: 4),
          child: Text(title,
              style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary)),
        ),
        ...rows,
        SizedBox(height: 4),
      ],
    );
  }

  Widget _eyeRow(String label, String? value) =>
      _EyeRowWidget(label: label, value: value);

  Widget _buildSpecializedCard(ExaminationModel e) {
    final rows = <(String, String?, String?)>[
      ('الأجفان', e.eyelidsOd, e.eyelidsOs),
      ('ملتحمة القرنية', e.conjunctivaOd, e.conjunctivaOs),
      ('البيت الأمامي', e.anteriorChamberOd, e.anteriorChamberOs),
      ('العدسة', e.lensOd, e.lensOs),
      ('الجسم الزجاجي', e.vitreousOd, e.vitreousOs),
      ('الشبكية', e.retinaExamOd, e.retinaExamOs),
      ('العصب البصري', e.opticNerveOd ?? e.opticDiscOd, e.opticNerveOs ?? e.opticDiscOs),
      ('C/D', e.cdTextOd ?? e.cupDiscRatioOd?.toString(), e.cdTextOs ?? e.cupDiscRatioOs?.toString()),
      ('ضغط العين', e.iopFindingOd ?? (e.iopOd == null ? null : e.iopOd!.round().toString()), e.iopFindingOs ?? (e.iopOs == null ? null : e.iopOs!.round().toString())),
    ];
    final visible = rows.where((r) =>
        (r.$2?.isNotEmpty == true) || (r.$3?.isNotEmpty == true));
    final hasLegacy = e.slitLampFindings?.isNotEmpty == true ||
        e.fundusFindings?.isNotEmpty == true ||
        e.maculaOd?.isNotEmpty == true ||
        e.maculaOs?.isNotEmpty == true;
    if (visible.isEmpty && !hasLegacy) return const SizedBox.shrink();
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: AppColors.shadow, blurRadius: 4, offset: Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('الفحوصات المتخصصة',
              style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 14,
                  fontWeight: FontWeight.w700)),
          Divider(height: 16),
          for (final row in visible)
            _infoRow(
              row.$1,
              'يمين: ${row.$2?.isNotEmpty == true ? row.$2 : '-'}  |  يسار: ${row.$3?.isNotEmpty == true ? row.$3 : '-'}',
              Icons.remove_red_eye_outlined,
            ),
          if (e.slitLampFindings?.isNotEmpty == true)
            _infoRow('المصباح الشقي', e.slitLampFindings!,
                Icons.flashlight_on_outlined),
          if (e.fundusFindings?.isNotEmpty == true)
            _infoRow('قاع العين', e.fundusFindings!, Icons.visibility_outlined),
          if (e.maculaOd?.isNotEmpty == true || e.maculaOs?.isNotEmpty == true)
            _infoRow(
                'اللطخة الصفراء',
                'OD: ${e.maculaOd ?? '-'} | OS: ${e.maculaOs ?? '-'}',
                Icons.blur_on_outlined),
        ],
      ),
    );
  }

  Widget _buildPrescriptionCard(List<PrescriptionModel> prescriptions) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: AppColors.shadow, blurRadius: 4, offset: Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.medication_rounded,
                  color: AppColors.primary, size: 18),
              SizedBox(width: 8),
              Text('الأدوية الموصوفة',
                  style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 14,
                      fontWeight: FontWeight.w700)),
            ],
          ),
          Divider(height: 16),
          ...prescriptions.asMap().entries.map((entry) {
            final i = entry.key;
            final p = entry.value;
            return Container(
              margin: EdgeInsets.only(bottom: 8),
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: AppColors.primary,
                    child: Text('${i + 1}',
                        style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white)),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.drugName,
                            style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 13,
                                fontWeight: FontWeight.w700)),
                        if (p.category?.isNotEmpty == true)
                          Text(p.category!,
                              style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 12,
                                  color: AppColors.textSecondary)),
                        if (p.dosage?.isNotEmpty == true)
                          Text('الجرعة: ${p.dosage}',
                              style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 12,
                                  color: AppColors.textSecondary)),
                        if (p.frequency?.isNotEmpty == true)
                          Text('التكرار: ${p.frequency}',
                              style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 12,
                                  color: AppColors.textSecondary)),
                        if (p.duration?.isNotEmpty == true)
                          Text('المدة: ${p.duration}',
                              style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 12,
                                  color: AppColors.textSecondary)),
                        if (p.notes?.isNotEmpty == true)
                          Text('ملاحظات: ${p.notes}',
                              style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 11,
                                  color: AppColors.textLight)),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value, IconData icon) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 14, color: AppColors.textSecondary),
          SizedBox(width: 8),
          Text('$label: ',
              style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary)),
          Expanded(
              child: Text(value,
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 12))),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, int examId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تأكيد الحذف', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold, color: AppColors.danger)),
        content: const Text('هل أنت متأكد من حذف هذه المعاينة نهائياً؟ سيتم حذف جميع الوصفات الطبية المرتبطة بها.', style: TextStyle(fontFamily: 'Cairo')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo', color: AppColors.textLight)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final success = await context.read<ExaminationRepository>().deleteExamination(examId, widget.patient.id!);
              if (success && mounted) {
                Navigator.pop(context); // العودة لشاشة تفاصيل المريض
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم حذف المعاينة بنجاح', style: TextStyle(fontFamily: 'Cairo')), backgroundColor: AppColors.success),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('حذف', style: TextStyle(fontFamily: 'Cairo', color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _EyeRowWidget extends StatelessWidget {
  final String label;
  final String? value;
  _EyeRowWidget({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    if (value == null || value!.isEmpty || value == '-')
      return SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(label,
                style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    color: AppColors.textSecondary)),
          ),
          Text(value!,
              style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
