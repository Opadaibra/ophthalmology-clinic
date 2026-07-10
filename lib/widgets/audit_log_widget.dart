import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../data/models/audit_log_model.dart';

class AuditLogWidget extends StatelessWidget {
  final List<AuditLogModel> logs;

  const AuditLogWidget({super.key, required this.logs});

  Color _actionColor(String action) => switch (action) {
        AuditLogModel.insert => AppColors.success,
        AuditLogModel.update => AppColors.warning,
        AuditLogModel.delete => AppColors.danger,
        _ => AppColors.textSecondary,
      };

  String _actionLabel(String action) => switch (action) {
        AuditLogModel.insert => 'إضافة',
        AuditLogModel.update => 'تعديل',
        AuditLogModel.delete => 'حذف',
        _ => action,
      };

  @override
  Widget build(BuildContext context) {
    if (logs.isEmpty) {
      return const Center(
        child: Text(
          'لا يوجد سجل تدقيق',
          style: TextStyle(fontFamily: 'Cairo', color: AppColors.textLight),
        ),
      );
    }
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: logs.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) {
        final log = logs[i];
        return ListTile(
          dense: true,
          leading: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _actionColor(log.action).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              log.action == AuditLogModel.insert
                  ? Icons.add_circle_outline
                  : log.action == AuditLogModel.update
                      ? Icons.edit_outlined
                      : Icons.delete_outline,
              color: _actionColor(log.action),
              size: 18,
            ),
          ),
          title: Text(
            '${_actionLabel(log.action)} في جدول ${log.tableName} (رقم ${log.recordId})',
            style: const TextStyle(fontFamily: 'Cairo', fontSize: 13),
          ),
          subtitle: Text(
            log.timestamp ?? '',
            style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AppColors.textLight),
          ),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: _actionColor(log.action),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _actionLabel(log.action),
              style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: Colors.white),
            ),
          ),
        );
      },
    );
  }
}
