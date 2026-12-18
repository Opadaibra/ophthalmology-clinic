import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_config.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/examination_model.dart';
import '../../data/models/patient_model.dart';
import '../../data/models/prescription_model.dart';
import '../../data/repositories/examination_repository.dart';
import '../../data/repositories/doctor_repository.dart';
import '../../data/repositories/prescription_repository.dart';
import '../../core/utils/pdf_generator.dart';
import 'add_edit_patient_screen.dart';
import '../examinations/new_examination_screen.dart';
import '../examinations/examination_details_screen.dart';

class PatientDetailsScreen extends StatefulWidget {
  final PatientModel patient;
  PatientDetailsScreen({super.key, required this.patient});

  @override
  State<PatientDetailsScreen> createState() => _PatientDetailsScreenState();
}

class _PatientDetailsScreenState extends State<PatientDetailsScreen> {
  List<PatientMedicine> _medicines = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ExaminationRepository>().loadForPatient(widget.patient.id!);
      _loadMedicines();
    });
  }

  Future<void> _loadMedicines() async {
    final id = widget.patient.id;
    if (id == null) return;
    final items =
        await context.read<PrescriptionRepository>().historyForPatient(id);
    if (!mounted) return;
    setState(() => _medicines = items);
  }

  @override
  Widget build(BuildContext context) {
    final examRepo = context.watch<ExaminationRepository>();
    final p = widget.patient;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(p.fullName, style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700)),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          TextButton.icon(
            onPressed: () async {
              final docRepo = context.read<DoctorRepository>();
              await docRepo.loadDoctor();
              await PdfGenerator.printPatientDetails(p, docRepo.doctor);
            },
            icon: Icon(Icons.print_outlined, color: Colors.white, size: 16),
            label: Text('طباعة', style: TextStyle(fontFamily: 'Cairo', color: Colors.white, fontSize: 13)),
          ),
          TextButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => NewExaminationScreen(patient: p)),
            ).then((_) {
              context.read<ExaminationRepository>().loadForPatient(p.id!);
              _loadMedicines();
            }),
            icon: Icon(Icons.add_circle_outline, color: Colors.white, size: 16),
            label: Text(AppConfig.newVisitLabel, style: TextStyle(fontFamily: 'Cairo', color: Colors.white, fontSize: 13)),
          ),
          TextButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => AddEditPatientScreen(patient: p)),
            ),
            icon: Icon(Icons.edit_outlined, color: Colors.white, size: 16),
            label: Text('تعديل', style: TextStyle(fontFamily: 'Cairo', color: Colors.white, fontSize: 13)),
          ),
          SizedBox(width: 8),
        ],
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // معلومات المريض
          SizedBox(
            width: 320,
            child: SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  _patientCard(p),
                  SizedBox(height: 12),
                  _medicalCard(p),
                  SizedBox(height: 12),
                  _medicinesCard(),
                ],
              ),
            ),
          ),
          // الفحوصات
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  color: Colors.white,
                  padding: EdgeInsets.fromLTRB(20, 16, 20, 16),
                  child: Row(
                    children: [
                      Icon(Icons.medical_services_outlined, color: AppColors.primary, size: 20),
                      SizedBox(width: 8),
                      Text(
                        AppConfig.visitsLogLabel,
                        style: TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                      Spacer(),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primaryVeryLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${examRepo.examinations.length} ${AppConfig.isEye ? 'فحص' : 'معاينة'}',
                          style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: examRepo.isLoading
                      ? Center(child: CircularProgressIndicator())
                      : examRepo.examinations.isEmpty
                          ? _buildNoExams(p)
                          : ListView.separated(
                              padding: EdgeInsets.all(16),
                              itemCount: examRepo.examinations.length,
                              separatorBuilder: (_, __) => SizedBox(height: 8),
                              itemBuilder: (_, i) => _examCard(examRepo.examinations[i], p),
                            ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _patientCard(PatientModel p) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: AppColors.primaryVeryLight,
            child: Text(
              p.fullName.isNotEmpty ? p.fullName[0] : '؟',
              style: TextStyle(fontFamily: 'Cairo', fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.primary),
            ),
          ),
          SizedBox(height: 12),
          Text(p.fullName, style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700)),

          SizedBox(height: 12),
          Divider(),
          SizedBox(height: 8),
          if (!AppConfig.isEye && p.birthDate != null)
            _infoRow(
              Icons.calendar_today_outlined,
              'المواليد',
              AppDateUtils.formatDate(AppDateUtils.parseIso(p.birthDate)),
            ),
          _infoRow(
            Icons.cake_outlined,
            'العمر',
            AppConfig.isGynecology
                ? (p.resolvedAgeDisplay.isEmpty ? '-' : p.resolvedAgeDisplay)
                : p.ageDisplay,
          ),
          if (!AppConfig.isGynecology)
            _infoRow(Icons.person_outline, 'الجنس', p.gender),
          if (AppConfig.isGynecology && p.maritalStatus?.isNotEmpty == true)
            _infoRow(Icons.favorite_outline, 'الوضع العائلي', p.maritalStatus!),
          if (AppConfig.isEye)
            _infoRow(Icons.location_city_outlined, 'العيادة',
                AppConfig.clinicLabel(p.clinicBranch)),
          if (AppConfig.isEye && p.occupation?.isNotEmpty == true)
            _infoRow(Icons.work_outline, 'المهنة', p.occupation!),
          if (p.phone?.isNotEmpty == true)
            _infoRow(Icons.phone, AppConfig.isEye ? 'الجوال' : 'الهاتف', p.phone!),
          if (AppConfig.isEye && p.alternatePhone?.isNotEmpty == true)
            _infoRow(Icons.phone_outlined, 'رقم بديل', p.alternatePhone!),
          if (AppConfig.isEye && p.email?.isNotEmpty == true)
            _infoRow(Icons.email_outlined, 'البريد', p.email!),
          if (AppConfig.isEye && p.address?.isNotEmpty == true)
            _infoRow(Icons.location_on_outlined, 'العنوان', p.address!),
        ],
      ),
    );
  }

  Widget _medicalCard(PatientModel p) {
    final hasData = AppConfig.isEye
        ? ((p.chronicDiseases?.isNotEmpty == true) ||
            (p.drugAllergies?.isNotEmpty == true) ||
            (p.surgicalHistory?.isNotEmpty == true) ||
            (p.familyHistory?.isNotEmpty == true))
        : ((p.chronicDiseases?.isNotEmpty == true) ||
            (p.surgicalHistory?.isNotEmpty == true) ||
            (p.notes?.isNotEmpty == true));
    if (!hasData) return SizedBox.shrink();
    return Container(
      padding: EdgeInsets.all(16),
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
              Icon(Icons.medical_information_outlined, color: AppColors.primary, size: 18),
              SizedBox(width: 8),
              Text(AppConfig.isEye ? 'التاريخ الطبي' : 'السوابق والملاحظات', style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700)),
            ],
          ),
          SizedBox(height: 12),
          if (p.chronicDiseases?.isNotEmpty == true)
            _medicalSection(
              AppConfig.isEye ? 'الأمراض المزمنة' : 'سوابق مرضية',
              p.chronicDiseases!,
              AppColors.danger,
            ),
          if (AppConfig.isEye && p.drugAllergies?.isNotEmpty == true)
            _medicalSection('الحساسية الدوائية', p.drugAllergies!, AppColors.warning),
          if (p.surgicalHistory?.isNotEmpty == true)
            _medicalSection('السوابق الجراحية', p.surgicalHistory!, AppColors.info),
          if (AppConfig.isEye && p.familyHistory?.isNotEmpty == true)
            _medicalSection('التاريخ العائلي', p.familyHistory!, AppColors.textSecondary),
          if (!AppConfig.isEye && p.notes?.isNotEmpty == true)
            _medicalSection('ملاحظات', p.notes!, AppColors.textSecondary),
        ],
      ),
    );
  }

  Widget _medicalSection(String label, String value, Color color) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600, color: color)),
          SizedBox(height: 4),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.05),
              borderRadius: BorderRadius.circular(6),
              border: Border(right: BorderSide(color: color, width: 3)),
            ),
            child: Text(value, style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
          ),
        ],
      ),
    );
  }

  Widget _medicinesCard() {
    final grouped = <String, List<PatientMedicine>>{};
    for (final item in _medicines) {
      grouped.putIfAbsent(item.day, () => []).add(item);
    }
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16),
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
              Icon(Icons.medication_outlined, color: AppColors.primary, size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'الأدوية التي أخذها',
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ),
              if (_medicines.isNotEmpty)
                Text(
                  '${_medicines.length}',
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w700),
                ),
            ],
          ),
          SizedBox(height: 12),
          if (_medicines.isEmpty)
            Text(
              'لا توجد أدوية مسجلة',
              style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: AppColors.textSecondary),
            )
          else
            ...grouped.entries.map((entry) {
              return Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.key,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                    SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: entry.value.map((drug) {
                        final category = drug.category?.trim();
                        final label = (category == null || category.isEmpty)
                            ? drug.name
                            : '${drug.name} · $category';
                        return Container(
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primaryVeryLight,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            label,
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppColors.textSecondary),
          SizedBox(width: 8),
          Text('$label: ', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AppColors.textSecondary)),
          Expanded(
            child: Text(value, style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _examCard(ExaminationModel e, PatientModel p) {
    return GestureDetector(
      onTap: () {
        if (!AppConfig.isEye) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  ExaminationDetailsScreen(examination: e, patient: p),
            ),
          );
          return;
        }
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                NewExaminationScreen(patient: p, existingExam: e),
          ),
        ).then((_) {
          if (!mounted) return;
          context.read<ExaminationRepository>().loadForPatient(p.id!);
          _loadMedicines();
        });
      },
      child: Container(
        padding: EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.borderLight),
          boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 3, offset: Offset(0, 1))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primaryVeryLight,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    e.examinationDate.length >= 10 ? e.examinationDate.substring(0, 10) : e.examinationDate,
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary),
                  ),
                ),
                SizedBox(width: 8),
                if (e.diagnosisType?.isNotEmpty == true)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.successLight,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(e.diagnosisType!, style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AppColors.success)),
                  ),
                Spacer(),
                Icon(Icons.arrow_forward_ios, size: 12, color: AppColors.textLight),
              ],
            ),
            if (e.chiefComplaint?.isNotEmpty == true) ...[
              SizedBox(height: 8),
              Text(e.chiefComplaint!, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600)),
            ],
            if (AppConfig.isOrthopedic && e.visitSummary?.isNotEmpty == true) ...[
              SizedBox(height: 4),
              Text('سريري: ${e.visitSummary!}', maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AppColors.textSecondary)),
            ],
            if (AppConfig.isOrthopedic && e.radiologyExam?.isNotEmpty == true) ...[
              SizedBox(height: 4),
              Text('شعاعي: ${e.radiologyExam!}', maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AppColors.textSecondary)),
            ],
            if (AppConfig.isOrthopedic && e.labExam?.isNotEmpty == true) ...[
              SizedBox(height: 4),
              Text('مخبري: ${e.labExam!}', maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AppColors.textSecondary)),
            ],
            if (AppConfig.isEye && e.diagnosisCode?.isNotEmpty == true) ...[
              SizedBox(height: 4),
              Text('التشخيص: ${e.diagnosisCode}', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AppColors.textSecondary)),
            ],
            if (AppConfig.isGynecology &&
                (e.vaginalDeliveries != null || e.cesareanDeliveries != null)) ...[
              SizedBox(height: 4),
              Text('الولادات: ${e.deliveryCount}', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AppColors.textSecondary)),
            ],
            if (AppConfig.isGynecology && e.radiologyExam?.isNotEmpty == true) ...[
              SizedBox(height: 4),
              Text('إيكو: ${e.radiologyExam!}', maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AppColors.textSecondary)),
            ],
            if (!AppConfig.isEye && e.treatment?.isNotEmpty == true) ...[
              SizedBox(height: 4),
              Text('${AppConfig.isGynecology ? 'الخطة' : 'العلاج'}: ${e.treatment}', maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AppColors.textSecondary)),
            ],
            if (AppConfig.isEye) ...[
              SizedBox(height: 8),
              Row(
                children: [
                  if (e.odUcvaFar?.isNotEmpty == true)
                    _eyeChip('OD', e.odUcvaFar!, AppColors.odColor),
                  SizedBox(width: 6),
                  if (e.osUcvaFar?.isNotEmpty == true)
                    _eyeChip('OS', e.osUcvaFar!, AppColors.osColor),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _eyeChip(String label, String value, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        '$label: $value',
        style: TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }

  Widget _buildNoExams(PatientModel p) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.medical_services_outlined, size: 64, color: AppColors.textLight),
          SizedBox(height: 16),
          Text(AppConfig.isEye ? 'لا توجد فحوصات سابقة' : 'لا توجد معاينات سابقة', style: TextStyle(fontFamily: 'Cairo', fontSize: 16, color: AppColors.textSecondary)),
          SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => NewExaminationScreen(patient: p)),
            ).then((_) {
              context.read<ExaminationRepository>().loadForPatient(p.id!);
              _loadMedicines();
            }),
            icon: Icon(Icons.add),
            label: Text(AppConfig.isEye ? 'إجراء فحص جديد' : 'إضافة معاينة', style: TextStyle(fontFamily: 'Cairo')),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
          ),
        ],
      ),
    );
  }
}