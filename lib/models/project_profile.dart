class ProjectProfile {
  const ProjectProfile({
    required this.id,
    required this.name,
    required this.projectPath,
    required this.packageName,
    this.track = 'production',
    this.releaseStatus = 'completed',
    this.releaseLanguage = 'es-419',
    this.flutterExecutable = 'flutter',
    this.flavor = '',
    this.dartDefines = const <String>[],
    this.extraBuildArgs = const <String>[],
    this.aabRelativePath =
        r'build\app\outputs\bundle\release\app-release.aab',
    this.noTreeShakeIcons = false,
    this.updatePubspecAfterBuild = true,
    this.defaultReleaseNotes = 'Actualización automática.',
  });

  final String id;
  final String name;
  final String projectPath;
  final String packageName;
  final String track;
  final String releaseStatus;
  final String releaseLanguage;
  final String flutterExecutable;
  final String flavor;
  final List<String> dartDefines;
  final List<String> extraBuildArgs;
  final String aabRelativePath;
  final bool noTreeShakeIcons;
  final bool updatePubspecAfterBuild;
  final String defaultReleaseNotes;

  ProjectProfile copyWith({
    String? id,
    String? name,
    String? projectPath,
    String? packageName,
    String? track,
    String? releaseStatus,
    String? releaseLanguage,
    String? flutterExecutable,
    String? flavor,
    List<String>? dartDefines,
    List<String>? extraBuildArgs,
    String? aabRelativePath,
    bool? noTreeShakeIcons,
    bool? updatePubspecAfterBuild,
    String? defaultReleaseNotes,
  }) {
    return ProjectProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      projectPath: projectPath ?? this.projectPath,
      packageName: packageName ?? this.packageName,
      track: track ?? this.track,
      releaseStatus: releaseStatus ?? this.releaseStatus,
      releaseLanguage: releaseLanguage ?? this.releaseLanguage,
      flutterExecutable: flutterExecutable ?? this.flutterExecutable,
      flavor: flavor ?? this.flavor,
      dartDefines: dartDefines ?? this.dartDefines,
      extraBuildArgs: extraBuildArgs ?? this.extraBuildArgs,
      aabRelativePath: aabRelativePath ?? this.aabRelativePath,
      noTreeShakeIcons: noTreeShakeIcons ?? this.noTreeShakeIcons,
      updatePubspecAfterBuild:
          updatePubspecAfterBuild ?? this.updatePubspecAfterBuild,
      defaultReleaseNotes: defaultReleaseNotes ?? this.defaultReleaseNotes,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'name': name,
        'projectPath': projectPath,
        'packageName': packageName,
        'track': track,
        'releaseStatus': releaseStatus,
        'releaseLanguage': releaseLanguage,
        'flutterExecutable': flutterExecutable,
        'flavor': flavor,
        'dartDefines': dartDefines,
        'extraBuildArgs': extraBuildArgs,
        'aabRelativePath': aabRelativePath,
        'noTreeShakeIcons': noTreeShakeIcons,
        'updatePubspecAfterBuild': updatePubspecAfterBuild,
        'defaultReleaseNotes': defaultReleaseNotes,
      };

  factory ProjectProfile.fromJson(Map<String, Object?> json) {
    List<String> readList(String key) {
      final value = json[key];
      if (value is! List) return const <String>[];
      return value.whereType<String>().toList(growable: false);
    }

    return ProjectProfile(
      id: json['id'] as String,
      name: json['name'] as String,
      projectPath: json['projectPath'] as String,
      packageName: json['packageName'] as String,
      track: (json['track'] as String?) ?? 'production',
      releaseStatus: (json['releaseStatus'] as String?) ?? 'completed',
      releaseLanguage: (json['releaseLanguage'] as String?) ?? 'es-419',
      flutterExecutable: (json['flutterExecutable'] as String?) ?? 'flutter',
      flavor: (json['flavor'] as String?) ?? '',
      dartDefines: readList('dartDefines'),
      extraBuildArgs: readList('extraBuildArgs'),
      aabRelativePath: (json['aabRelativePath'] as String?) ??
          r'build\app\outputs\bundle\release\app-release.aab',
      noTreeShakeIcons: (json['noTreeShakeIcons'] as bool?) ?? false,
      updatePubspecAfterBuild:
          (json['updatePubspecAfterBuild'] as bool?) ?? true,
      defaultReleaseNotes:
          (json['defaultReleaseNotes'] as String?) ?? 'Actualización automática.',
    );
  }
}
