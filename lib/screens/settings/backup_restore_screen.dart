import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/backup_service.dart';
import '../../widgets/custom_button.dart';
import 'package:provider/provider.dart';
import '../../data/repositories/patient_repository.dart';

class BackupRestoreScreen extends StatefulWidget {
  const BackupRestoreScreen({super.key});

  @override
  State<BackupRestoreScreen> createState() => _BackupRestoreScreenState();
}

class _BackupRestoreScreenState extends State<BackupRestoreScreen> {
  final BackupService _backupService = BackupService();
  bool _isLoading = false;

  Future<void> _export() async {
    setState(() => _isLoading = true);
    try {
      final path = await _backupService.exportData();
      if (path != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('تم تصدير البيانات بنجاح: $path',
                  style: const TextStyle(fontFamily: 'Cairo')),
              backgroundColor: AppColors.success),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('خطأ في تصدير البيانات',
                  style: const TextStyle(fontFamily: 'Cairo')),
              backgroundColor: AppColors.danger),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _import() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تحذير استعادة البيانات',
            style: TextStyle(fontFamily: 'Cairo', color: AppColors.danger)),
        content: const Text(
            'استعادة البيانات ستقوم باستبدال وحذف جميع البيانات الحالية في العيادة.\nهل أنت متأكد من الاستمرار؟',
            style: TextStyle(fontFamily: 'Cairo')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('استعادة البيانات',
                style: TextStyle(fontFamily: 'Cairo', color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);
    try {
      final success = await _backupService.importData();
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('تم استعادة البيانات بنجاح',
                  style: TextStyle(fontFamily: 'Cairo')),
              backgroundColor: AppColors.success),
        );
        // Refresh patients list
        context.read<PatientRepository>().loadAllPatients();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('خطأ في استعادة البيانات',
                  style: const TextStyle(fontFamily: 'Cairo')),
              backgroundColor: AppColors.danger),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('النسخ الاحتياطي واستعادة البيانات',
            style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 16,
                fontWeight: FontWeight.w700)),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Container(
          width: 500,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 10,
                  offset: const Offset(0, 4)),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(Icons.backup_outlined, size: 64, color: AppColors.primary),
              const SizedBox(height: 16),
              Text(
                'يمكنك تصدير كافة بيانات العيادة (مرضى، فحوصات، وصفات طبية، الخ) كملف بصيغة JSON، أو استعادة البيانات من ملف محفوظ مسبقاً.',
                style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 14,
                    color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Text(
                'النسخ المحلي (الجهاز)',
                style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              CustomButton(
                text: 'حفظ كملف محلي',
                onPressed: _isLoading ? null : _export,
                icon: Icons.save_alt_outlined,
                isLoading: _isLoading,
                isFullWidth: true,
              ),
              const SizedBox(height: 16),
              CustomButton(
                text: 'استعادة من ملف محلي',
                onPressed: _isLoading ? null : _import,
                icon: Icons.folder_open_outlined,
                type: ButtonType.secondary,
                isOutlined: true,
                isLoading: _isLoading,
                isFullWidth: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
