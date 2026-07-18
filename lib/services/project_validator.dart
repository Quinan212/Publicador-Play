import 'dart:io';

import 'package:path/path.dart' as p;

import '../models/project_profile.dart';

class ProjectValidator {
  Future<void> validate(ProjectProfile project) async {
    final root = Directory(project.projectPath);
    if (!root.existsSync()) {
      throw StateError('La carpeta del proyecto no existe: ${project.projectPath}');
    }

    final pubspec = File(p.join(root.path, 'pubspec.yaml'));
    final android = Directory(p.join(root.path, 'android'));
    if (!pubspec.existsSync() || !android.existsSync()) {
      throw StateError('La ruta seleccionada no parece un proyecto Flutter Android.');
    }

    final gradleCandidates = <File>[
      File(p.join(root.path, 'android', 'app', 'build.gradle.kts')),
      File(p.join(root.path, 'android', 'app', 'build.gradle')),
    ].where((file) => file.existsSync()).toList();

    if (gradleCandidates.isEmpty) {
      throw StateError('No se encontró android/app/build.gradle(.kts).');
    }

    final gradleText = await gradleCandidates.first.readAsString();
    if (!gradleText.contains(project.packageName)) {
      throw StateError(
        'El package configurado (${project.packageName}) no aparece en '
        '${gradleCandidates.first.path}.',
      );
    }
  }
}
