import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_config.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/validators.dart';
import '../../data/models/patient_model.dart';
import '../../data/repositories/patient_repository.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/custom_tags_input.dart';
import '../../data/repositories/options_repository.dart';
import '../examinations/new_examination_screen.dart';

class AddEditPatientScreen extends StatefulWidget {
  final PatientModel? patient;
  const AddEditPatientScreen({super.key, this.patient});

  @override
  State<AddEditPatientScreen> createState() => _AddEditPatientScreenState();
}

class _AddEditPatientScreenState extends State<AddEditPatientScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool get _isEdit => widget.patient != null;

  // Controllers
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _altPhoneCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _occupationCtrl;
  late final TextEditingController _chronicCtrl;
  late final TextEditingController _allergyCtrl;
  late final TextEditingController _surgicalCtrl;
  late final TextEditingController _familyCtrl;
  late final TextEditingController _birthDisplayCtrl;
  late final TextEditingController _medicalTextCtrl;
  late final TextEditingController _surgicalTextCtrl;
  late final TextEditingController _notesCtrl;
  late final TextEditingController _ageYearsCtrl;

  List<String> _chronicTags = [];
  List<String> _allergyTags = [];
  List<String> _surgicalTags = [];
  List<String> _familyTags = [];

  String _gender = 'ذكر';
  String? _maritalStatus;
  String _clinicBranch = AppConfig.clinicDamascus;
  DateTime? _birthDate;
  int _ageYears = 0;
  int _ageMonths = 0;

  @override
  void initState() {
    super.initState();
    final p = widget.patient;
    _nameCtrl = TextEditingController(text: p?.fullName);
    _phoneCtrl = TextEditingController(text: p?.phone);
    _altPhoneCtrl = TextEditingController(text: p?.alternatePhone);
    _emailCtrl = TextEditingController(text: p?.email);
    _addressCtrl = TextEditingController(text: p?.address);
    _occupationCtrl = TextEditingController(text: p?.occupation);
    _chronicCtrl = TextEditingController(text: p?.chronicDiseases);
    _allergyCtrl = TextEditingController(text: p?.drugAllergies);
    _surgicalCtrl = TextEditingController(text: p?.surgicalHistory);
    _familyCtrl = TextEditingController(text: p?.familyHistory);
    _birthDisplayCtrl = TextEditingController(
      text: p?.birthDate != null
          ? AppDateUtils.formatDate(AppDateUtils.parseIso(p!.birthDate))
          : '',
    );
    _medicalTextCtrl = TextEditingController(text: p?.chronicDiseases);
    _surgicalTextCtrl = TextEditingController(text: p?.surgicalHistory);
    _notesCtrl = TextEditingController(text: p?.notes);
    _ageYearsCtrl = TextEditingController(
      text: (p != null && ((p.ageYears) > 0 || (p.ageMonths) > 0))
          ? '${p.ageYears}'
          : '',
    );
    _chronicTags = p?.chronicDiseases?.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList() ?? [];
    _allergyTags = p?.drugAllergies?.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList() ?? [];
    _surgicalTags = p?.surgicalHistory?.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList() ?? [];
    _familyTags = p?.familyHistory?.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList() ?? [];
    _gender = p?.gender ?? (AppConfig.isGynecology ? 'أنثى' : 'ذكر');
    _maritalStatus = p?.maritalStatus;
    _clinicBranch = p?.clinicBranch ?? AppConfig.clinicDamascus;
    _ageYears = p?.ageYears ?? 0;
    _ageMonths = p?.ageMonths ?? 0;
    if (p?.birthDate != null) {
      _birthDate = AppDateUtils.parseIso(p!.birthDate);
      if (!AppConfig.isEye && _ageYears == 0 && _ageMonths == 0) {
        final age = AppDateUtils.calculateAge(_birthDate!);
        _ageYears = age['years'] ?? 0;
        _ageMonths = age['months'] ?? 0;
        if (_ageYears > 0 || _ageMonths > 0) {
          _ageYearsCtrl.text = '$_ageYears';
        }
      }
    }
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final opts = context.read<OptionsRepository>();
      if (AppConfig.isOrthopedic) {
        opts.loadOptions('medical_history');
        opts.loadOptions('surgical_history');
      } else if (AppConfig.isEye) {
        opts.loadOptions('chronic');
        opts.loadOptions('allergy');
        opts.loadOptions('surgical');
        opts.loadOptions('family');
      }
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _phoneCtrl.dispose();
    _altPhoneCtrl.dispose(); _emailCtrl.dispose(); _addressCtrl.dispose();
    _occupationCtrl.dispose(); _chronicCtrl.dispose(); _allergyCtrl.dispose();
    _surgicalCtrl.dispose(); _familyCtrl.dispose();
    _birthDisplayCtrl.dispose();
    _medicalTextCtrl.dispose();
    _surgicalTextCtrl.dispose();
    _notesCtrl.dispose();
    _ageYearsCtrl.dispose();
    super.dispose();
  }

  void _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(1990),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      helpText: 'اختر تاريخ الميلاد',
      cancelText: 'إلغاء',
      confirmText: 'تأكيد',
    );
    if (picked != null) {
      setState(() {
        _birthDate = picked;
        _birthDisplayCtrl.text = AppDateUtils.formatDate(picked);
        final age = AppDateUtils.calculateAge(picked);
        _ageYears = age['years']!;
        _ageMonths = age['months']!;
        _ageYearsCtrl.text = '$_ageYears';
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final text = _ageYearsCtrl.text.trim();
    if (text.isEmpty) {
      _ageYears = 0;
      _ageMonths = 0;
    } else {
      final parsed = int.tryParse(text) ?? 0;
      if (parsed != _ageYears) _ageMonths = 0;
      _ageYears = parsed;
    }
    setState(() => _isLoading = true);
    final repo = context.read<PatientRepository>();
    final existing = widget.patient;
    final patient = PatientModel(
      id: existing?.id,
      fullName: _nameCtrl.text.trim(),
      birthDate: _birthDate?.toIso8601String(),
      ageYears: _ageYears,
      ageMonths: _ageMonths,
      gender: AppConfig.isGynecology ? 'أنثى' : _gender,
      occupation: AppConfig.isEye
          ? (_occupationCtrl.text.trim().isEmpty ? null : _occupationCtrl.text.trim())
          : existing?.occupation,
      phone: _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
      alternatePhone: AppConfig.isEye
          ? (_altPhoneCtrl.text.trim().isEmpty ? null : _altPhoneCtrl.text.trim())
          : existing?.alternatePhone,
      email: AppConfig.isEye
          ? (_emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim())
          : existing?.email,
      address: AppConfig.isEye
          ? (_addressCtrl.text.trim().isEmpty ? null : _addressCtrl.text.trim())
          : existing?.address,
      chronicDiseases: AppConfig.isEye
          ? (_chronicTags.isEmpty ? null : _chronicTags.join(', '))
          : _nullIfEmpty(_medicalTextCtrl.text),
      drugAllergies: AppConfig.isEye
          ? (_allergyTags.isEmpty ? null : _allergyTags.join(', '))
          : existing?.drugAllergies,
      surgicalHistory: AppConfig.isEye
          ? (_surgicalTags.isEmpty ? null : _surgicalTags.join(', '))
          : _nullIfEmpty(_surgicalTextCtrl.text),
      familyHistory: AppConfig.isEye
          ? (_familyTags.isEmpty ? null : _familyTags.join(', '))
          : existing?.familyHistory,
      notes: AppConfig.isEye ? existing?.notes : _nullIfEmpty(_notesCtrl.text),
      maritalStatus: AppConfig.isGynecology ? _maritalStatus : existing?.maritalStatus,
      clinicBranch: AppConfig.isEye ? _clinicBranch : existing?.clinicBranch,
    );

    // حفظ الخيارات الجديدة
    final opts = context.read<OptionsRepository>();
    if (AppConfig.isEye) {
      for (final t in _chronicTags) { opts.addOption('chronic', t); }
      for (final t in _allergyTags) { opts.addOption('allergy', t); }
      for (final t in _surgicalTags) { opts.addOption('surgical', t); }
      for (final t in _familyTags) { opts.addOption('family', t); }
    }

    bool success;
    int? newPatientId;
    if (_isEdit) {
      success = await repo.updatePatient(patient);
    } else {
      newPatientId = await repo.addPatient(patient);
      success = newPatientId != null;
    }

    if (mounted) {
      setState(() => _isLoading = false);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEdit ? 'تم تحديث بيانات المريض' : 'تمت إضافة المريض بنجاح',
                style: const TextStyle(fontFamily: 'Cairo')),
            backgroundColor: AppColors.success,
          ),
        );
        if (_isEdit) {
          Navigator.pop(context, true);
        } else {
          // تحويل مباشر لشاشة إضافة معاينة للمريض الجديد
          final newPatient = patient.copyWith(id: newPatientId);
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => NewExaminationScreen(patient: newPatient),
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(repo.error ?? 'حدث خطأ', style: const TextStyle(fontFamily: 'Cairo')),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_isEdit ? 'تعديل بيانات المريض' : 'إضافة مريض جديد'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: CustomButton(
              text: _isEdit ? 'حفظ التعديلات' : 'حفظ المريض',
              onPressed: _isLoading ? null : _save,
              isLoading: _isLoading,
              icon: Icons.save_outlined,
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: AppConfig.isGynecology
              ? _buildGynecologyForm()
              : AppConfig.isOrthopedic
              ? _buildOrthopedicForm()
              : Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              // العمود الأيسر
              Expanded(
                child: Column(
                  children: [
                    _section('البيانات الشخصية والتعريفية', Icons.person_outline, [
                      CustomTextField(
                        label: 'الاسم الكامل',
                        controller: _nameCtrl,
                        isRequired: true,
                        prefixIcon: Icons.person,
                        validator: (v) => AppValidators.required(v, 'الاسم الكامل'),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: GestureDetector(
                              onTap: _pickDate,
                              child: AbsorbPointer(
                                child: CustomTextField(
                                  label: 'تاريخ الميلاد',
                                  readOnly: true,
                                  onTap: _pickDate,
                                  prefixIcon: Icons.calendar_today,
                                  initialValue: _birthDate != null
                                      ? AppDateUtils.formatDate(_birthDate)
                                      : null,
                                  hint: 'اضغط لاختيار التاريخ',
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: CustomTextField(
                              label: 'العمر (سنة)',
                              controller: _ageYearsCtrl,
                              prefixIcon: Icons.cake_outlined,
                              keyboardType: TextInputType.number,
                              hint: 'يدوياً',
                              onChanged: (v) {
                                final digits = v.replaceAll(RegExp(r'[^0-9]'), '');
                                if (digits != v) {
                                  _ageYearsCtrl.value = TextEditingValue(
                                    text: digits,
                                    selection: TextSelection.collapsed(
                                        offset: digits.length),
                                  );
                                  return;
                                }
                                _ageYears = int.tryParse(digits) ?? 0;
                                _ageMonths = 0;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'الجنس',
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: ['ذكر', 'أنثى'].map((g) {
                              final isSelected = _gender == g;
                              return Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: GestureDetector(
                                  onTap: () => setState(() => _gender = g),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 150),
                                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                                    decoration: BoxDecoration(
                                      color: isSelected ? AppColors.primary : Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: isSelected ? AppColors.primary : AppColors.border,
                                        width: isSelected ? 2 : 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          g == 'ذكر' ? Icons.male : Icons.female,
                                          size: 16,
                                          color: isSelected ? Colors.white : AppColors.textSecondary,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          g,
                                          style: TextStyle(
                                            fontFamily: 'Cairo',
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: isSelected ? Colors.white : AppColors.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text('مكان العيادة',
                          style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 13,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Row(
                        children: AppConfig.clinicBranches.map((branch) {
                          final selected = _clinicBranch == branch;
                          return Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: InkWell(
                              onTap: () => setState(() => _clinicBranch = branch),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 18, vertical: 8),
                                decoration: BoxDecoration(
                                  color: selected ? AppColors.primary : Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: selected
                                        ? AppColors.primary
                                        : AppColors.border,
                                  ),
                                ),
                                child: Text(AppConfig.clinicLabel(branch),
                                    style: TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: selected
                                          ? Colors.white
                                          : AppColors.textPrimary,
                                    )),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        label: 'المهنة',
                        controller: _occupationCtrl,
                        prefixIcon: Icons.work_outline,
                        hint: 'اختياري',
                      ),
                    ]),
                    const SizedBox(height: 16),
                    _section('معلومات التواصل', Icons.contact_phone_outlined, [
                      CustomTextField(
                        label: 'رقم الجوال',
                        controller: _phoneCtrl,
                        prefixIcon: Icons.phone,
                        keyboardType: TextInputType.phone,
                        hint: 'اختياري',
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        label: 'رقم بديل (للطوارئ)',
                        controller: _altPhoneCtrl,
                        prefixIcon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        hint: 'اختياري',
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        label: 'البريد الإلكتروني',
                        controller: _emailCtrl,
                        prefixIcon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        hint: 'اختياري',
                        validator: AppValidators.email,
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        label: 'العنوان السكني',
                        controller: _addressCtrl,
                        prefixIcon: Icons.location_on_outlined,
                        isMultiline: true,
                        maxLines: 2,
                        hint: 'اختياري',
                      ),
                    ]),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              // العمود الأيمن
              Expanded(
                child: Consumer<OptionsRepository>(
                  builder: (context, opts, child) {
                    return _section('التاريخ الطبي العام والوراثي', Icons.medical_information_outlined, [
                      CustomTagsInput(
                        label: 'الأمراض المزمنة',
                        initialTags: _chronicTags,
                        suggestions: opts.getOptions('chronic'),
                        onTagsChanged: (tags) => _chronicTags = tags,
                        onAddSuggestion: (value) => opts.addOption('chronic', value),
                        onDeleteSuggestion: (value) =>
                            opts.deleteOption('chronic', value),
                        prefixIcon: Icons.sick_outlined,
                        showSuggestionsAsButtons: true,
                      ),
                      const SizedBox(height: 12),
                      CustomTagsInput(
                        label: 'الحساسية الدوائية',
                        initialTags: _allergyTags,
                        suggestions: opts.getOptions('allergy'),
                        onTagsChanged: (tags) => _allergyTags = tags,
                        onAddSuggestion: (value) => opts.addOption('allergy', value),
                        onDeleteSuggestion: (value) =>
                            opts.deleteOption('allergy', value),
                        prefixIcon: Icons.warning_amber_outlined,
                        showSuggestionsAsButtons: true,
                      ),
                      const SizedBox(height: 12),
                      CustomTagsInput(
                        label: 'السوابق الجراحية',
                        initialTags: _surgicalTags,
                        suggestions: opts.getOptions('surgical'),
                        onTagsChanged: (tags) => _surgicalTags = tags,
                        onAddSuggestion: (value) => opts.addOption('surgical', value),
                        onDeleteSuggestion: (value) =>
                            opts.deleteOption('surgical', value),
                        prefixIcon: Icons.local_hospital_outlined,
                        showSuggestionsAsButtons: true,
                      ),
                      const SizedBox(height: 12),
                      CustomTagsInput(
                        label: 'التاريخ العائلي',
                        initialTags: _familyTags,
                        suggestions: opts.getOptions('family'),
                        onTagsChanged: (tags) => _familyTags = tags,
                        onAddSuggestion: (value) => opts.addOption('family', value),
                        onDeleteSuggestion: (value) =>
                            opts.deleteOption('family', value),
                        prefixIcon: Icons.family_restroom_outlined,
                        showSuggestionsAsButtons: true,
                      ),
                    ]);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  text: _isEdit ? 'حفظ التعديلات' : 'إضافة المريض',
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

  String? _nullIfEmpty(String value) {
    final text = value.trim();
    return text.isEmpty ? null : text;
  }

  Widget _buildOrthopedicForm() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Column(
          children: [
            _section('بيانات المريض', Icons.person_outline, [
              CustomTextField(
                label: 'الاسم',
                controller: _nameCtrl,
                isRequired: true,
                prefixIcon: Icons.person,
                validator: (v) => AppValidators.required(v, 'الاسم'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: CustomTextField(
                      label: 'المواليد',
                      controller: _birthDisplayCtrl,
                      readOnly: true,
                      onTap: _pickDate,
                      prefixIcon: Icons.calendar_today,
                      hint: 'اضغط لاختيار تاريخ الميلاد',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomTextField(
                      label: 'العمر (سنة)',
                      controller: _ageYearsCtrl,
                      prefixIcon: Icons.cake_outlined,
                      keyboardType: TextInputType.number,
                      hint: 'يدوياً',
                      onChanged: (v) {
                        final digits = v.replaceAll(RegExp(r'[^0-9]'), '');
                        if (digits != v) {
                          _ageYearsCtrl.value = TextEditingValue(
                            text: digits,
                            selection:
                                TextSelection.collapsed(offset: digits.length),
                          );
                          return;
                        }
                        _ageYears = int.tryParse(digits) ?? 0;
                        _ageMonths = 0;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'الجنس',
                    style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13,
                        fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: ['ذكر', 'أنثى'].map((g) {
                      final isSelected = _gender == g;
                      return Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: GestureDetector(
                          onTap: () => setState(() => _gender = g),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 10),
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.primary : Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.border,
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Text(
                              g,
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'سوابق مرضية',
                controller: _medicalTextCtrl,
                prefixIcon: Icons.medical_information_outlined,
                hint: 'اكتب السوابق المرضية',
                isMultiline: true,
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'سوابق جراحية',
                controller: _surgicalTextCtrl,
                prefixIcon: Icons.local_hospital_outlined,
                hint: 'اكتب السوابق الجراحية',
                isMultiline: true,
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'هاتف',
                controller: _phoneCtrl,
                prefixIcon: Icons.phone,
                keyboardType: TextInputType.phone,
                hint: 'اختياري',
              ),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'ملاحظات',
                controller: _notesCtrl,
                prefixIcon: Icons.notes_outlined,
                isMultiline: true,
                maxLines: 3,
                hint: 'اختياري',
              ),
            ]),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: _isEdit ? 'حفظ التعديلات' : 'إضافة المريض',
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
    );
  }

  Widget _buildGynecologyForm() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Column(
          children: [
            _section('بيانات المريضة', Icons.person_outline, [
              CustomTextField(
                label: 'الاسم',
                controller: _nameCtrl,
                isRequired: true,
                prefixIcon: Icons.person,
                validator: (v) => AppValidators.required(v, 'الاسم'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: CustomTextField(
                      label: 'المواليد',
                      controller: _birthDisplayCtrl,
                      readOnly: true,
                      onTap: _pickDate,
                      prefixIcon: Icons.calendar_today,
                      hint: 'اختياري',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomTextField(
                      label: 'العمر',
                      controller: _ageYearsCtrl,
                      prefixIcon: Icons.cake_outlined,
                      keyboardType: TextInputType.number,
                      hint: 'يدوياً',
                      onChanged: (v) {
                        final digits = v.replaceAll(RegExp(r'[^0-9]'), '');
                        if (digits != v) {
                          _ageYearsCtrl.value = TextEditingValue(
                            text: digits,
                            selection:
                                TextSelection.collapsed(offset: digits.length),
                          );
                          return;
                        }
                        _ageYears = int.tryParse(digits) ?? 0;
                        _ageMonths = 0;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'الوضع العائلي',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: ['متزوجة', 'عزباء'].map((status) {
                  final selected = _maritalStatus == status;
                  return Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: GestureDetector(
                      onTap: () => setState(() {
                        _maritalStatus = selected ? null : status;
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 10),
                        decoration: BoxDecoration(
                          color: selected ? AppColors.primary : Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: selected
                                ? AppColors.primary
                                : AppColors.border,
                            width: selected ? 2 : 1,
                          ),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? Colors.white
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'سوابق مرضية',
                controller: _medicalTextCtrl,
                prefixIcon: Icons.medical_information_outlined,
                hint: 'اختياري',
                isMultiline: true,
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'سوابق جراحية',
                controller: _surgicalTextCtrl,
                prefixIcon: Icons.local_hospital_outlined,
                hint: 'اختياري',
                isMultiline: true,
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'هاتف',
                controller: _phoneCtrl,
                prefixIcon: Icons.phone,
                keyboardType: TextInputType.phone,
                hint: 'اختياري',
              ),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'ملاحظات',
                controller: _notesCtrl,
                prefixIcon: Icons.notes_outlined,
                isMultiline: true,
                maxLines: 3,
                hint: 'اختياري',
              ),
            ]),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: _isEdit ? 'حفظ التعديلات' : 'إضافة المريضة',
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
    );
  }

  Widget _section(String title, IconData icon, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: AppColors.shadow, blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32, height: 32,
                decoration: BoxDecoration(
                  color: AppColors.primaryVeryLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: AppColors.primary, size: 18),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Cairo', fontSize: 14,
                  fontWeight: FontWeight.w700, color: AppColors.textPrimary,
                ),
              ),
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
