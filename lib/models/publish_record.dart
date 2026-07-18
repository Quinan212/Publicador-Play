enum PublishOutcome { success, failed, cancelled, buildOnly }

class PublishRecord {
  const PublishRecord({
    required this.id,
    required this.projectId,
    required this.projectName,
    required this.packageName,
    required this.startedAt,
    required this.finishedAt,
    required this.versionCode,
    required this.track,
    required this.outcome,
    required this.message,
    required this.aabPath,
  });

  final String id;
  final String projectId;
  final String projectName;
  final String packageName;
  final DateTime startedAt;
  final DateTime finishedAt;
  final int versionCode;
  final String track;
  final PublishOutcome outcome;
  final String message;
  final String aabPath;

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'projectId': projectId,
        'projectName': projectName,
        'packageName': packageName,
        'startedAt': startedAt.toIso8601String(),
        'finishedAt': finishedAt.toIso8601String(),
        'versionCode': versionCode,
        'track': track,
        'outcome': outcome.name,
        'message': message,
        'aabPath': aabPath,
      };

  factory PublishRecord.fromJson(Map<String, Object?> json) {
    final outcomeName = (json['outcome'] as String?) ?? 'failed';
    final outcome = PublishOutcome.values.firstWhere(
      (value) => value.name == outcomeName,
      orElse: () => PublishOutcome.failed,
    );

    return PublishRecord(
      id: json['id'] as String,
      projectId: json['projectId'] as String,
      projectName: json['projectName'] as String,
      packageName: json['packageName'] as String,
      startedAt: DateTime.parse(json['startedAt'] as String),
      finishedAt: DateTime.parse(json['finishedAt'] as String),
      versionCode: (json['versionCode'] as num?)?.toInt() ?? 0,
      track: (json['track'] as String?) ?? 'production',
      outcome: outcome,
      message: (json['message'] as String?) ?? '',
      aabPath: (json['aabPath'] as String?) ?? '',
    );
  }
}
