class ProjectVersion {
  const ProjectVersion({
    required this.name,
    required this.buildNumber,
  });

  final String name;
  final int buildNumber;

  String get full => '$name+$buildNumber';
}
