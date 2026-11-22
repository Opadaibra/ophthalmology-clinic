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
import '../../widgets/eye_examination_widget.dart';
import '../../widgets/prescription_widget.dart';
import '../../widgets/specialized_exam_table.dart';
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
  final _diagnosisNotesCtrl = TextEditingController();
  final _eyeMovementNoteCtrl = TextEditingController();
  final Map<String, List<String>> _findings = {
    for (final row in specializedFindingRows) ...{
      row.odField: <String>[],
      row.osField: <String>[],
    },
  };
  final Set<String> _eyeMovements = {};
  final _notesCtrl = TextEditingController();
  final _visitSummaryCtrl = TextEditingController();
  final _radiologyCtrl = TextEditingController();
  final _labCtrl = TextEditingController();
  final _investigationsCtrl = TextEditingController();
  final _treatmentCtrl = TextEditingController();
  DateTime _examDate = DateTime.now();

  // State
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
        for (final row in specializedFindingRows) {
          opts.loadOptions(row.category);
        }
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
    _diagnosisNotesCtrl.text = e.diagnosisNotes ?? '';
    _eyeMovementNoteCtrl.text = e.eyeMovementsNote ?? '';
    _eyeMovements
      ..clear()
      ..addAll(_splitTags(e.eyeMovements));
    _loadFindings(e);
    if (!keepDate) {
      final parsed = DateTime.tryParse(e.examinationDate);
      if (parsed != null) _examDate = parsed;
    }
    _notesCtrl.text = e.notes ?? '';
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
    _diagnosisNotesCtrl.dispose();
    _eyeMovementNoteCtrl.dispose();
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
          frequency: p.frequency,
          duration: p.duration,
          notes: p.notes,
          category: p.category,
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

  List<String> _splitTags(String? value) {
    if (value == null || value.trim().isEmpty) return [];
    return value
        .split(RegExp(r'[،,\n]+'))
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();
  }

  String? _joinTags(List<String>? tags) {
    if (tags == null || tags.isEmpty) return null;
    return tags.join('، ');
  }

  void _loadFindings(ExaminationModel e) {
    final values = <String, String?>{
      'eyelidsOd': e.eyelidsOd,
      'eyelidsOs': e.eyelidsOs,
      'conjunctivaOd': e.conjunctivaOd,
      'conjunctivaOs': e.conjunctivaOs,
      'anteriorChamberOd': e.anteriorChamberOd,
      'anteriorChamberOs': e.anteriorChamberOs,
      'lensOd': e.lensOd,
      'lensOs': e.lensOs,
      'vitreousOd': e.vitreousOd,
      'vitreousOs': e.vitreousOs,
      'retinaExamOd': e.retinaExamOd,
      'retinaExamOs': e.retinaExamOs,
      'opticNerveOd': e.opticNerveOd ?? e.opticDiscOd,
      'opticNerveOs': e.opticNerveOs ?? e.opticDiscOs,
      'cdTextOd': e.cdTextOd ?? e.cupDiscRatioOd?.toString(),
      'cdTextOs': e.cdTextOs ?? e.cupDiscRatioOs?.toString(),
      'iopFindingOd':
          e.iopFindingOd ?? (e.iopOd == null ? null : e.iopOd!.round().toString()),
      'iopFindingOs':
          e.iopFindingOs ?? (e.iopOs == null ? null : e.iopOs!.round().toString()),
    };
    for (final entry in values.entries) {
      _findings[entry.key] = _splitTags(entry.value);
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
      symptomDuration: widget.existingExam?.symptomDuration,
      diagnosisCode: widget.existingExam?.diagnosisCode,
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
      slitLampFindings: widget.existingExam?.slitLampFindings,
      fundusFindings: widget.existingExam?.fundusFindings,
      opticDiscOd: widget.existingExam?.opticDiscOd,
      opticDiscOs: widget.existingExam?.opticDiscOs,
      cupDiscRatioOd: widget.existingExam?.cupDiscRatioOd,
      cupDiscRatioOs: widget.existingExam?.cupDiscRatioOs,
      maculaOd: widget.existingExam?.maculaOd,
      maculaOs: widget.existingExam?.maculaOs,
      retinaVesselsOd: widget.existingExam?.retinaVesselsOd,
      retinaVesselsOs: widget.existingExam?.retinaVesselsOs,
      iopOd: widget.existingExam?.iopOd,
      iopOs: widget.existingExam?.iopOs,
      eyeMovements: _eyeMovements.isEmpty ? null : _eyeMovements.join('، '),
      eyeMovementsNote: _eyeMovements.contains(ExaminationConstants.motilityOther)
          ? _nullIfEmpty(_eyeMovementNoteCtrl.text)
          : null,
      eyelidsOd: _joinTags(_findings['eyelidsOd']),
      eyelidsOs: _joinTags(_findings['eyelidsOs']),
      conjunctivaOd: _joinTags(_findings['conjunctivaOd']),
      conjunctivaOs: _joinTags(_findings['conjunctivaOs']),
      anteriorChamberOd: _joinTags(_findings['anteriorChamberOd']),
      anteriorChamberOs: _joinTags(_findings['anteriorChamberOs']),
      lensOd: _joinTags(_findings['lensOd']),
      lensOs: _joinTags(_findings['lensOs']),
      vitreousOd: _joinTags(_findings['vitreousOd']),
      vitreousOs: _joinTags(_findings['vitreousOs']),
      retinaExamOd: _joinTags(_findings['retinaExamOd']),
      retinaExamOs: _joinTags(_findings['retinaExamOs']),
      opticNerveOd: _joinTags(_findings['opticNerveOd']),
      opticNerveOs: _joinTags(_findings['opticNerveOs']),
      cdTextOd: _joinTags(_findings['cdTextOd']),
      cdTextOs: _joinTags(_findings['cdTextOs']),
      iopFindingOd: _joinTags(_findings['iopFindingOd']),
      iopFindingOs: _joinTags(_findings['iopFindingOs']),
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
          opts.addDrug(p.drugName.trim(), category: p.category);
        }
      }
    }

    final opts = context.read<OptionsRepository>();
    opts.rememberList('chief_complaint', _complaintCtrl.text);
    for (final row in specializedFindingRows) {
      for (final tag in [
        ...?_findings[row.odField],
        ...?_findings[row.osField],
      ]) {
        opts.addOption(row.category, tag);
      }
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
      body: AppConfig.isOrthopedic ? _buildOrthopedicExamBody() : _buildEyeExamBody(),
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
            asList: true,
            onDelete: (value) => opts.deleteOption('chief_complaint', value),
            onDeleteAll: () => _confirmClearComplaints(opts),
          );
        },
      ),
      const SizedBox(height: 12),
      Column(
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

  Widget _eyeEditors({required EyeExamPart part}) {
    return EyeExaminationWidget(
      part: part,
      odData: _odData,
      osData: _osData,
      onOdChanged: (d) => setState(() => _odData = d),
      onOsChanged: (d) => setState(() => _osData = d),
    );
  }

  Widget _buildEyeExamBody() {
    return SingleChildScrollView(
      controller: _scrollCtrl,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  children: [
                    _buildBasicInfo(),
                    const SizedBox(height: 16),
                    _card('وصفة النظارة', Icons.remove_red_eye_outlined,
                        [_eyeEditors(part: EyeExamPart.glasses)]),
                    const SizedBox(height: 16),
                    _card('قراءة الكمبيوتر', Icons.computer_outlined,
                        [_eyeEditors(part: EyeExamPart.computer)]),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  children: [
                    _card('القدرة البصرية', Icons.visibility_outlined,
                        [_eyeEditors(part: EyeExamPart.acuity)]),
                    const SizedBox(height: 16),
                    _buildEyeMovements(),
                    const SizedBox(height: 16),
                    _buildPrescriptionSection(),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSpecializedSection(),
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
    );
  }

  Widget _buildEyeMovements() {
    return _card('حركات العين', Icons.swap_horiz_rounded, [
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: ExaminationConstants.eyeMovements.map((item) {
          final selected = _eyeMovements.contains(item);
          return InkWell(
            onTap: () => setState(() {
              if (item == ExaminationConstants.motilityNone) {
                _eyeMovements
                  ..clear()
                  ..add(item);
              } else {
                _eyeMovements.remove(ExaminationConstants.motilityNone);
                if (selected) {
                  _eyeMovements.remove(item);
                } else {
                  _eyeMovements.add(item);
                }
              }
            }),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : AppColors.unselectedButton,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                    color: selected ? AppColors.primary : AppColors.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    selected ? Icons.check_box : Icons.check_box_outline_blank,
                    size: 16,
                    color: selected ? Colors.white : AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(item,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                        color: selected ? Colors.white : AppColors.textPrimary,
                      )),
                ],
              ),
            ),
          );
        }).toList(),
      ),
      if (_eyeMovements.contains(ExaminationConstants.motilityOther)) ...[
        const SizedBox(height: 10),
        CustomTextField(
          label: 'وصف آخر',
          controller: _eyeMovementNoteCtrl,
          hint: 'اكتب الوصف...',
        ),
      ],
    ]);
  }

  Widget _buildSpecializedSection() {
    return _card('الفحوصات المتخصصة', Icons.biotech_outlined, [
      SpecializedExamTable(
        findings: _findings,
        onChanged: (field, tags) => _findings[field] = tags,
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
                          onDelete: (value) =>
                              opts.deleteOption('visit_summary', value),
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
                          onDelete: (value) =>
                              opts.deleteOption('radiology_exam', value),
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
                          onDelete: (value) =>
                              opts.deleteOption('lab_exam', value),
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
                          onDelete: (value) => opts.deleteOption('treatment', value),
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
        border: Border(
          top: BorderSide(
            color: AppConfig.isOrthopedic ? Colors.transparent : AppColors.gold,
            width: 3,
          ),
        ),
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
