class AuditLogModel {
  final int? id;
  final String tableName;
  final int recordId;
  final String action;
  final String? oldData;
  final String? newData;
  final String? timestamp;
  final String? userId;

  const AuditLogModel({
    this.id,
    required this.tableName,
    required this.recordId,
    required this.action,
    this.oldData,
    this.newData,
    this.timestamp,
    this.userId,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'table_name': tableName,
      'record_id': recordId,
      'action': action,
      'old_data': oldData,
      'new_data': newData,
      'timestamp': timestamp ?? DateTime.now().toIso8601String(),
      'user_id': userId ?? 'system',
    };
  }

  factory AuditLogModel.fromMap(Map<String, dynamic> map) {
    return AuditLogModel(
      id: map['id'] as int?,
      tableName: map['table_name'] as String? ?? '',
      recordId: map['record_id'] as int? ?? 0,
      action: map['action'] as String? ?? '',
      oldData: map['old_data'] as String?,
      newData: map['new_data'] as String?,
      timestamp: map['timestamp'] as String?,
      userId: map['user_id'] as String?,
    );
  }

  static const String insert = 'INSERT';
  static const String update = 'UPDATE';
  static const String delete = 'DELETE';
}
