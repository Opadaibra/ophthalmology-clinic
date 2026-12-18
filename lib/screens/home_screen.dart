import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_config.dart';
import '../core/navigation/app_navigator.dart';
import '../core/services/app_logger.dart';
import '../core/services/session_service.dart';
import '../core/utils/date_utils.dart';
import '../data/models/examination_model.dart';
import '../data/models/patient_model.dart';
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
    AppLogger.log('nav', 'home_screen_opened');
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'تسجيل الخروج',
          style: TextStyle(fontFamily: 'Cairo'),
        ),
        content: const Text(
          'هل تريد تسجيل الخروج؟ لن تُفتح العيادة إلا بعد تسجيل الدخول من جديد.',
          style: TextStyle(fontFamily: 'Cairo'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'تسجيل الخروج',
              style: TextStyle(fontFamily: 'Cairo'),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final session = context.read<SessionService>();
    await session.logout();
    AppNavigator.popToRoot();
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
                AppConfig.isEye
                    ? 'اختر مريضاً لبدء الفحص'
                    : 'اختر مريضاً لبدء المعاينة',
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
          if (AppConfig.isEye)
            const BrandLogo(size: 32)
          else
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.asset(
                AppConfig.logoAsset,
                width: 28,
                height: 28,
                fit: AppConfig.isGynecology ? BoxFit.contain : BoxFit.cover,
              ),
            ),
          SizedBox(width: 10),
          Text(
            AppConfig.isEye
                ? 'د. معاذ إبراهيم'
                : AppConfig.isGynecology
                    ? AppConfig.doctorName
                    : AppConfig.clinicName,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppConfig.isEye ? AppColors.goldLight : Colors.white,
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
          IconButton(
            onPressed: _confirmLogout,
            icon: const Icon(Icons.logout, color: Colors.white70, size: 20),
            tooltip: 'تسجيل الخروج',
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
          if (AppConfig.isEye) ...[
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
          ] else if (AppConfig.isGynecology) ...[
            const SizedBox(height: 18),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                AppConfig.logoAsset,
                width: 72,
                height: 72,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                AppConfig.doctorName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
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
                    color: AppConfig.isEye ? AppColors.gold : Colors.white,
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
                child: _statCard(AppConfig.isEye ? 'الفحوصات' : 'المعاينات', '$examCount',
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
                AppConfig.isEye ? 'آخر الفحوصات' : 'آخر المعاينات',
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
                  AppConfig.isEye ? 'لا توجد فحوصات حتى الآن' : 'لا توجد معاينات حتى الآن',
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
                final resolvedAge = matched?.resolvedAgeDisplay ?? '';
                final ageText = !AppConfig.isEye && resolvedAge.isNotEmpty
                    ? resolvedAge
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
                        (AppConfig.isEye ? 'فحص عيون' : 'معاينة'),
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
