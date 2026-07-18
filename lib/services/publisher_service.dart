import 'dart:io';

import 'package:path/path.dart' as p;

import '../core/formatters.dart';
import '../models/project_profile.dart';
import 'google_play_api.dart';
import 'process_runner.dart';
import 'project_validator.dart';
import 'version_service.dart';

class BuildArtifact {
  const BuildArtifact({
    required this.aab,
    required this.versionCode,
    required this.versionName,
  });

  final File aab;
  final int versionCode;
  final String versionName;
}

class PublisherService {
  PublisherService({
    required GooglePlayApi googlePlayApi,
    required ProcessRunner processRunner,
    required VersionService versionService,
    required ProjectValidator projectValidator,
  })  : _googlePlayApi = googlePlayApi,
        _processRunner = processRunner,
        _versionService = versionService,
        _projectValidator = projectValidator;

  final GooglePlayApi _googlePlayApi;
  final ProcessRunner _processRunner;
  final VersionService _versionService;
  final ProjectValidator _projectValidator;

  Future<int> inspectNextVersionCode(
    ProjectProfile project, {
    required void Function(String line) onLog,
  }) async {
    await _projectValidator.validate(project);
    final local = await _versionService.read(project.projectPath);
    onLog('Consultando el versionCode más alto en Google Play...');
    final remote = await _googlePlayApi.getMaxVersionCode(project.packageName);
    final next = _versionService.chooseNextBuildNumber(
      localBuildNumber: local.buildNumber,
      remoteMaxBuildNumber: remote,
    );
    onLog('Google Play: $remote | Local: ${local.buildNumber} | Próximo: $next');
    return next;
  }

  Future<void> testEnvironment(
    ProjectProfile project, {
    required void Function(String line) onLog,
  }) async {
    await _projectValidator.validate(project);
    onLog('Probando Flutter...');
    final flutterResult = await _processRunner.run(
      executable: project.flutterExecutable,
      arguments: const <String>['--version'],
      workingDirectory: project.projectPath,
      onLine: onLog,
    );
    if (flutterResult.exitCode != 0) {
      throw StateError('Flutter devolvió código ${flutterResult.exitCode}.');
    }
    onLog('Probando acceso a Google Play para ${project.packageName}...');
    await _googlePlayApi.testAccess(project.packageName);
    onLog('Entorno y acceso verificados.');
  }

  Future<BuildArtifact> build(
    ProjectProfile project, {
    required void Function(String line) onLog,
  }) async {
    await _projectValidator.validate(project);
    final current = await _versionService.read(project.projectPath);

    onLog('Consultando versiones remotas...');
    final remoteMax = await _googlePlayApi.getMaxVersionCode(project.packageName);
    final nextBuild = _versionService.chooseNextBuildNumber(
      localBuildNumber: current.buildNumber,
      remoteMaxBuildNumber: remoteMax,
    );
    onLog(
      'MAX_API_VERSION_CODE=$remoteMax | LOCAL_VERSION_CODE=${current.buildNumber} '
      '| NEXT_VERSION_CODE=$nextBuild',
    );

    onLog('Ejecutando flutter pub get...');
    final pubGet = await _processRunner.run(
      executable: project.flutterExecutable,
      arguments: const <String>['pub', 'get'],
      workingDirectory: project.projectPath,
      onLine: onLog,
    );
    if (pubGet.exitCode != 0) {
      throw StateError('flutter pub get falló con código ${pubGet.exitCode}.');
    }

    final arguments = <String>[
      'build',
      'appbundle',
      '--release',
      '--build-number=$nextBuild',
      if (project.noTreeShakeIcons) '--no-tree-shake-icons',
      if (project.flavor.trim().isNotEmpty) ...<String>[
        '--flavor',
        project.flavor.trim(),
      ],
      for (final define in project.dartDefines)
        if (define.trim().isNotEmpty) '--dart-define=${define.trim()}',
      ...project.extraBuildArgs.where((argument) => argument.trim().isNotEmpty),
    ];

    onLog('Compilando: ${project.flutterExecutable} ${arguments.join(' ')}');
    final build = await _processRunner.run(
      executable: project.flutterExecutable,
      arguments: arguments,
      workingDirectory: project.projectPath,
      onLine: onLog,
    );
    if (build.exitCode != 0) {
      throw StateError('La compilación falló con código ${build.exitCode}.');
    }

    final aab = File(p.normalize(p.join(project.projectPath, project.aabRelativePath)));
    if (!aab.existsSync()) {
      throw StateError('Flutter terminó, pero no se encontró el AAB en ${aab.path}.');
    }

    if (project.updatePubspecAfterBuild) {
      await _versionService.updateBuildNumber(project.projectPath, nextBuild);
      onLog('pubspec.yaml actualizado a ${current.name}+$nextBuild.');
    }
    onLog('AAB listo: ${aab.path} (${formatBytes(aab.lengthSync())}).');

    return BuildArtifact(
      aab: aab,
      versionCode: nextBuild,
      versionName: current.name,
    );
  }

  Future<PublishApiResult> publishArtifact(
    ProjectProfile project,
    File aab, {
    required String releaseNotes,
    required void Function(String line) onLog,
  }) async {
    onLog('Enviando a ${project.track} mediante Google Play Developer API...');
    return _googlePlayApi.publish(
      packageName: project.packageName,
      aab: aab,
      track: project.track,
      status: project.releaseStatus,
      releaseName: 'Automatica ${compactTimestamp(DateTime.now())}',
      releaseLanguage: project.releaseLanguage,
      releaseNotes: releaseNotes,
      onProgress: onLog,
    );
  }

  Future<PublishApiResult> publishExisting(
    ProjectProfile project, {
    required String releaseNotes,
    required void Function(String line) onLog,
  }) async {
    await _projectValidator.validate(project);
    final aab = File(p.normalize(p.join(project.projectPath, project.aabRelativePath)));
    if (!aab.existsSync()) {
      throw StateError('No existe un AAB para reenviar en ${aab.path}.');
    }
    return publishArtifact(
      project,
      aab,
      releaseNotes: releaseNotes,
      onLog: onLog,
    );
  }

  Future<void> cancel() => _processRunner.cancel();
}
