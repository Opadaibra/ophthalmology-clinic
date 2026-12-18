import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_config.dart';
import '../../core/themes/theme_provider.dart';
import '../../data/models/doctor_model.dart';
import '../../data/repositories/doctor_repository.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class SettingsScreen extends StatefulWidget {
  SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  bool _isSaving = false;

  // Doctor controllers
  late TextEditingController _nameCtrl;
  late TextEditingController _specCtrl;
  late TextEditingController _licenseCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _addressCtrl;
  late TextEditingController _clinicNameCtrl;
  late TextEditingController _clinicPhoneCtrl;
  late TextEditingController _clinicAddressCtrl;
  late TextEditingController _bioCtrl;

  String? _profileImagePath;
  String? _signaturePath;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
    _initControllers();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<DoctorRepository>().loadDoctor();
      _fillFromDoctor(context.read<DoctorRepository>().doctor);
    });
  }

  void _initControllers() {
    _nameCtrl = TextEditingController();
    _specCtrl = TextEditingController();
    _licenseCtrl = TextEditingController();
    _phoneCtrl = TextEditingController();
    _emailCtrl = TextEditingController();
    _addressCtrl = TextEditingController();
    _clinicNameCtrl = TextEditingController();
    _clinicPhoneCtrl = TextEditingController();
    _clinicAddressCtrl = TextEditingController();
    _bioCtrl = TextEditingController();
  }

  void _fillFromDoctor(DoctorModel? d) {
    if (d == null) return;
    setState(() {
      _nameCtrl.text = d.fullName;
      _specCtrl.text = d.specialization ?? '';
      _licenseCtrl.text = d.licenseNumber ?? '';
      _phoneCtrl.text = d.phone ?? '';
      _emailCtrl.text = d.email ?? '';
      _addressCtrl.text = d.address ?? '';
      final storedClinic = d.clinicName ?? '';
      final eyeClinicName = storedClinic.contains('عيون') ||
          storedClinic.contains('العينية');
      final replaceClinic = storedClinic.isEmpty ||
          eyeClinicName ||
          (AppConfig.isGynecology && storedClinic.contains('عظام'));
      _clinicNameCtrl.text = !AppConfig.isEye && replaceClinic
          ? AppConfig.clinicName
          : storedClinic;
      _clinicPhoneCtrl.text = d.clinicPhone ?? '';
      _clinicAddressCtrl.text = d.clinicAddress ?? '';
      _bioCtrl.text = d.bio ?? '';
      _profileImagePath = d.profileImagePath;
      _signaturePath = d.signaturePath;
    });
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _nameCtrl.dispose(); _specCtrl.dispose(); _licenseCtrl.dispose();
    _phoneCtrl.dispose(); _emailCtrl.dispose(); _addressCtrl.dispose();
    _clinicNameCtrl.dispose(); _clinicPhoneCtrl.dispose();
    _clinicAddressCtrl.dispose(); _bioCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(bool isProfile) async {
    final result = await FilePicker.pickFiles(
      type: FileType.image,
      allowMultiple: false,
    );
    if (result != null && result.files.isNotEmpty) {
      setState(() {
        if (isProfile) {
          _profileImagePath = result.files.first.path;
        } else {
          _signaturePath = result.files.first.path;
        }
      });
    }
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('اسم الطبيب مطلوب', style: TextStyle(fontFamily: 'Cairo')),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }
    setState(() => _isSaving = true);
    final repo = context.read<DoctorRepository>();
    final existing = repo.doctor;
    final doctor = DoctorModel(
      id: existing?.id,
      fullName: _nameCtrl.text.trim(),
      specialization: _specCtrl.text.trim().isEmpty ? null : _specCtrl.text.trim(),
      licenseNumber: _licenseCtrl.text.trim().isEmpty ? null : _licenseCtrl.text.trim(),
      phone: _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
      email: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
      address: _addressCtrl.text.trim().isEmpty ? null : _addressCtrl.text.trim(),
      clinicName: _clinicNameCtrl.text.trim().isEmpty ? null : _clinicNameCtrl.text.trim(),
      clinicPhone: _clinicPhoneCtrl.text.trim().isEmpty ? null : _clinicPhoneCtrl.text.trim(),
      clinicAddress: _clinicAddressCtrl.text.trim().isEmpty ? null : _clinicAddressCtrl.text.trim(),
      bio: _bioCtrl.text.trim().isEmpty ? null : _bioCtrl.text.trim(),
      profileImagePath: _profileImagePath,
      signaturePath: _signaturePath,
    );
    final success = await repo.saveDoctor(doctor);
    if (mounted) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success ? 'تم حفظ المعلومات بنجاح' : 'حدث خطأ أثناء الحفظ',
            style: TextStyle(fontFamily: 'Cairo'),
          ),
          backgroundColor: success ? AppColors.success : AppColors.danger,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('الإعدادات'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          labelStyle: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600),
          unselectedLabelStyle: TextStyle(fontFamily: 'Cairo', fontSize: 13),
          tabs: [
            Tab(icon: Icon(Icons.person_outline, size: 18), text: 'الطبيب'),
            Tab(icon: Icon(Icons.local_hospital_outlined, size: 18), text: 'العيادة'),
            Tab(icon: Icon(Icons.settings_outlined, size: 18), text: 'إعدادات التطبيق'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _buildDoctorTab(),
          _buildClinicTab(),
          _buildAboutTab(),
        ],
      ),
    );
  }

  Widget _buildDoctorTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // صورة الطبيب
          Column(
            children: [
              _buildImagePicker(
                label: 'صورة الطبيب',
                path: _profileImagePath,
                isProfile: true,
              ),
              SizedBox(height: 16),
              _buildImagePicker(
                label: 'صورة التوقيع',
                path: _signaturePath,
                isProfile: false,
                width: 160,
                height: 80,
              ),
            ],
          ),
          SizedBox(width: 24),
          // بيانات الطبيب
          Expanded(
            child: _section('بيانات الطبيب', Icons.person_outline, [
              CustomTextField(
                label: 'الاسم الكامل',
                controller: _nameCtrl,
                isRequired: true,
                prefixIcon: Icons.person,
                readOnly: true, // قفل حقل اسم الطبيب
                hint: 'لا يمكن تعديل اسم الطبيب',
              ),
              SizedBox(height: 12),
              CustomTextField(
                label: 'التخصص',
                controller: _specCtrl,
                prefixIcon: Icons.medical_services_outlined,
                hint: 'مثال: استشاري طب وجراحة العيون',
              ),
              SizedBox(height: 12),
              CustomTextField(
                label: 'رقم الترخيص الطبي',
                controller: _licenseCtrl,
                prefixIcon: Icons.badge_outlined,
              ),
              SizedBox(height: 12),
              CustomTextField(
                label: 'رقم الهاتف',
                controller: _phoneCtrl,
                prefixIcon: Icons.phone,
                keyboardType: TextInputType.phone,
              ),
              SizedBox(height: 12),
              CustomTextField(
                label: 'البريد الإلكتروني',
                controller: _emailCtrl,
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),
              SizedBox(height: 12),
              CustomTextField(
                label: 'نبذة تعريفية',
                controller: _bioCtrl,
                isMultiline: true,
                maxLines: 3,
                prefixIcon: Icons.description_outlined,
                hint: 'مؤهلات وخبرات الطبيب...',
              ),
              SizedBox(height: 20),
              CustomButton(
                text: 'حفظ بيانات الطبيب',
                onPressed: _isSaving ? null : _save,
                isLoading: _isSaving,
                isFullWidth: true,
                icon: Icons.save_outlined,
              ),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildClinicTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(24),
      child: _section('معلومات العيادة', Icons.local_hospital_outlined, [
        CustomTextField(
          label: 'اسم العيادة',
          controller: _clinicNameCtrl,
          prefixIcon: Icons.business_outlined,
          hint: AppConfig.isGynecology
              ? 'مثال: عيادة النساء والتوليد'
              : AppConfig.isOrthopedic
                  ? 'مثال: عيادة العظام'
                  : 'مثال: عيادة النور للعيون',
        ),
        SizedBox(height: 12),
        CustomTextField(
          label: 'هاتف العيادة',
          controller: _clinicPhoneCtrl,
          prefixIcon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
        ),
        SizedBox(height: 12),
        CustomTextField(
          label: 'عنوان العيادة',
          controller: _clinicAddressCtrl,
          prefixIcon: Icons.location_on_outlined,
          isMultiline: true,
          maxLines: 2,
          hint: 'المدينة، الحي، الشارع...',
        ),
        SizedBox(height: 12),
        CustomTextField(
          label: 'العنوان الشخصي',
          controller: _addressCtrl,
          prefixIcon: Icons.home_outlined,
          isMultiline: true,
          maxLines: 2,
        ),
        SizedBox(height: 20),
        CustomButton(
          text: 'حفظ معلومات العيادة',
          onPressed: _isSaving ? null : _save,
          isLoading: _isSaving,
          isFullWidth: true,
          icon: Icons.save_outlined,
        ),
      ]),
    );
  }

  Widget _buildAboutTab() {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (AppConfig.isGynecology)
              _section('الهوية البصرية', Icons.palette_outlined, [
                const Text(
                  'ألوان العيادة ثابتة من شعار الأم والطفل: وردي وكريمي.',
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 13, height: 1.6),
                ),
              ])
            else if (AppConfig.isEye)
              _section('الهوية البصرية', Icons.palette_outlined, [
                const Text(
                  'ألوان العيادة ثابتة حسب هوية الدكتور معاذ إبراهيم: تركواز وذهبي.',
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 13, height: 1.6),
                ),
              ])
            else
            _section('تخصيص المظهر', Icons.color_lens_outlined, [
              Text('لون التطبيق الأساسي', style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.bold)),
              SizedBox(height: 12),
              Consumer<ThemeProvider>(
                builder: (context, themeProvider, child) {
                  final colors = [
                    Color(0xFF1A5276),
                    Color(0xFF27AE60),
                    Color(0xFF8E44AD),
                    Color(0xFFD35400),
                    Color(0xFF2C3E50),
                  ];
                  return Row(
                    children: colors.map((color) {
                      final isSelected = themeProvider.primaryColor.value == color.value;
                      return GestureDetector(
                        onTap: () => themeProvider.updatePrimaryColor(color),
                        child: Container(
                          margin: EdgeInsets.only(left: 12),
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected ? AppColors.primary : Colors.transparent,
                              width: 3,
                            ),
                            boxShadow: [
                              if (isSelected) BoxShadow(color: AppColors.shadow, blurRadius: 4, offset: Offset(0, 2))
                            ],
                          ),
                          child: isSelected ? Icon(Icons.check, color: Colors.white, size: 20) : null,
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ]),
            SizedBox(height: 40),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                AppConfig.logoAsset,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(height: 16),
            Text(
              AppConfig.isEye ? AppConfig.appTitle : AppConfig.clinicName,
              style: TextStyle(fontFamily: 'Cairo', fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary),
            ),
            SizedBox(height: 8),
            Text(
              'الإصدار 1.0.0',
              style: TextStyle(fontFamily: 'Cairo', fontSize: 16, color: AppColors.textSecondary),
            ),
            SizedBox(height: 24),
            _aboutCard('قاعدة البيانات', 'SQLite محلية - بدون انترنت', Icons.storage_outlined),
            _aboutCard('نظام التشغيل', 'Windows Desktop', Icons.computer_outlined),
            _aboutCard('إطار العمل', 'Flutter + Dart', Icons.code_outlined),
            _aboutCard(
              'الهدف',
              AppConfig.isGynecology
                  ? 'توثيق معاينات عيادة النساء والتوليد'
                  : AppConfig.isOrthopedic
                      ? 'توثيق معاينات عيادة طب العظام'
                      : 'تسريع عمل طبيب العيون وتوثيق الفحوصات',
              Icons.medical_services_outlined,
            ),
            SizedBox(height: 24),
            Text(
              'جميع البيانات محفوظة محلياً على الجهاز\nلا يتم إرسال أي بيانات إلى الإنترنت',
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AppColors.textLight),
            ),
          ],
        ),
      ),
    );
  }

  Widget _aboutCard(String label, String value, IconData icon) {
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          SizedBox(width: 12),
          Text('$label: ', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600)),
          Text(value, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildImagePicker({
    required String label,
    required String? path,
    required bool isProfile,
    double width = 120,
    double height = 120,
  }) {
    return Column(
      children: [
        Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600)),
        SizedBox(height: 8),
        GestureDetector(
          onTap: () => _pickImage(isProfile),
          child: Container(
            width: width, height: height,
            decoration: BoxDecoration(
              color: AppColors.primaryVeryLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primaryLight, width: 2, style: BorderStyle.solid),
            ),
            child: path != null && File(path).existsSync()
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.file(File(path), fit: BoxFit.cover),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(isProfile ? Icons.person_add_outlined : Icons.draw_outlined,
                          color: AppColors.primary, size: 28),
                      SizedBox(height: 6),
                      Text('اضغط لاختيار\nصورة', textAlign: TextAlign.center,
                          style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AppColors.primary)),
                    ],
                  ),
          ),
        ),
        if (path != null) ...[
          SizedBox(height: 4),
          TextButton(
            onPressed: () => setState(() => isProfile ? _profileImagePath = null : _signaturePath = null),
            child: Text('حذف الصورة', style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AppColors.danger)),
          ),
        ],
      ],
    );
  }

  Widget _section(String title, IconData icon, List<Widget> children) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32, height: 32,
                decoration: BoxDecoration(color: AppColors.primaryVeryLight, borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, color: AppColors.primary, size: 18),
              ),
              SizedBox(width: 10),
              Text(title, style: TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w700)),
            ],
          ),
          SizedBox(height: 16),
          Divider(color: AppColors.borderLight),
          SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}