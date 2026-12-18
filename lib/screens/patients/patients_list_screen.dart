import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_config.dart';
import '../../data/models/patient_model.dart';
import '../../data/repositories/examination_repository.dart';
import '../../data/repositories/patient_repository.dart';
import '../examinations/new_examination_screen.dart';
import 'add_edit_patient_screen.dart';
import 'patient_details_screen.dart';

class PatientsListScreen extends StatefulWidget {
  PatientsListScreen({super.key});

  @override
  State<PatientsListScreen> createState() => _PatientsListScreenState();
}

class _PatientsListScreenState extends State<PatientsListScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  List<PatientModel> _displayList = [];
  bool _isSearching = false;
  int _currentPage = 0;
  static int _pageSize = 15;
  String? _branchFilter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    await context.read<PatientRepository>().loadAllPatients(
          limit: _pageSize,
          offset: _currentPage * _pageSize,
          clinicBranch: AppConfig.isEye ? _branchFilter : null,
        );
    if (mounted) {
      setState(() {
        _displayList = context.read<PatientRepository>().patients;
        _isSearching = false;
      });
    }
  }

  Future<void> _search(String query) async {
    if (query.trim().isEmpty) {
      setState(() => _isSearching = false);
      _load();
      return;
    }
    setState(() => _isSearching = true);
    await context.read<PatientRepository>().search(query);
    if (mounted) {
      setState(() {
        final results = context.read<PatientRepository>().searchResults;
        _displayList = (_branchFilter == null || !AppConfig.isEye)
            ? results
            : results.where((p) => p.clinicBranch == _branchFilter).toList();
      });
    }
  }

  Future<void> _editLastExam(PatientModel p) async {
    if (p.id == null) return;
    final exam =
        await context.read<ExaminationRepository>().getLastExamination(p.id!);
    if (!mounted) return;
    if (exam == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppConfig.isEye
                ? 'لا يوجد فحص سابق لهذا المريض'
                : 'لا توجد معاينة سابقة لهذا المريض',
            style: const TextStyle(fontFamily: 'Cairo'),
          ),
        ),
      );
      return;
    }
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NewExaminationScreen(patient: p, existingExam: exam),
      ),
    );
  }

  Future<void> _deletePatient(PatientModel p) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text('تأكيد الحذف', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
        content: Text(
          'هل تريد حذف المريض "${p.fullName}"؟ لن يتم حذف سجلاته.',
          style: TextStyle(fontFamily: 'Cairo', fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('إلغاء', style: TextStyle(fontFamily: 'Cairo')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            child: Text('حذف', style: TextStyle(fontFamily: 'Cairo', color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      await context.read<PatientRepository>().deletePatient(p.id!);
      _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تم حذف المريض', style: TextStyle(fontFamily: 'Cairo'))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<PatientRepository>();
    final total = repo.totalCount;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('إدارة المرضى'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          ElevatedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => AddEditPatientScreen()),
            ).then((_) => _load()),
            icon: Icon(Icons.person_add, size: 16),
            label: Text('إضافة مريض', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primary,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
          SizedBox(width: 16),
        ],
      ),
      body: Column(
        children: [
          // شريط البحث
          Container(
            color: Colors.white,
            padding: EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: _search,
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'البحث بالاسم أو رقم الهوية أو الهاتف...',
                      hintStyle: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: AppColors.textLight),
                      prefixIcon: Icon(Icons.search, color: AppColors.primary),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.clear, size: 18),
                              onPressed: () {
                                _searchCtrl.clear();
                                _search('');
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: AppColors.background,
                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12),
                IconButton(
                  onPressed: _load,
                  icon: Icon(Icons.refresh, color: AppColors.primary),
                  tooltip: 'تحديث',
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.primaryVeryLight,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
          ),
          if (AppConfig.isEye)
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              child: Row(
                children: [
                  _branchChip('الكل', null),
                  const SizedBox(width: 8),
                  for (final branch in AppConfig.clinicBranches) ...[
                    _branchChip(AppConfig.clinicLabel(branch), branch),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          // إحصاء
          Container(
            color: AppColors.primaryVeryLight,
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            child: Row(
              children: [
                Text(
                  _isSearching
                      ? 'نتائج البحث: ${_displayList.length}'
                      : 'إجمالي المرضى: $total',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          // القائمة
          Expanded(
            child: repo.isLoading
                ? Center(child: CircularProgressIndicator())
                : _displayList.isEmpty
                    ? _buildEmpty()
                    : _buildTable(),
          ),
          // ترقيم الصفحات
          if (!_isSearching && total > _pageSize) _buildPagination(total),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, size: 64, color: AppColors.textLight),
          SizedBox(height: 16),
          Text(
            _isSearching ? 'لا توجد نتائج للبحث' : 'لا يوجد مرضى مسجلون',
            style: TextStyle(fontFamily: 'Cairo', fontSize: 16, color: AppColors.textSecondary),
          ),
          SizedBox(height: 12),
          if (!_isSearching)
            ElevatedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AddEditPatientScreen()),
              ).then((_) => _load()),
              icon: Icon(Icons.person_add),
              label: Text('إضافة مريض جديد', style: TextStyle(fontFamily: 'Cairo')),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
            ),
        ],
      ),
    );
  }

  Widget _buildTable() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          // رأس الجدول
          Container(
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
            ),
            child: Row(
              children: [
                _headerCell('#', flex: 1),
                _headerCell('الاسم الكامل', flex: 3),
                _headerCell('الهاتف', flex: 2),
                _headerCell('العمر', flex: 1),
                _headerCell(AppConfig.isGynecology ? 'الوضع' : 'الجنس', flex: 1),
                if (AppConfig.isEye) _headerCell('العيادة', flex: 2),
                _headerCell('إجراءات', flex: 3),
              ],
            ),
          ),
          // بيانات
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(8),
                bottomRight: Radius.circular(8),
              ),
              border: Border.all(color: AppColors.border),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: _displayList.length,
              separatorBuilder: (_, __) => Divider(height: 1, color: AppColors.borderLight),
              itemBuilder: (_, i) {
                final p = _displayList[i];
                final isEven = i % 2 == 0;
                return Container(
                  color: isEven ? Colors.white : Color(0xFFFAFBFC),
                  child: Row(
                    children: [
                      _dataCell('${i + 1 + (_currentPage * _pageSize)}', flex: 1),
                      _dataCell(p.fullName, flex: 3, bold: true),
                      _dataCell(p.phone ?? '-', flex: 2),
                      _dataCell(
                        AppConfig.isGynecology
                            ? (p.resolvedAgeDisplay.isEmpty
                                ? '-'
                                : p.resolvedAgeDisplay)
                            : p.ageDisplay,
                        flex: 1,
                      ),
                      _dataCell(
                        AppConfig.isGynecology
                            ? (p.maritalStatus ?? '-')
                            : p.gender,
                        flex: 1,
                      ),
                      if (AppConfig.isEye) _branchCell(p),
                      Expanded(
                        flex: 3,
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              _actionBtn(
                                Icons.edit_note_outlined,
                                AppConfig.isEye
                                    ? 'تعديل آخر فحص'
                                    : 'تعديل آخر معاينة',
                                AppColors.primary,
                                () => _editLastExam(p),
                              ),
                              SizedBox(width: 4),
                              _actionBtn(Icons.visibility_outlined, 'عرض', AppColors.info, () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => PatientDetailsScreen(patient: p)),
                                ).then((_) => _load());
                              }),
                              SizedBox(width: 4),
                              _actionBtn(Icons.edit_outlined, 'تعديل', AppColors.warning, () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => AddEditPatientScreen(patient: p)),
                                ).then((_) => _load());
                              }),
                              SizedBox(width: 4),
                              _actionBtn(Icons.delete_outline, 'حذف', AppColors.danger, () => _deletePatient(p)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _branchChip(String label, String? value) {
    final selected = _branchFilter == value;
    return InkWell(
      onTap: () {
        setState(() {
          _branchFilter = value;
          _currentPage = 0;
        });
        if (_searchCtrl.text.trim().isEmpty) {
          _load();
        } else {
          _search(_searchCtrl.text);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selected ? AppColors.primary : AppColors.border),
        ),
        child: Text(label,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : AppColors.textPrimary,
            )),
      ),
    );
  }

  Widget _headerCell(String text, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Text(
          text,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _branchCell(PatientModel p) {
    final label = AppConfig.clinicLabel(p.clinicBranch);
    final isDaraa = label == AppConfig.clinicDaraa;
    return Expanded(
      flex: 2,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isDaraa ? const Color(0xFFF8F1DE) : AppColors.primaryVeryLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isDaraa ? const Color(0xFF8A6A32) : AppColors.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _dataCell(String text, {int flex = 1, bool bold = false}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Text(
          text,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 13,
            fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
            color: AppColors.textPrimary,
          ),
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Widget _actionBtn(IconData icon, String tooltip, Color color, VoidCallback onTap) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, size: 14, color: color),
        ),
      ),
    );
  }

  Widget _buildPagination(int total) {
    final pageCount = (total / _pageSize).ceil();
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            onPressed: _currentPage > 0
                ? () {
                    setState(() => _currentPage--);
                    _load();
                  }
                : null,
            icon: Icon(Icons.chevron_right),
          ),
          ...List.generate(pageCount, (i) {
            return GestureDetector(
              onTap: () {
                setState(() => _currentPage = i);
                _load();
              },
              child: Container(
                width: 32,
                height: 32,
                margin: EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: _currentPage == i ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                ),
                alignment: Alignment.center,
                child: Text(
                  '${i + 1}',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _currentPage == i ? Colors.white : AppColors.textSecondary,
                  ),
                ),
              ),
            );
          }),
          IconButton(
            onPressed: _currentPage < pageCount - 1
                ? () {
                    setState(() => _currentPage++);
                    _load();
                  }
                : null,
            icon: Icon(Icons.chevron_left),
          ),
        ],
      ),
    );
  }
}