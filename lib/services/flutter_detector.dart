import 'dart:io';

import 'package:path/path.dart' as p;

class FlutterDetector {
  /// Busca el ejecutable de Flutter en:
  /// 1. PATH (via `where flutter`)
  /// 2. Ubicaciones comunes de instalación
  /// 3. Variables de entorno personalizadas
  ///
  /// Retorna la ruta completa si se encuentra, o null si no.
  Future<String?> detect() async {
    // 1. Buscar en PATH
    final fromPath = await _findInPath();
    if (fromPath != null) return fromPath;

    // 2. Buscar en ubicaciones comunes
    final fromCommon = await _searchCommonLocations();
    if (fromCommon != null) return fromCommon;

    return null;
  }

  /// Verifica si una ruta específica es un ejecutable Flutter válido.
  Future<bool> isValidFlutter(String executablePath) async {
    try {
      final result = await Process.run(
        executablePath,
        ['--version'],
        runInShell: Platform.isWindows,
      );
      return result.exitCode == 0;
    } catch (_) {
      return false;
    }
  }

  /// Busca 'flutter' en el PATH del sistema.
  Future<String?> _findInPath() async {
    try {
      // En Windows `where`, en otros sistemas `which`
      final cmd = Platform.isWindows ? 'where' : 'which';
      final result = await Process.run(cmd, ['flutter'], runInShell: true);
      if (result.exitCode == 0) {
        final lines = (result.stdout as String)
            .trim()
            .split(RegExp(r'[\r\n]+'))
            .where((line) => line.trim().isNotEmpty)
            .toList();
        if (lines.isNotEmpty) {
          final first = lines.first.trim();
          // `where` puede devolver la ruta del .bat o .exe, probamos ambas
          if (await File(first).exists()) return first;
          // A veces `where` devuelve la ruta sin extensión
          for (final ext in ['.bat', '.cmd', '.exe', '.ps1']) {
            final withExt = '$first$ext';
            if (await File(withExt).exists()) return withExt;
          }
        }
      }
    } catch (_) {}
    return null;
  }

  /// Busca en ubicaciones típicas de instalación de Flutter en Windows.
  Future<String?> _searchCommonLocations() async {
    final env = Platform.environment;
    final userProfile = env['USERPROFILE'] ?? '';
    final localAppData = env['LOCALAPPDATA'] ?? (env['USERPROFILE'] != null
        ? p.join(env['USERPROFILE']!, 'AppData', 'Local')
        : '');
    final programFiles = env['PROGRAMFILES'] ?? r'C:\Program Files';
    final programFilesX86 = env['ProgramFiles(x86)'] ?? r'C:\Program Files (x86)';
    final homeDrive = env['HOMEDRIVE'] ?? 'C:';
    final homePath = env['HOMEPATH'] ?? '';

    // Posibles subcarpetas donde puede estar Flutter
    const flutterSubdirs = [
      r'flutter',
      r'flutter\bin',
      r'src\flutter',
      r'src\flutter\bin',
      r'tools\flutter',
      r'tools\flutter\bin',
      r'sdk\flutter',
      r'sdk\flutter\bin',
      r'dev\flutter',
      r'dev\flutter\bin',
      r'snap\flutter\common\flutter\bin', // Linux / WSL
    ];

    // Posibles ejecutables
    const executables = [
      'flutter.bat',
      'flutter',
    ];

    // Recopilar directorios raíz candidatos
    final roots = <String>{};

    // Variables de entorno específicas de Flutter
    final flutterRoot = env['FLUTTER_ROOT'];
    if (flutterRoot != null && flutterRoot.isNotEmpty) {
      roots.add(flutterRoot);
      roots.add(p.join(flutterRoot, 'bin'));
    }

    // Directorios del sistema y usuario
    if (userProfile.isNotEmpty) {
      roots.add(userProfile);
      roots.add(p.join(userProfile, 'AppData', 'Local'));
    }
    if (localAppData.isNotEmpty) roots.add(localAppData);
    if (programFiles.isNotEmpty) roots.add(programFiles);
    if (programFilesX86.isNotEmpty) roots.add(programFilesX86);
    if (homeDrive.isNotEmpty && homePath.isNotEmpty) {
      roots.add(p.join(homeDrive, homePath));
    }
    roots.add(r'C:\');
    roots.add(r'C:\tools');
    roots.add(r'C:\src');
    roots.add(r'C:\dev');

    // Buscar en todas las combinaciones
    for (final root in roots) {
      for (final subdir in flutterSubdirs) {
        for (final executable in executables) {
          try {
            final candidate = p.normalize(p.join(root, subdir, executable));
            if (await File(candidate).exists()) {
              return candidate;
            }
          } catch (_) {}
        }
      }
    }

    return null;
  }
}
