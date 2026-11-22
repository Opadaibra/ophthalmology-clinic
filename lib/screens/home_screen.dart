import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_config.dart';
import '../core/utils/date_utils.dart';
import '../data/models/examination_model.dart';
import '../data/models/patient_model.dart';
import '../data/models/doctor_model.dart';
import '../data/repositories/doctor_repository.dart';
import '../data/repositories/examination_repository.dart';
import '../data/repositories/patient_repository.dart';
import '../widgets/brand_logo.dart';
import '../widgets/doctor_info_card.dart';
import '../widgets/search_bar.dart';
import 'examinations/new_examination_screen.dart';
import 'patients/patients_list_screen.dart';
import 'patients/add_edit_patient_screen.dart';
import 'settings/settings_screen.dart';
import 'settings/backup_restore_screen.dart';

class HomeScreen extends StatefulWidget {
  HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, int> _stats = {};
  List<ExaminationModel> _recentExams = [];
  bool _loadingStats = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  Future<void> _init() async {
    await context.read<DoctorRepository>().loadDoctor();
    await context.read<PatientRepository>().loadAllPatients();
    await _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => _loadingStats = true);
    final stats = await context.read<PatientRepository>().getTodayStats();
    final exams = await context
        .read<ExaminationRepository>()
        .getRecentExaminations(limit: 5);
    if (mounted) {
      setState(() {
        _stats = stats;
        _recentExams = exams;
        _loadingStats = false;
      });
    }
  }

  void _openNewExamination([PatientModel? patient]) {
    if (patient != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => NewExaminationScreen(patient: patient)),
      ).then((_) => _loadStats());
    } else {
      _showPatientPickerDialog();
    }
  }

  void _showPatientPickerDialog() {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppConfig.isOrthopedic
                    ? 'اختر مريضاً لبدء المعاينة'
                    : 'اختر مريضاً لبدء الفحص',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 16),
              SizedBox(
                width: 480,
                child: PatientSearchBar(
                  autofocus: true,
                  onPatientSelected: (p) {
                    Navigator.pop(ctx);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => NewExaminationScreen(patient: p)),
                    ).then((_) => _loadStats());
                  },
                ),
              ),
              SizedBox(height: 12),
              Text(
                'أو أضف مريضاً جديداً:',
                style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    color: AppColors.textSecondary),
              ),
              SizedBox(height: 8),
              TextButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => AddEditPatientScreen()),
                  ).then((_) => _loadStats());
                },
                icon: Icon(Icons.person_add_outlined, size: 16),
                label: Text('إضافة مريض جديد',
                    style: TextStyle(fontFamily: 'Cairo')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final doctor = context.watch<DoctorRepository>().doctor;
    final totalPatients = context.watch<PatientRepository>().totalCount;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // شريط علوي
          _buildTopBar(),
          // المحتوى
          Expanded(
            child: Row(
              
              children: [
                // الشريط الجانبي
                _buildSidebar(totalPatients),
                // المحتوى الرئيسي
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadStats,
                    child: SingleChildScrollView(
                      physics: AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // بطاقة الطبيب
                          DoctorInfoCard(
                            doctor: doctor,
                            onEdit: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => SettingsScreen()),
                            ).then((_) =>
                                context.read<DoctorRepository>().loadDoctor()),
                          ),
                          SizedBox(height: 20),
                          // شريط البحث
                          _buildSearchSection(),
                          SizedBox(height: 20),
                          // الإحصائيات
                          _buildStatsRow(totalPatients),
                          SizedBox(height: 20),
                          // آخر الفحوصات
                          _buildRecentExams(),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      height: 56,
      color: AppColors.primary,
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          if (AppConfig.isOrthopedic)
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.asset(
                AppConfig.logoAsset,
                width: 28,
                height: 28,
                fit: BoxFit.cover,
              ),
            )
          else
            const BrandLogo(size: 32),
          SizedBox(width: 10),
          Text(
            AppConfig.isOrthopedic ? AppConfig.clinicName : 'د. معاذ إبراهيم',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppConfig.isOrthopedic ? Colors.white : AppColors.goldLight,
            ),
          ),
          Spacer(),
          Icon(Icons.calendar_today_outlined, color: Colors.white70, size: 16),
          SizedBox(width: 6),
          Text(
            AppDateUtils.arabicToday,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 13,
              color: Colors.white70,
            ),
          ),
          SizedBox(width: 16),
          IconButton(
            onPressed: _loadStats,
            icon: Icon(Icons.refresh, color: Colors.white70, size: 20),
            tooltip: 'تحديث',
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar(int totalPatients) {
    return Container(
      width: 200,
      color: AppColors.sidebarBackground,
      child: Column(
        children: [
          if (!AppConfig.isOrthopedic) ...[
            const SizedBox(height: 18),
            const BrandLogo(size: 64),
            const SizedBox(height: 6),
            const Text(
              'د. معاذ إبراهيم',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.goldLight,
              ),
            ),
            const SizedBox(height: 12),
          ] else
            SizedBox(height: 20),
          _sidebarItem(Icons.home_outlined, 'الرئيسية', true, () {}),
          _sidebarItem(Icons.people_outline, 'المرضى', false, () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => PatientsListScreen()),
            ).then((_) => _loadStats());
          }),
          _sidebarItem(Icons.add_box_outlined, AppConfig.newVisitLabel, false,
              () => _openNewExamination()),
          _sidebarItem(Icons.settings_outlined, 'الإعدادات', false, () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => SettingsScreen()),
            ).then((_) => context.read<DoctorRepository>().loadDoctor());
          }),
          _sidebarItem(Icons.backup_outlined, 'نسخ واستعادة', false, () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const BackupRestoreScreen()),
            ).then((_) => _loadStats());
          }),
          Spacer(),
          Padding(
            padding: EdgeInsets.all(16),
            child: Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.people, color: Colors.white54, size: 16),
                  SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'إجمالي المرضى',
                        style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 10,
                            color: Colors.white54),
                      ),
                      Text(
                        '$totalPatients',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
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

  Widget _sidebarItem(
      IconData icon, String label, bool isActive, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.primaryLight.withOpacity(0.3)
              : Colors.transparent,
          border: isActive
              ? Border(
                  right: BorderSide(
                    color: AppConfig.isOrthopedic ? Colors.white : AppColors.gold,
                    width: 3,
                  ),
                )
              : null,
        ),
        child: Row(
          children: [
            Icon(icon,
                color: isActive ? Colors.white : Colors.white54, size: 20),
            SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                color: isActive ? Colors.white : Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchSection() {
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
              Icon(Icons.search, color: AppColors.primary, size: 20),
              SizedBox(width: 8),
              Text(
                'البحث السريع عن مريض',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          PatientSearchBar(
            onPatientSelected: (p) => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => NewExaminationScreen(patient: p)),
            ).then((_) => _loadStats()),
          ),
          SizedBox(height: 8),
          Text(
            'اكتب اسم المريض أو رقم الهوية أو رقم الهاتف للبحث الفوري',
            style: TextStyle(
                fontFamily: 'Cairo', fontSize: 11, color: AppColors.textLight),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(int totalPatients) {
    final examCount = _stats['examinations'] ?? 0;
    final newPatientsCount = _stats['new_patients'] ?? 0;
    final prescCount = _stats['prescriptions'] ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'إحصائيات اليوم',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 12),
        Row(
          children: [
            Expanded(
                child: _statCard(AppConfig.isOrthopedic ? 'المعاينات' : 'الفحوصات', '$examCount',
                    Icons.medical_services_outlined, AppColors.primary)),
            SizedBox(width: 12),
            Expanded(
                child: _statCard('مرضى جدد', '$newPatientsCount',
                    Icons.person_add_outlined, AppColors.success)),
            SizedBox(width: 12),
            Expanded(
                child: _statCard('الروشتات', '$prescCount',
                    Icons.receipt_long_outlined, AppColors.warning)),
            SizedBox(width: 12),
            Expanded(
                child: _statCard('إجمالي المرضى', '$totalPatients',
                    Icons.people_outline, AppColors.info)),
          ],
        ),
      ],
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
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
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              Spacer(),
              Text(
                value,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentExams() {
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
              Icon(Icons.history, color: AppColors.primary, size: 20),
              SizedBox(width: 8),
              Text(
                AppConfig.isOrthopedic ? 'آخر المعاينات' : 'آخر الفحوصات',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              Spacer(),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => PatientsListScreen()),
                ),
                child: Text('عرض الكل',
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 12)),
              ),
            ],
          ),
          SizedBox(height: 8),
          if (_loadingStats)
            Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_recentExams.isEmpty)
            Padding(
              padding: EdgeInsets.all(20),
              child: Center(
                child: Text(
                  AppConfig.isOrthopedic ? 'لا توجد معاينات حتى الآن' : 'لا توجد فحوصات حتى الآن',
                  style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 13,
                      color: AppColors.textLight),
                ),
              ),
            )
          else
            Builder(builder: (context) {
              final patients = context.watch<PatientRepository>().patients;
              return ListView.separated(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: _recentExams.length,
              separatorBuilder: (_, __) => Divider(height: 1),
              itemBuilder: (_, i) {
                final e = _recentExams[i];
                PatientModel? matched;
                for (final patient in patients) {
                  if (patient.id == e.patientId) {
                    matched = patient;
                    break;
                  }
                }
                final ageText = AppConfig.isOrthopedic &&
                        matched != null &&
                        (matched.ageYears > 0 || matched.ageMonths > 0)
                    ? matched.ageDisplay
                    : null;
                return ListTile(
                  dense: true,
                  leading: CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.primaryVeryLight,
                    child: Text(
                      '${i + 1}',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  title: Text(
                    ageText == null
                        ? (e.patientName ?? 'مريض')
                        : '${e.patientName ?? 'مريض'} • $ageText',
                    style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13,
                        fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    e.chiefComplaint ??
                        e.visitSummary ??
                        e.diagnosisCode ??
                        (AppConfig.isOrthopedic ? 'معاينة' : 'فحص عيون'),
                    style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 11,
                        color: AppColors.textSecondary),
                  ),
                  trailing: Text(
                    e.examinationDate.length >= 10
                        ? e.examinationDate.substring(0, 10)
                        : e.examinationDate,
                    style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 11,
                        color: AppColors.textLight),
                  ),
                );
              },
            );
            }),
        ],
      ),
    );
  }
}
