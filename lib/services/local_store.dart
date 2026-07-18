import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../models/app_data.dart';
import '../models/project_profile.dart';
import '../models/publish_record.dart';

class LocalStore {
  static const _fileName = 'app_data.json';

  Future<Directory> get appDirectory async {
    final base = await getApplicationSupportDirectory();
    final directory = Directory(p.join(base.path, 'MailletPlayPublisher'));
    if (!directory.existsSync()) {
      await directory.create(recursive: true);
    }
    return directory;
  }

  Future<File> get _dataFile async {
    final directory = await appDirectory;
    return File(p.join(directory.path, _fileName));
  }

  Future<AppData> load() async {
    final file = await _dataFile;
    if (!file.existsSync()) {
      return _defaultData();
    }

    try {
      final raw = await file.readAsString();
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return _defaultData();
      return AppData.fromJson(decoded.cast<String, Object?>());
    } on FormatException {
      final backup = File('${file.path}.corrupt-${DateTime.now().millisecondsSinceEpoch}');
      await file.copy(backup.path);
      return _defaultData();
    }
  }

  Future<void> save(AppData data) async {
    final file = await _dataFile;
    final temporary = File('${file.path}.tmp');
    final encoder = const JsonEncoder.withIndent('  ');
    await temporary.writeAsString(encoder.convert(data.toJson()), flush: true);
    if (file.existsSync()) await file.delete();
    await temporary.rename(file.path);
  }

  AppData _defaultData() {
    const correlativas = ProjectProfile(
      id: 'correlativas-historia',
      name: 'Correlativas',
      projectPath: r'C:\Users\alanm\Desktop\StudioProjects\Correlativas',
      packageName: 'ar.maillet.correlativas_historia',
      noTreeShakeIcons: true,
      defaultReleaseNotes: 'Actualización automática.',
    );

    return const AppData(
      projects: <ProjectProfile>[correlativas],
      history: <PublishRecord>[],
      selectedProjectId: 'correlativas-historia',
    );
  }
}
