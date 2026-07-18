import 'project_profile.dart';
import 'publish_record.dart';

class AppData {
  const AppData({
    required this.projects,
    required this.history,
    this.selectedProjectId,
  });

  final List<ProjectProfile> projects;
  final List<PublishRecord> history;
  final String? selectedProjectId;

  AppData copyWith({
    List<ProjectProfile>? projects,
    List<PublishRecord>? history,
    String? selectedProjectId,
    bool clearSelectedProject = false,
  }) {
    return AppData(
      projects: projects ?? this.projects,
      history: history ?? this.history,
      selectedProjectId:
          clearSelectedProject ? null : selectedProjectId ?? this.selectedProjectId,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'schemaVersion': 1,
        'selectedProjectId': selectedProjectId,
        'projects': projects.map((project) => project.toJson()).toList(),
        'history': history.map((record) => record.toJson()).toList(),
      };

  factory AppData.fromJson(Map<String, Object?> json) {
    final projectsValue = json['projects'];
    final historyValue = json['history'];

    return AppData(
      projects: projectsValue is List
          ? projectsValue
              .whereType<Map>()
              .map((item) => ProjectProfile.fromJson(
                    item.cast<String, Object?>(),
                  ))
              .toList()
          : <ProjectProfile>[],
      history: historyValue is List
          ? historyValue
              .whereType<Map>()
              .map((item) => PublishRecord.fromJson(
                    item.cast<String, Object?>(),
                  ))
              .toList()
          : <PublishRecord>[],
      selectedProjectId: json['selectedProjectId'] as String?,
    );
  }
}
