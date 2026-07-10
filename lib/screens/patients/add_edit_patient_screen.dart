import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/validators.dart';
import '../../data/models/patient_model.dart';
import '../../data/repositories/patient_repository.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/custom_tags_input.dart';
import '../../data/repositories/options_repository.dart';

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
  String? _bloodGroup;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _altPhoneCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _occupationCtrl;
  late final TextEditingController _chronicCtrl;
  late final TextEditingController _allergyCtrl;
  late final TextEditingController _surgicalCtrl;
  late final TextEditingController _familyCtrl;

  List<String> _chronicTags = [];
  List<String> _allergyTags = [];
  List<String> _surgicalTags = [];
  List<String> _familyTags = [];

  String _gender = 'ذكر';
  DateTime? _birthDate;
  int _ageYears = 0;
  int _ageMonths = 0;

  @override
  void initState() {
    super.initState();
    final p = widget.patient;
    _nameCtrl = TextEditingController(text: p?.fullName);
    _bloodGroup = p?.bloodGroup;
    _phoneCtrl = TextEditingController(text: p?.phone);
    _altPhoneCtrl = TextEditingController(text: p?.alternatePhone);
    _emailCtrl = TextEditingController(text: p?.email);
    _addressCtrl = TextEditingController(text: p?.address);
    _occupationCtrl = TextEditingController(text: p?.occupation);
    _chronicCtrl = TextEditingController(text: p?.chronicDiseases);
    _allergyCtrl = TextEditingController(text: p?.drugAllergies);
    _surgicalCtrl = TextEditingController(text: p?.surgicalHistory);
    _familyCtrl = TextEditingController(text: p?.familyHistory);
    _chronicTags = p?.chronicDiseases?.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList() ?? [];
    _allergyTags = p?.drugAllergies?.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList() ?? [];
    _surgicalTags = p?.surgicalHistory?.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList() ?? [];
    _familyTags = p?.familyHistory?.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList() ?? [];
    _gender = p?.gender ?? 'ذكر';
    _ageYears = p?.ageYears ?? 0;
    _ageMonths = p?.ageMonths ?? 0;
    if (p?.birthDate != null) {
      _birthDate = AppDateUtils.parseIso(p!.birthDate);
    }
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final opts = context.read<OptionsRepository>();
      opts.loadOptions('chronic');
      opts.loadOptions('allergy');
      opts.loadOptions('surgical');
      opts.loadOptions('family');
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _phoneCtrl.dispose();
    _altPhoneCtrl.dispose(); _emailCtrl.dispose(); _addressCtrl.dispose();
    _occupationCtrl.dispose(); _chronicCtrl.dispose(); _allergyCtrl.dispose();
    _surgicalCtrl.dispose(); _familyCtrl.dispose();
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
      final age = AppDateUtils.calculateAge(picked);
      setState(() {
        _birthDate = picked;
        _ageYears = age['years']!;
        _ageMonths = age['months']!;
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    final repo = context.read<PatientRepository>();
    final patient = PatientModel(
      id: widget.patient?.id,
      fullName: _nameCtrl.text.trim(),
      bloodGroup: _bloodGroup,
      birthDate: _birthDate?.toIso8601String(),
      ageYears: _ageYears,
      ageMonths: _ageMonths,
      gender: _gender,
      occupation: _occupationCtrl.text.trim().isEmpty ? null : _occupationCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      alternatePhone: _altPhoneCtrl.text.trim().isEmpty ? null : _altPhoneCtrl.text.trim(),
      email: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
      address: _addressCtrl.text.trim().isEmpty ? null : _addressCtrl.text.trim(),
      chronicDiseases: _chronicTags.isEmpty ? null : _chronicTags.join(', '),
      drugAllergies: _allergyTags.isEmpty ? null : _allergyTags.join(', '),
      surgicalHistory: _surgicalTags.isEmpty ? null : _surgicalTags.join(', '),
      familyHistory: _familyTags.isEmpty ? null : _familyTags.join(', '),
    );

    // حفظ الخيارات الجديدة
    final opts = context.read<OptionsRepository>();
    for (final t in _chronicTags) { opts.addOption('chronic', t); }
    for (final t in _allergyTags) { opts.addOption('allergy', t); }
    for (final t in _surgicalTags) { opts.addOption('surgical', t); }
    for (final t in _familyTags) { opts.addOption('family', t); }

    bool success;
    if (_isEdit) {
      success = await repo.updatePatient(patient);
    } else {
      final id = await repo.addPatient(patient);
      success = id != null;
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
        Navigator.pop(context, true);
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
          child: Column(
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
                      DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'زمرة الدم',
                          prefixIcon: Icon(Icons.bloodtype_outlined),
                          border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
                          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                        value: _bloodGroup,
                        items: ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-']
                            .map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontFamily: 'Cairo'))))
                            .toList(),
                        onChanged: (v) => setState(() => _bloodGroup = v),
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
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'العمر',
                                  style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  height: 48,
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  decoration: BoxDecoration(
                                    color: AppColors.background,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  child: Text(
                                    _birthDate != null
                                        ? AppDateUtils.formatAge(_ageYears, _ageMonths)
                                        : '-',
                                    style: const TextStyle(fontFamily: 'Cairo', fontSize: 13),
                                  ),
                                ),
                              ],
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
                        isRequired: true,
                        prefixIcon: Icons.phone,
                        keyboardType: TextInputType.phone,
                        validator: (v) => AppValidators.combine(v, [
                          (val) => AppValidators.required(val, 'رقم الجوال'),
                          AppValidators.phone,
                        ]),
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        label: 'رقم بديل (للطوارئ)',
                        controller: _altPhoneCtrl,
                        prefixIcon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        hint: 'اختياري',
                        validator: AppValidators.phone,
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
                        prefixIcon: Icons.sick_outlined,
                        showSuggestionsAsButtons: true,
                      ),
                      const SizedBox(height: 12),
                      CustomTagsInput(
                        label: 'الحساسية الدوائية',
                        initialTags: _allergyTags,
                        suggestions: opts.getOptions('allergy'),
                        onTagsChanged: (tags) => _allergyTags = tags,
                        prefixIcon: Icons.warning_amber_outlined,
                        showSuggestionsAsButtons: true,
                      ),
                      const SizedBox(height: 12),
                      CustomTagsInput(
                        label: 'السوابق الجراحية',
                        initialTags: _surgicalTags,
                        suggestions: opts.getOptions('surgical'),
                        onTagsChanged: (tags) => _surgicalTags = tags,
                        prefixIcon: Icons.local_hospital_outlined,
                        showSuggestionsAsButtons: true,
                      ),
                      const SizedBox(height: 12),
                      CustomTagsInput(
                        label: 'التاريخ العائلي',
                        initialTags: _familyTags,
                        suggestions: opts.getOptions('family'),
                        onTagsChanged: (tags) => _familyTags = tags,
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
