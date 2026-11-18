import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_config.dart';
import '../../core/constants/examination_constants.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/examination_model.dart';
import '../../data/models/patient_model.dart';
import '../../data/models/prescription_model.dart';
import '../../data/repositories/examination_repository.dart';
import '../../data/repositories/prescription_repository.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/suggestion_text_field.dart';
import '../../widgets/custom_autocomplete_field.dart';
import '../../widgets/custom_tags_input.dart';
import '../../widgets/eye_examination_widget.dart';
import '../../widgets/prescription_widget.dart';
import '../../data/repositories/options_repository.dart';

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
  List<String> _maculaOdTags = [];
  List<String> _maculaOsTags = [];
  List<String> _retinaOdTags = [];
  List<String> _retinaOsTags = [];
  final _notesCtrl = TextEditingController();
  final _visitSummaryCtrl = TextEditingController();
  final _radiologyCtrl = TextEditingController();
  final _labCtrl = TextEditingController();
  final _investigationsCtrl = TextEditingController();
  final _treatmentCtrl = TextEditingController();
  DateTime _examDate = DateTime.now();

  // State
  String? _symptomDuration;
  String? _diagnosisType;
  EyeData _odData = EyeData();
  EyeData _osData = EyeData();
  List<PrescriptionModel> _prescriptions = [];

  bool get _isEdit => widget.existingExam != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) _loadExisting(widget.existingExam!);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final examId = widget.existingExam?.id;
      if (_isEdit && examId != null && !AppConfig.isOrthopedic) {
        final items = await context
            .read<PrescriptionRepository>()
            .getByExaminationId(examId);
        if (mounted) setState(() => _prescriptions = items);
      }
      if (!mounted) return;
      final opts = context.read<OptionsRepository>();
      if (AppConfig.isOrthopedic) {
        opts.loadOptions('visit_summary');
        opts.loadOptions('radiology_exam');
        opts.loadOptions('lab_exam');
        opts.loadOptions('treatment');
      } else {
        opts.loadOptions('chief_complaint');
      }
    });
  }

  void _loadExisting(ExaminationModel e, {bool keepDate = false}) {
    _complaintCtrl.text = e.chiefComplaint ?? '';
    _visitSummaryCtrl.text = e.visitSummary ?? '';
    _radiologyCtrl.text = e.radiologyExam ?? '';
    _labCtrl.text = e.labExam ?? '';
    _investigationsCtrl.text = e.investigations ?? '';
    _treatmentCtrl.text = e.treatment ?? '';
    _diagnosisCodeCtrl.text = e.diagnosisCode ?? '';
    _diagnosisNotesCtrl.text = e.diagnosisNotes ?? '';
    if (!keepDate) {
      final parsed = DateTime.tryParse(e.examinationDate);
      if (parsed != null) _examDate = parsed;
    }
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
    _symptomDuration = e.symptomDuration;
    _diagnosisType = e.diagnosisType;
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
      nearCyl: e.odNearCyl,
      nearAxis: e.odNearAxis,
      cycloSph: e.odCycloSph,
      cycloCyl: e.odCycloCyl,
      cycloAxis: e.odCycloAxis,
      autoAdd: e.odAutoAdd,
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
      nearCyl: e.osNearCyl,
      nearAxis: e.osNearAxis,
      cycloSph: e.osCycloSph,
      cycloCyl: e.osCycloCyl,
      cycloAxis: e.osCycloAxis,
      autoAdd: e.osAutoAdd,
    );
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    _complaintCtrl.dispose();
    _diagnosisCodeCtrl.dispose();
    _diagnosisNotesCtrl.dispose();
    _notesCtrl.dispose();
    _visitSummaryCtrl.dispose();
    _radiologyCtrl.dispose();
    _labCtrl.dispose();
    _investigationsCtrl.dispose();
    _treatmentCtrl.dispose();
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
        _loadExisting(lastExam, keepDate: true);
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

  String? _nullIfEmpty(String value) {
    final text = value.trim();
    return text.isEmpty ? null : text;
  }

  Future<void> _pickExamDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _examDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      helpText: 'اختر تاريخ المعاينة',
      cancelText: 'إلغاء',
      confirmText: 'تأكيد',
    );
    if (picked != null) setState(() => _examDate = picked);
  }

  Future<void> _saveOrthopedic() async {
    setState(() => _isLoading = true);
    final examRepo = context.read<ExaminationRepository>();
    final opts = context.read<OptionsRepository>();
    final now = DateTime.now().toIso8601String();
    final date = DateTime(_examDate.year, _examDate.month, _examDate.day);
    final exam = ExaminationModel(
      id: widget.existingExam?.id,
      patientId: widget.patient.id!,
      examinationDate: date.toIso8601String().substring(0, 10),
      chiefComplaint: _nullIfEmpty(_complaintCtrl.text),
      visitSummary: _nullIfEmpty(_visitSummaryCtrl.text),
      radiologyExam: _nullIfEmpty(_radiologyCtrl.text),
      labExam: _nullIfEmpty(_labCtrl.text),
      investigations: _nullIfEmpty(_investigationsCtrl.text),
      treatment: _nullIfEmpty(_treatmentCtrl.text),
      notes: _nullIfEmpty(_notesCtrl.text),
      createdAt: widget.existingExam?.createdAt ?? now,
    );

    int? examId;
    if (_isEdit) {
      await examRepo.updateExamination(exam);
      examId = exam.id;
    } else {
      examId = await examRepo.addExamination(exam);
    }

    opts.rememberText('visit_summary', _visitSummaryCtrl.text);
    opts.rememberText('radiology_exam', _radiologyCtrl.text);
    opts.rememberText('lab_exam', _labCtrl.text);
    opts.rememberList('treatment', _treatmentCtrl.text);

    if (!mounted) return;
    setState(() => _isLoading = false);
    if (examId != null || _isEdit) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم حفظ المعاينة بنجاح',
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

  Future<void> _save() async {
    if (AppConfig.isOrthopedic) {
      await _saveOrthopedic();
      return;
    }
    setState(() => _isLoading = true);
    final examRepo = context.read<ExaminationRepository>();
    final prescRepo = context.read<PrescriptionRepository>();
    final now = DateTime.now().toIso8601String();
    final exam = ExaminationModel(
      id: widget.existingExam?.id,
      patientId: widget.patient.id!,
      examinationDate: DateTime(_examDate.year, _examDate.month, _examDate.day)
          .toIso8601String()
          .substring(0, 10),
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
      odNearCyl: _odData.nearCyl,
      odNearAxis: _odData.nearAxis,
      odCycloSph: _odData.cycloSph,
      odCycloCyl: _odData.cycloCyl,
      odCycloAxis: _odData.cycloAxis,
      odAutoAdd: _odData.autoAdd,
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
      osNearCyl: _osData.nearCyl,
      osNearAxis: _osData.nearAxis,
      osCycloSph: _osData.cycloSph,
      osCycloCyl: _osData.cycloCyl,
      osCycloAxis: _osData.cycloAxis,
      osAutoAdd: _osData.autoAdd,
      slitLampFindings: _slitLampTags.isEmpty ? null : _slitLampTags.join(', '),
      fundusFindings: _fundusTags.isEmpty ? null : _fundusTags.join(', '),
      maculaOd: _maculaOdTags.isEmpty ? null : _maculaOdTags.join(', '),
      maculaOs: _maculaOsTags.isEmpty ? null : _maculaOsTags.join(', '),
      retinaVesselsOd: _retinaOdTags.isEmpty ? null : _retinaOdTags.join(', '),
      retinaVesselsOs: _retinaOsTags.isEmpty ? null : _retinaOsTags.join(', '),
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      createdAt: widget.existingExam?.createdAt ?? now,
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
    opts.rememberText('chief_complaint', _complaintCtrl.text, limit: 10);
    for (final t in _slitLampTags) {
      opts.addOption('slit_lamp', t);
    }
    for (final t in _fundusTags) {
      opts.addOption('fundus', t);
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
        toolbarHeight: 78,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_isEdit ? AppConfig.editVisitLabel : AppConfig.newVisitLabel,
                style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 14,
                    fontWeight: FontWeight.w700)),
            Text(p.fullName,
                style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
            Text(p.ageDisplay,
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
              text: AppConfig.saveVisitLabel,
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
      body: AppConfig.isOrthopedic ? _buildOrthopedicExamBody() : Row(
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
                          text: AppConfig.saveVisitLabel,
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
      Consumer<OptionsRepository>(
        builder: (context, opts, _) {
          return SuggestionTextField(
            label: 'الشكاية الرئيسية',
            controller: _complaintCtrl,
            suggestions: opts.getOptions('chief_complaint').reversed.toList(),
            prefixIcon: Icons.chat_bubble_outline,
            hint: 'ما يشكو منه المريض...',
            maxLines: 2,
            asList: false,
            onDelete: (value) => opts.deleteOption('chief_complaint', value),
            onDeleteAll: () => _confirmClearComplaints(opts),
          );
        },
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

  Future<bool> _confirmDelete(String title, String message) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title,
            style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
        content: Text(message, style: const TextStyle(fontFamily: 'Cairo')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('حذف',
                style: TextStyle(fontFamily: 'Cairo', color: AppColors.danger)),
          ),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _confirmClearSuggestions(
      OptionsRepository opts, String category, String label) async {
    final ok = await _confirmDelete(
      'حذف الاقتراحات',
      'هل تريد حذف كل اقتراحات "$label"؟',
    );
    if (ok) await opts.clearCategory(category);
  }

  Future<void> _confirmClearComplaints(OptionsRepository opts) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف كل الشكايات',
            style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
        content: const Text(
          'هل تريد حذف كل اقتراحات الشكاية الرئيسية؟',
          style: TextStyle(fontFamily: 'Cairo'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('حذف الكل',
                style: TextStyle(fontFamily: 'Cairo', color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (ok == true) await opts.clearCategory('chief_complaint');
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

  Widget _buildOrthopedicExamBody() {
    return SingleChildScrollView(
      controller: _scrollCtrl,
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _card('المعاينة', Icons.event_note_outlined, [
                InkWell(
                  onTap: _pickExamDate,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today,
                            size: 18, color: AppColors.textSecondary),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'اليوم والتاريخ',
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              AppDateUtils.formatArabicDate(_examDate),
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Text(
                          'تعديل',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Consumer<OptionsRepository>(
                  builder: (context, opts, child) {
                    return Column(
                      children: [
                        CustomTextField(
                          label: 'الشكوى الرئيسية',
                          controller: _complaintCtrl,
                          prefixIcon: Icons.chat_bubble_outline,
                          hint: 'ما يشكو منه المريض...',
                          isMultiline: true,
                          maxLines: 2,
                        ),
                        const SizedBox(height: 16),
                        SuggestionTextField(
                          label: 'الفحص السريري',
                          controller: _visitSummaryCtrl,
                          suggestions: opts.getOptions('visit_summary'),
                          prefixIcon: Icons.medical_information_outlined,
                          hint: 'نتيجة الفحص السريري...',
                          maxLines: 4,
                          asList: false,
                          onDelete: (value) async {
                            if (await _confirmDelete(
                                'حذف الاقتراح', 'حذف "$value"؟')) {
                              await opts.deleteOption('visit_summary', value);
                            }
                          },
                          onDeleteAll: () => _confirmClearSuggestions(
                              opts, 'visit_summary', 'الفحص السريري'),
                        ),
                        const SizedBox(height: 16),
                        SuggestionTextField(
                          label: 'الفحص الشعاعي',
                          controller: _radiologyCtrl,
                          suggestions: opts.getOptions('radiology_exam'),
                          prefixIcon: Icons.image_search_outlined,
                          hint: 'نتيجة الصور والأشعة...',
                          maxLines: 3,
                          asList: false,
                          onDelete: (value) async {
                            if (await _confirmDelete(
                                'حذف الاقتراح', 'حذف "$value"؟')) {
                              await opts.deleteOption('radiology_exam', value);
                            }
                          },
                          onDeleteAll: () => _confirmClearSuggestions(
                              opts, 'radiology_exam', 'الفحص الشعاعي'),
                        ),
                        const SizedBox(height: 16),
                        SuggestionTextField(
                          label: 'الفحص المخبري',
                          controller: _labCtrl,
                          suggestions: opts.getOptions('lab_exam'),
                          prefixIcon: Icons.science_outlined,
                          hint: 'نتيجة التحاليل المخبرية...',
                          maxLines: 3,
                          asList: false,
                          onDelete: (value) async {
                            if (await _confirmDelete(
                                'حذف الاقتراح', 'حذف "$value"؟')) {
                              await opts.deleteOption('lab_exam', value);
                            }
                          },
                          onDeleteAll: () => _confirmClearSuggestions(
                              opts, 'lab_exam', 'الفحص المخبري'),
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          label: 'استقصاءات متممة',
                          controller: _investigationsCtrl,
                          prefixIcon: Icons.biotech_outlined,
                          hint: 'تحاليل أو صور أو فحوصات إضافية...',
                          isMultiline: true,
                          maxLines: 3,
                        ),
                        const SizedBox(height: 16),
                        SuggestionTextField(
                          label: 'العلاج',
                          controller: _treatmentCtrl,
                          suggestions: opts.getOptions('treatment'),
                          prefixIcon: Icons.medication_outlined,
                          hint: 'الخطة العلاجية...',
                          maxLines: 3,
                          onDelete: (value) async {
                            if (await _confirmDelete(
                                'حذف الاقتراح', 'حذف "$value"؟')) {
                              await opts.deleteOption('treatment', value);
                            }
                          },
                          onDeleteAll: () => _confirmClearSuggestions(
                              opts, 'treatment', 'العلاج'),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'ملاحظات',
                  controller: _notesCtrl,
                  prefixIcon: Icons.notes_outlined,
                  hint: 'أي ملاحظات أخرى...',
                  isMultiline: true,
                  maxLines: 3,
                ),
              ]),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      text: AppConfig.saveVisitLabel,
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
    );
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
