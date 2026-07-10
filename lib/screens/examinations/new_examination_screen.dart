import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/examination_constants.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/examination_model.dart';
import '../../data/models/patient_model.dart';
import '../../data/models/prescription_model.dart';
import '../../data/repositories/examination_repository.dart';
import '../../data/repositories/prescription_repository.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/custom_autocomplete_field.dart';
import '../../widgets/custom_tags_input.dart';
import '../../widgets/eye_examination_widget.dart';
import '../../widgets/prescription_widget.dart';
import '../../data/repositories/options_repository.dart';
import '../../widgets/quick_iop_buttons.dart';
import '../../widgets/quick_select_buttons.dart';

class NewExaminationScreen extends StatefulWidget {
  final PatientModel patient;
  final ExaminationModel? existingExam;

  const NewExaminationScreen(
      {super.key, required this.patient, this.existingExam});

  @override
  State<NewExaminationScreen> createState() => _NewExaminationScreenState();
}

class _NewExaminationScreenState extends State<NewExaminationScreen> {
  final _scrollCtrl = ScrollController();
  bool _isLoading = false;

  // Controllers
  final _complaintCtrl = TextEditingController();
  final _diagnosisCodeCtrl = TextEditingController();
  final _diagnosisNotesCtrl = TextEditingController();
  List<String> _slitLampTags = [];
  List<String> _fundusTags = [];
  List<String> _opticDiscOdTags = [];
  List<String> _opticDiscOsTags = [];
  List<String> _maculaOdTags = [];
  List<String> _maculaOsTags = [];
  List<String> _retinaOdTags = [];
  List<String> _retinaOsTags = [];
  final _notesCtrl = TextEditingController();
  final _iopTimeCtrl = TextEditingController();

  // State
  String? _symptomDuration;
  String? _diagnosisType;
  EyeData _odData = EyeData();
  EyeData _osData = EyeData();
  int? _iopOd;
  int? _iopOs;
  String? _iopDevice;
  double? _cdOd;
  double? _cdOs;
  List<PrescriptionModel> _prescriptions = [];

  bool get _isEdit => widget.existingExam != null;

  @override
  void initState() {
    super.initState();
    _iopTimeCtrl.text = AppDateUtils.nowTimeFormatted();
    if (_isEdit) _loadExisting(widget.existingExam!);
  }

  void _loadExisting(ExaminationModel e) {
    _complaintCtrl.text = e.chiefComplaint ?? '';
    _diagnosisCodeCtrl.text = e.diagnosisCode ?? '';
    _diagnosisNotesCtrl.text = e.diagnosisNotes ?? '';
    _slitLampTags = e.slitLampFindings
            ?.split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList() ??
        [];
    _fundusTags = e.fundusFindings
            ?.split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList() ??
        [];
    _opticDiscOdTags = e.opticDiscOd
            ?.split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList() ??
        [];
    _opticDiscOsTags = e.opticDiscOs
            ?.split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList() ??
        [];
    _maculaOdTags = e.maculaOd
            ?.split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList() ??
        [];
    _maculaOsTags = e.maculaOs
            ?.split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList() ??
        [];
    _retinaOdTags = e.retinaVesselsOd
            ?.split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList() ??
        [];
    _retinaOsTags = e.retinaVesselsOs
            ?.split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList() ??
        [];
    _notesCtrl.text = e.notes ?? '';
    _iopTimeCtrl.text = e.iopTime ?? AppDateUtils.nowTimeFormatted();
    _symptomDuration = e.symptomDuration;
    _diagnosisType = e.diagnosisType;
    _iopOd = e.iopOd?.toInt();
    _iopOs = e.iopOs?.toInt();
    _iopDevice = e.iopDevice;
    _cdOd = e.cupDiscRatioOd;
    _cdOs = e.cupDiscRatioOs;
    _odData = EyeData(
      ucvaFar: e.odUcvaFar,
      ucvaNear: e.odUcvaNear,
      presentingVaFar: e.odPresentingVaFar,
      presentingVaNear: e.odPresentingVaNear,
      autoSph: e.odAutorefractorSph,
      autoCyl: e.odAutorefractorCyl,
      autoAxis: e.odAutorefractorAxis,
      subjectiveSph: e.odSubjectiveSph,
      subjectiveCyl: e.odSubjectiveCyl,
      subjectiveAxis: e.odSubjectiveAxis,
      add: e.odAdd,
    );
    _osData = EyeData(
      ucvaFar: e.osUcvaFar,
      ucvaNear: e.osUcvaNear,
      presentingVaFar: e.osPresentingVaFar,
      presentingVaNear: e.osPresentingVaNear,
      autoSph: e.osAutorefractorSph,
      autoCyl: e.osAutorefractorCyl,
      autoAxis: e.osAutorefractorAxis,
      subjectiveSph: e.osSubjectiveSph,
      subjectiveCyl: e.osSubjectiveCyl,
      subjectiveAxis: e.osSubjectiveAxis,
      add: e.osAdd,
    );
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    _complaintCtrl.dispose();
    _diagnosisCodeCtrl.dispose();
    _diagnosisNotesCtrl.dispose();
    _notesCtrl.dispose();
    _iopTimeCtrl.dispose();
    super.dispose();
  }

  Future<void> _importPreviousExam() async {
    setState(() => _isLoading = true);
    try {
      final examRepo = context.read<ExaminationRepository>();
      final prescRepo = context.read<PrescriptionRepository>();
      final lastExam = await examRepo.getLastExamination(widget.patient.id!);
      
      if (lastExam == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('لا توجد معاينات سابقة لهذا المريض', style: TextStyle(fontFamily: 'Cairo'))),
          );
        }
        return;
      }
      
      final previousPrescriptions = await prescRepo.getByExaminationId(lastExam.id!);
      
      setState(() {
        _loadExisting(lastExam);
        _prescriptions = previousPrescriptions.map((p) => PrescriptionModel(
          drugName: p.drugName,
          dosage: p.dosage,
          duration: p.duration,
          notes: p.notes,
        )).toList();
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم استيراد معلومات المعاينة السابقة بنجاح', style: TextStyle(fontFamily: 'Cairo')), backgroundColor: AppColors.success),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('حدث خطأ أثناء الاستيراد', style: const TextStyle(fontFamily: 'Cairo')), backgroundColor: AppColors.danger),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _save() async {
    setState(() => _isLoading = true);
    final examRepo = context.read<ExaminationRepository>();
    final prescRepo = context.read<PrescriptionRepository>();
    final now = DateTime.now().toIso8601String();
    final exam = ExaminationModel(
      id: widget.existingExam?.id,
      patientId: widget.patient.id!,
      examinationDate: now.substring(0, 10),
      chiefComplaint: _complaintCtrl.text.trim().isEmpty
          ? null
          : _complaintCtrl.text.trim(),
      symptomDuration: _symptomDuration,
      diagnosisCode: _diagnosisCodeCtrl.text.trim().isEmpty
          ? null
          : _diagnosisCodeCtrl.text.trim(),
      diagnosisType: _diagnosisType,
      diagnosisNotes: _diagnosisNotesCtrl.text.trim().isEmpty
          ? null
          : _diagnosisNotesCtrl.text.trim(),
      odUcvaFar: _odData.ucvaFar,
      odUcvaNear: _odData.ucvaNear,
      odPresentingVaFar: _odData.presentingVaFar,
      odPresentingVaNear: _odData.presentingVaNear,
      odAutorefractorSph: _odData.autoSph,
      odAutorefractorCyl: _odData.autoCyl,
      odAutorefractorAxis: _odData.autoAxis,
      odSubjectiveSph: _odData.subjectiveSph,
      odSubjectiveCyl: _odData.subjectiveCyl,
      odSubjectiveAxis: _odData.subjectiveAxis,
      odAdd: _odData.add,
      osUcvaFar: _osData.ucvaFar,
      osUcvaNear: _osData.ucvaNear,
      osPresentingVaFar: _osData.presentingVaFar,
      osPresentingVaNear: _osData.presentingVaNear,
      osAutorefractorSph: _osData.autoSph,
      osAutorefractorCyl: _osData.autoCyl,
      osAutorefractorAxis: _osData.autoAxis,
      osSubjectiveSph: _osData.subjectiveSph,
      osSubjectiveCyl: _osData.subjectiveCyl,
      osSubjectiveAxis: _osData.subjectiveAxis,
      osAdd: _osData.add,
      iopOd: _iopOd?.toDouble(),
      iopOs: _iopOs?.toDouble(),
      iopDevice: _iopDevice,
      iopTime: _iopTimeCtrl.text,
      slitLampFindings: _slitLampTags.isEmpty ? null : _slitLampTags.join(', '),
      fundusFindings: _fundusTags.isEmpty ? null : _fundusTags.join(', '),
      opticDiscOd:
          _opticDiscOdTags.isEmpty ? null : _opticDiscOdTags.join(', '),
      opticDiscOs:
          _opticDiscOsTags.isEmpty ? null : _opticDiscOsTags.join(', '),
      cupDiscRatioOd: _cdOd,
      cupDiscRatioOs: _cdOs,
      maculaOd: _maculaOdTags.isEmpty ? null : _maculaOdTags.join(', '),
      maculaOs: _maculaOsTags.isEmpty ? null : _maculaOsTags.join(', '),
      retinaVesselsOd: _retinaOdTags.isEmpty ? null : _retinaOdTags.join(', '),
      retinaVesselsOs: _retinaOsTags.isEmpty ? null : _retinaOsTags.join(', '),
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      createdAt: now,
    );

    int? examId;
    if (_isEdit) {
      await examRepo.updateExamination(exam);
      examId = exam.id;
    } else {
      examId = await examRepo.addExamination(exam);
    }

    if (examId != null && _prescriptions.isNotEmpty) {
      await prescRepo.savePrescriptions(examId, _prescriptions);
      final opts = context.read<OptionsRepository>();
      for (final p in _prescriptions) {
        if (p.drugName.trim().isNotEmpty) {
          opts.addDrug(p.drugName.trim());
        }
      }
    }

    // حفظ الخيارات الجديدة
    final opts = context.read<OptionsRepository>();
    for (final t in _slitLampTags) {
      opts.addOption('slit_lamp', t);
    }
    for (final t in _fundusTags) {
      opts.addOption('fundus', t);
    }
    for (final t in _opticDiscOdTags) {
      opts.addOption('optic_disc', t);
    }
    for (final t in _opticDiscOsTags) {
      opts.addOption('optic_disc', t);
    }
    for (final t in _maculaOdTags) {
      opts.addOption('macula', t);
    }
    for (final t in _maculaOsTags) {
      opts.addOption('macula', t);
    }
    for (final t in _retinaOdTags) {
      opts.addOption('retina', t);
    }
    for (final t in _retinaOsTags) {
      opts.addOption('retina', t);
    }

    if (mounted) {
      setState(() => _isLoading = false);
      if (examId != null || _isEdit) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم حفظ الفحص بنجاح',
                style: TextStyle(fontFamily: 'Cairo')),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(examRepo.error ?? 'حدث خطأ أثناء الحفظ',
                style: const TextStyle(fontFamily: 'Cairo')),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.patient;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_isEdit ? 'تعديل الفحص' : 'فحص جديد',
                style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 14,
                    fontWeight: FontWeight.w700)),
            Text('${p.fullName}',
                style: const TextStyle(
                    fontFamily: 'Cairo', fontSize: 11, color: Colors.white70)),
          ],
        ),
        actions: [
          if (!_isEdit)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              child: CustomButton(
                text: 'استيراد معاينة سابقة',
                onPressed: _isLoading ? null : _importPreviousExam,
                isLoading: _isLoading,
                icon: Icons.restore_page_outlined,
                type: ButtonType.secondary,
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: CustomButton(
              text: 'حفظ الفحص',
              onPressed: _isLoading ? null : _save,
              isLoading: _isLoading,
              icon: Icons.save_outlined,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
            child: CustomButton(
              text: 'إلغاء',
              onPressed: () => Navigator.pop(context),
              type: ButtonType.secondary,
              isOutlined: true,
            ),
          ),
        ],
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // اللوحة الرئيسية
          Expanded(
            flex: 3,
            child: SingleChildScrollView(
              controller: _scrollCtrl,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildBasicInfo(),
                  const SizedBox(height: 16),
                  _buildEyeSection(),
                  const SizedBox(height: 16),
                  _buildSpecializedSection(),
                  const SizedBox(height: 16),
                  _buildPrescriptionSection(),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          text: 'حفظ الفحص',
                          onPressed: _isLoading ? null : _save,
                          isLoading: _isLoading,
                          isFullWidth: true,
                          icon: Icons.save,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomButton(
                          text: 'إلغاء',
                          onPressed: () => Navigator.pop(context),
                          type: ButtonType.secondary,
                          isFullWidth: true,
                          isOutlined: true,
                          icon: Icons.close,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBasicInfo() {
    return _card('المعلومات الأساسية', Icons.info_outline, [
      Row(
        children: [
          Expanded(
            child: CustomTextField(
              label: 'الشكاية الرئيسية',
              controller: _complaintCtrl,
              prefixIcon: Icons.chat_bubble_outline,
              hint: 'ما يشكو منه المريض...',
              isMultiline: true,
              maxLines: 2,
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('مدة الأعراض',
              style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: ExaminationConstants.symptomDurations.map((d) {
              final sel = _symptomDuration == d;
              return GestureDetector(
                onTap: () => setState(() => _symptomDuration = d),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: sel ? AppColors.primary : AppColors.unselectedButton,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                        color: sel ? AppColors.primary : AppColors.border),
                  ),
                  child: Text(d,
                      style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12,
                          fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                          color: sel ? Colors.white : AppColors.textPrimary)),
                ),
              );
            }).toList(),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            flex: 2,
            child: CustomTextField(
              label: 'رمز التشخيص (ICD-11)',
              controller: _diagnosisCodeCtrl,
              prefixIcon: Icons.code,
              hint: 'مثال: H52.1',
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('نوع التشخيص',
                    style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: ExaminationConstants.diagnosisTypes.map((t) {
                    final sel = _diagnosisType == t;
                    return GestureDetector(
                      onTap: () => setState(() => _diagnosisType = t),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 120),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 7),
                        decoration: BoxDecoration(
                          color: sel
                              ? AppColors.success
                              : AppColors.unselectedButton,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                              color:
                                  sel ? AppColors.success : AppColors.border),
                        ),
                        child: Text(t,
                            style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 12,
                                fontWeight:
                                    sel ? FontWeight.w700 : FontWeight.w400,
                                color: sel
                                    ? Colors.white
                                    : AppColors.textPrimary)),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      CustomTextField(
        label: 'ملاحظات التشخيص',
        controller: _diagnosisNotesCtrl,
        isMultiline: true,
        maxLines: 2,
        hint: 'ملاحظات إضافية حول التشخيص...',
      ),
    ]);
  }

  Widget _buildEyeSection() {
    return _card(
        'فحص حدة النظر والقياسات الانكسارية', Icons.remove_red_eye_outlined, [
      EyeExaminationWidget(
        odData: _odData,
        osData: _osData,
        onOdChanged: (d) => setState(() => _odData = d),
        onOsChanged: (d) => setState(() => _osData = d),
      ),
    ]);
  }

  Widget _buildSpecializedSection() {
    return _card('الفحوصات المتخصصة', Icons.biotech_outlined, [
      // IOP
      Text('ضغط العين (IOP)',
          style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.primary)),
      const SizedBox(height: 10),
      QuickIOPButtons(
        selectedValue: _iopOd,
        onValueSelected: (v) => setState(() => _iopOd = v),
        eyeLabel: 'العين اليمنى (OD)',
      ),
      const SizedBox(height: 12),
      QuickIOPButtons(
        selectedValue: _iopOs,
        onValueSelected: (v) => setState(() => _iopOs = v),
        eyeLabel: 'العين اليسرى (OS)',
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('جهاز القياس',
                    style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: ExaminationConstants.iopDevices.map((d) {
                    final sel = _iopDevice == d;
                    return GestureDetector(
                      onTap: () => setState(() => _iopDevice = d),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 120),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color:
                              sel ? AppColors.info : AppColors.unselectedButton,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                              color: sel ? AppColors.info : AppColors.border),
                        ),
                        child: Text(d,
                            style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 11,
                                color: sel
                                    ? Colors.white
                                    : AppColors.textPrimary)),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 150,
            child: CustomTextField(
                label: 'وقت القياس',
                controller: _iopTimeCtrl,
                prefixIcon: Icons.access_time),
          ),
        ],
      ),
      const Divider(height: 24),
      // نسبة الكأس/القرص
      Row(
        children: [
          Expanded(
            child: QuickSelectButtons<double>(
              values: ExaminationConstants.cdRatioValues,
              selectedValue: _cdOd,
              onValueSelected: (v) => setState(() => _cdOd = v),
              label: 'نسبة الكأس/القرص (C/D) - OD',
              displayFunction: (v) => v.toStringAsFixed(1),
              selectedColor: AppColors.odColor,
              buttonHeight: 30,
              buttonMinWidth: 40,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: QuickSelectButtons<double>(
              values: ExaminationConstants.cdRatioValues,
              selectedValue: _cdOs,
              onValueSelected: (v) => setState(() => _cdOs = v),
              label: 'نسبة الكأس/القرص (C/D) - OS',
              displayFunction: (v) => v.toStringAsFixed(1),
              selectedColor: AppColors.osColor,
              buttonHeight: 30,
              buttonMinWidth: 40,
            ),
          ),
        ],
      ),
      const Divider(height: 24),
      // المصباح الشقي وقاع العين
      Consumer<OptionsRepository>(
        builder: (context, opts, child) {
          return Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: CustomTagsInput(
                      label: 'نتائج المصباح الشقي (Slit Lamp)',
                      initialTags: _slitLampTags,
                      suggestions: opts.getOptions('slit_lamp'),
                      onTagsChanged: (tags) => _slitLampTags = tags,
                      showSuggestionsAsButtons: true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomTagsInput(
                      label: 'نتائج قاع العين (Fundus)',
                      initialTags: _fundusTags,
                      suggestions: opts.getOptions('fundus'),
                      onTagsChanged: (tags) => _fundusTags = tags,
                      showSuggestionsAsButtons: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                      child: CustomTagsInput(
                          label: 'العصب البصري OD',
                          initialTags: _opticDiscOdTags,
                          suggestions: opts.getOptions('optic_disc'),
                          onTagsChanged: (tags) => _opticDiscOdTags = tags,
                          showSuggestionsAsButtons: true)),
                  const SizedBox(width: 12),
                  Expanded(
                      child: CustomTagsInput(
                          label: 'العصب البصري OS',
                          initialTags: _opticDiscOsTags,
                          suggestions: opts.getOptions('optic_disc'),
                          onTagsChanged: (tags) => _opticDiscOsTags = tags,
                          showSuggestionsAsButtons: true)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                      child: CustomTagsInput(
                          label: 'البقعة الصفراء OD',
                          initialTags: _maculaOdTags,
                          suggestions: opts.getOptions('macula'),
                          onTagsChanged: (tags) => _maculaOdTags = tags,
                          showSuggestionsAsButtons: true)),
                  const SizedBox(width: 12),
                  Expanded(
                      child: CustomTagsInput(
                          label: 'البقعة الصفراء OS',
                          initialTags: _maculaOsTags,
                          suggestions: opts.getOptions('macula'),
                          onTagsChanged: (tags) => _maculaOsTags = tags,
                          showSuggestionsAsButtons: true)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                      child: CustomTagsInput(
                          label: 'الأوعية الدموية للشبكية OD',
                          initialTags: _retinaOdTags,
                          suggestions: opts.getOptions('retina'),
                          onTagsChanged: (tags) => _retinaOdTags = tags,
                          showSuggestionsAsButtons: true)),
                  const SizedBox(width: 12),
                  Expanded(
                      child: CustomTagsInput(
                          label: 'الأوعية الدموية للشبكية OS',
                          initialTags: _retinaOsTags,
                          suggestions: opts.getOptions('retina'),
                          onTagsChanged: (tags) => _retinaOsTags = tags,
                          showSuggestionsAsButtons: true)),
                ],
              ),
            ],
          );
        },
      ),
      const SizedBox(height: 12),
      CustomTextField(
          label: 'ملاحظات إضافية',
          controller: _notesCtrl,
          isMultiline: true,
          maxLines: 3,
          hint: 'أي ملاحظات أخرى...'),
    ]);
  }

  Widget _buildPrescriptionSection() {
    return _card('الخطة العلاجية والوصفة الدوائية', Icons.medication_rounded, [
      PrescriptionWidget(
        prescriptions: _prescriptions,
        onChanged: (list) => setState(() => _prescriptions = list),
      ),
    ]);
  }

  Widget _card(String title, IconData icon, List<Widget> children) {
    return Container(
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
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                    color: AppColors.primaryVeryLight,
                    borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, color: AppColors.primary, size: 18),
              ),
              const SizedBox(width: 10),
              Text(title,
                  style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary)),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: AppColors.borderLight),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}
