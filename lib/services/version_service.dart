import 'dart:io';

import 'package:path/path.dart' as p;

import '../models/project_version.dart';

class VersionService {
  static final RegExp _versionPattern = RegExp(
    r'^\s*version\s*:\s*([^\s+#]+)(?:\+(\d+))?\s*(?:#.*)?$',
    multiLine: true,
  );

  Future<ProjectVersion> read(String projectPath) async {
    final file = File(p.join(projectPath, 'pubspec.yaml'));
    if (!file.existsSync()) {
      throw StateError('No existe pubspec.yaml en $projectPath');
    }
    final content = await file.readAsString();
    final match = _versionPattern.firstMatch(content);
    if (match == null) {
      throw const FormatException(
        'pubspec.yaml no contiene una línea version: x.y.z+build.',
      );
    }
    return ProjectVersion(
      name: match.group(1)!,
      buildNumber: int.tryParse(match.group(2) ?? '') ?? 0,
    );
  }

  Future<void> updateBuildNumber(String projectPath, int buildNumber) async {
    final file = File(p.join(projectPath, 'pubspec.yaml'));
    final content = await file.readAsString();
    final match = _versionPattern.firstMatch(content);
    if (match == null) {
      throw const FormatException('No se pudo actualizar la versión del pubspec.yaml.');
    }
    final replacement = 'version: ${match.group(1)}+$buildNumber';
    final updated = content.replaceRange(match.start, match.end, replacement);
    await file.writeAsString(updated, flush: true);
  }

  int chooseNextBuildNumber({
    required int localBuildNumber,
    required int remoteMaxBuildNumber,
  }) {
    if (localBuildNumber > remoteMaxBuildNumber) {
      return localBuildNumber;
    }
    return remoteMaxBuildNumber + 1;
  }
}
