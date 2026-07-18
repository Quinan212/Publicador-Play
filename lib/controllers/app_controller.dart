import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import '../core/formatters.dart';
import '../models/app_data.dart';
import '../models/project_profile.dart';
import '../models/publish_record.dart';
import '../services/credential_service.dart';
import '../services/flutter_detector.dart';
import '../services/google_play_api.dart';
import '../services/local_store.dart';
import '../services/publisher_service.dart';

class AppController extends ChangeNotifier {
  AppController({
    required LocalStore localStore,
    required CredentialService credentialService,
    required PublisherService publisherService,
    FlutterDetector? flutterDetector,
  })  : _localStore = localStore,
        _credentialService = credentialService,
        _publisherService = publisherService,
        _flutterDetector = flutterDetector ?? FlutterDetector();

  final LocalStore _localStore;
  final CredentialService _credentialService;
  final PublisherService _publisherService;
  final FlutterDetector _flutterDetector;

  AppData _data = const AppData(projects: <ProjectProfile>[], history: <PublishRecord>[]);
  ServiceAccountInfo? _credentialInfo;
  bool _initialized = false;
  bool _busy = false;
  bool _cancelRequested = false;
  String? _lastError;
  int? _inspectedNextVersionCode;
  String? _flutterExecutable;
  bool _flutterCheckDone = false;
  final List<String> _logs = <String>[];

  bool get initialized => _initialized;
  bool get busy => _busy;
  bool get hasCredential => _credentialInfo != null;
  ServiceAccountInfo? get credentialInfo => _credentialInfo;
  String? get lastError => _lastError;
  int? get inspectedNextVersionCode => _inspectedNextVersionCode;
  List<ProjectProfile> get projects => List.unmodifiable(_data.projects);
  List<PublishRecord> get history => List.unmodifiable(_data.history);
  List<String> get logs => List.unmodifiable(_logs);

  /// Ruta del ejecutable de Flutter detectado automáticamente, o null si no se encontró.
  String? get flutterExecutable => _flutterExecutable;

  /// true si se encontró Flutter en el sistema, false si no, null si no se verificó aún.
  bool get hasFlutter => _flutterCheckDone && _flutterExecutable != null;

  /// true mientras se está verificando la disponibilidad de Flutter.
  bool get flutterCheckDone => _flutterCheckDone;

  ProjectProfile? get selectedProject {
    final id = _data.selectedProjectId;
    if (id == null) return _data.projects.firstOrNull;
    for (final project in _data.projects) {
      if (project.id == id) return project;
    }
    return _data.projects.firstOrNull;
  }

  Future<void> initialize() async {
    _data = await _localStore.load();
    _credentialInfo = await _credentialService.readInfo();
    // Detectar Flutter (es rápido: solo verifica PATH y archivos)
    await detectFlutter();
    if (_data.projects.isNotEmpty && selectedProject == null) {
      _data = _data.copyWith(selectedProjectId: _data.projects.first.id);
      await _localStore.save(_data);
    }
    _initialized = true;
    notifyListeners();
  }

  Future<void> selectProject(String id) async {
    if (_busy) return;
    _data = _data.copyWith(selectedProjectId: id);
    _inspectedNextVersionCode = null;
    _lastError = null;
    await _localStore.save(_data);
    notifyListeners();
  }

  Future<void> saveProject(ProjectProfile project) async {
    final projects = <ProjectProfile>[..._data.projects];
    final index = projects.indexWhere((item) => item.id == project.id);
    if (index >= 0) {
      projects[index] = project;
    } else {
      projects.add(project);
    }
    _data = _data.copyWith(
      projects: projects,
      selectedProjectId: project.id,
    );
    _inspectedNextVersionCode = null;
    await _localStore.save(_data);
    notifyListeners();
  }

  Future<void> deleteProject(String id) async {
    if (_busy) return;
    final projects = _data.projects.where((item) => item.id != id).toList();
    final nextSelected = projects.isEmpty ? null : projects.first.id;
    _data = _data.copyWith(
      projects: projects,
      selectedProjectId: nextSelected,
      clearSelectedProject: projects.isEmpty,
    );
    _inspectedNextVersionCode = null;
    await _localStore.save(_data);
    notifyListeners();
  }

  Future<ServiceAccountInfo?> importCredential() async {
    try {
      final info = await _credentialService.importFromPicker();
      if (info != null) {
        _credentialInfo = info;
        _lastError = null;
        _appendLog('Credencial importada: ${info.clientEmail}');
        notifyListeners();
      }
      return info;
    } catch (error) {
      _setError(error);
      return null;
    }
  }

  Future<void> removeCredential() async {
    if (_busy) return;
    await _credentialService.deleteCredential();
    _credentialInfo = null;
    _appendLog('Credencial eliminada del almacenamiento seguro.');
    notifyListeners();
  }

  Future<void> inspectNextVersion() async {
    final project = _requireProject();
    await _runTask(() async {
      _inspectedNextVersionCode = await _publisherService.inspectNextVersionCode(
        project,
        onLog: _appendLog,
      );
    });
  }

  Future<void> testEnvironment() async {
    final project = _requireProject();
    await _runTask(() => _publisherService.testEnvironment(
          project,
          onLog: _appendLog,
        ));
  }

  Future<void> buildOnly() async {
    final project = _requireProject();
    final startedAt = DateTime.now();
    BuildArtifact? artifact;
    await _runTask(
      () async {
        artifact = await _publisherService.build(project, onLog: _appendLog);
        _appendLog('COMPILACION_OK versionCode=${artifact!.versionCode}');
      },
      onFinally: (error) async {
        await _addHistory(
          PublishRecord(
            id: '${DateTime.now().microsecondsSinceEpoch}',
            projectId: project.id,
            projectName: project.name,
            packageName: project.packageName,
            startedAt: startedAt,
            finishedAt: DateTime.now(),
            versionCode: artifact?.versionCode ?? 0,
            track: project.track,
            outcome: error == null
                ? PublishOutcome.buildOnly
                : (_cancelRequested ? PublishOutcome.cancelled : PublishOutcome.failed),
            message: error?.toString() ?? 'AAB compilado sin publicar.',
            aabPath: artifact?.aab.path ?? '',
          ),
        );
      },
    );
  }

  Future<void> buildAndPublish(String releaseNotes) async {
    final project = _requireProject();
    final startedAt = DateTime.now();
    BuildArtifact? artifact;
    PublishApiResult? result;

    await _runTask(
      () async {
        artifact = await _publisherService.build(project, onLog: _appendLog);
        result = await _publisherService.publishArtifact(
          project,
          artifact!.aab,
          releaseNotes: releaseNotes,
          onLog: _appendLog,
        );
        _appendLog(
          'PUBLICACION_OK paquete=${project.packageName} canal=${result!.track} '
          'estado=${result!.status} versionCode=${result!.versionCode}',
        );
      },
      onFinally: (error) async {
        await _addHistory(
          PublishRecord(
            id: '${DateTime.now().microsecondsSinceEpoch}',
            projectId: project.id,
            projectName: project.name,
            packageName: project.packageName,
            startedAt: startedAt,
            finishedAt: DateTime.now(),
            versionCode: result?.versionCode ?? artifact?.versionCode ?? 0,
            track: project.track,
            outcome: error == null
                ? PublishOutcome.success
                : (_cancelRequested ? PublishOutcome.cancelled : PublishOutcome.failed),
            message: error?.toString() ?? 'Publicación confirmada.',
            aabPath: artifact?.aab.path ?? '',
          ),
        );
      },
    );
  }

  Future<void> publishExisting(String releaseNotes) async {
    final project = _requireProject();
    final startedAt = DateTime.now();
    PublishApiResult? result;
    final aabPath = p.normalize(p.join(project.projectPath, project.aabRelativePath));

    await _runTask(
      () async {
        result = await _publisherService.publishExisting(
          project,
          releaseNotes: releaseNotes,
          onLog: _appendLog,
        );
        _appendLog(
          'PUBLICACION_OK paquete=${project.packageName} canal=${result!.track} '
          'estado=${result!.status} versionCode=${result!.versionCode}',
        );
      },
      onFinally: (error) async {
        await _addHistory(
          PublishRecord(
            id: '${DateTime.now().microsecondsSinceEpoch}',
            projectId: project.id,
            projectName: project.name,
            packageName: project.packageName,
            startedAt: startedAt,
            finishedAt: DateTime.now(),
            versionCode: result?.versionCode ?? 0,
            track: project.track,
            outcome: error == null
                ? PublishOutcome.success
                : (_cancelRequested ? PublishOutcome.cancelled : PublishOutcome.failed),
            message: error?.toString() ?? 'AAB existente publicado.',
            aabPath: aabPath,
          ),
        );
      },
    );
  }

  Future<void> cancelCurrentOperation() async {
    if (!_busy) return;
    _cancelRequested = true;
    _appendLog('Cancelación solicitada...');
    await _publisherService.cancel();
  }

  void clearLogs() {
    if (_busy) return;
    _logs.clear();
    _lastError = null;
    notifyListeners();
  }

  Future<void> openProjectFolder() async {
    final project = _requireSelectedProject();
    await Process.start('explorer.exe', <String>[project.projectPath]);
  }

  Future<void> openAabFolder() async {
    final project = _requireSelectedProject();
    final path = p.normalize(p.join(project.projectPath, project.aabRelativePath));
    final file = File(path);
    if (file.existsSync()) {
      await Process.start('explorer.exe', <String>['/select,${file.path}']);
      return;
    }
    await Process.start('explorer.exe', <String>[file.parent.path]);
  }

  Future<void> openPlayConsole() async {
    _requireSelectedProject();
    const url = 'https://play.google.com/console';
    await Process.start('cmd.exe', <String>['/c', 'start', '', url], runInShell: true);
  }

  Future<void> exportProjects() async {
    final selectedPath = await FilePicker.saveFile(
      dialogTitle: 'Exportar perfiles de proyectos',
      fileName: 'maillet-play-projects.json',
      type: FileType.custom,
      allowedExtensions: const <String>['json'],
    );
    if (selectedPath == null) return;
    final path = selectedPath.toLowerCase().endsWith('.json')
        ? selectedPath
        : '$selectedPath.json';
    final content = const JsonEncoder.withIndent('  ').convert(<String, Object?>{
      'schemaVersion': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'projects': _data.projects.map((item) => item.toJson()).toList(),
    });
    await File(path).writeAsString(content, flush: true);
    _appendLog('Perfiles exportados a $path');
  }

  Future<void> importProjects() async {
    final result = await FilePicker.pickFiles(
      dialogTitle: 'Importar perfiles de proyectos',
      type: FileType.custom,
      allowedExtensions: const <String>['json'],
      allowMultiple: false,
    );
    final path = result?.files.single.path;
    if (path == null) return;

    final decoded = jsonDecode(await File(path).readAsString());
    if (decoded is! Map || decoded['projects'] is! List) {
      throw const FormatException('El archivo no contiene una lista projects válida.');
    }
    final incoming = (decoded['projects'] as List)
        .whereType<Map>()
        .map((item) => ProjectProfile.fromJson(item.cast<String, Object?>()))
        .toList();

    final merged = <String, ProjectProfile>{
      for (final project in _data.projects) project.id: project,
      for (final project in incoming) project.id: project,
    }.values.toList();
    _data = _data.copyWith(
      projects: merged,
      selectedProjectId: incoming.isEmpty ? _data.selectedProjectId : incoming.first.id,
    );
    await _localStore.save(_data);
    _appendLog('Se importaron ${incoming.length} perfiles.');
    notifyListeners();
  }

  ProjectProfile _requireSelectedProject() {
    final project = selectedProject;
    if (project == null) throw StateError('No hay un proyecto seleccionado.');
    return project;
  }

  ProjectProfile _requireProject() {
    final project = _requireSelectedProject();
    if (!hasCredential) {
      throw StateError('Primero importá la credencial de Google Play.');
    }
    return project;
  }

  Future<void> _runTask(
    Future<void> Function() task, {
    Future<void> Function(Object? error)? onFinally,
  }) async {
    if (_busy) throw StateError('Ya hay una operación en curso.');
    _busy = true;
    _cancelRequested = false;
    _lastError = null;
    _logs.clear();
    notifyListeners();

    Object? capturedError;
    try {
      await task();
    } catch (error) {
      capturedError = error;
      _setError(error);
      rethrow;
    } finally {
      try {
        if (onFinally != null) await onFinally(capturedError);
      } finally {
        _busy = false;
        notifyListeners();
      }
    }
  }

  Future<void> _addHistory(PublishRecord record) async {
    final records = <PublishRecord>[record, ..._data.history].take(250).toList();
    _data = _data.copyWith(history: records);
    await _localStore.save(_data);
  }

  void _appendLog(String line) {
    final timestamp = readableTimestamp(DateTime.now()).split(' ').last;
    _logs.add('[$timestamp] $line');
    if (_logs.length > 5000) _logs.removeRange(0, 500);
    notifyListeners();
  }

  void _setError(Object error) {
    _lastError = error.toString();
    _appendLog('ERROR: $error');
  }

  /// Busca Flutter en el sistema y guarda la ruta en [_flutterExecutable].
  /// Se llama automáticamente al iniciar la app.
  Future<void> detectFlutter() async {
    _flutterCheckDone = false;
    try {
      _flutterExecutable = await _flutterDetector.detect();
    } catch (_) {
      _flutterExecutable = null;
    }
    _flutterCheckDone = true;
    notifyListeners();
  }

  /// Fuerza una nueva detección de Flutter (útil después de una instalación).
  Future<void> reDetectFlutter() async {
    _appendLog('Buscando Flutter en el sistema...');
    await detectFlutter();
    if (hasFlutter) {
      _appendLog('Flutter encontrado: $_flutterExecutable');
    } else {
      _appendLog('Flutter no encontrado. Verificá que esté instalado.');
    }
  }
}

extension _FirstOrNull<T> on List<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
