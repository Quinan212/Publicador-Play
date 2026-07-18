import 'dart:convert';
import 'dart:io';

class CommandResult {
  const CommandResult({required this.exitCode});
  final int exitCode;
}

class ProcessRunner {
  Process? _process;
  bool get isRunning => _process != null;

  Future<CommandResult> run({
    required String executable,
    required List<String> arguments,
    required String workingDirectory,
    required void Function(String line) onLine,
  }) async {
    if (_process != null) {
      throw StateError('Ya hay un proceso en ejecución.');
    }

    Process process;
    try {
      process = await Process.start(
        executable,
        arguments,
        workingDirectory: workingDirectory,
        runInShell: Platform.isWindows,
        mode: ProcessStartMode.normal,
      );
    } on ProcessException catch (error) {
      if (error.message.contains('not found') ||
          error.message.contains('cannot find') ||
          error.message.contains('Access denied') ||
          error.message.contains('2')) {
        throw StateError(
          'El ejecutable "$executable" no se encontró.\n'
          'Asegurate de que:\n'
          '  • La ruta esté bien escrita en la configuración del proyecto.\n'
          '  • Flutter esté instalado (https://docs.flutter.dev/get-started/install).\n'
          '  • La variable de entorno PATH incluya flutter\\bin.\n'
          '  Si querés, podés usar "Detectar Flutter" en Editar proyecto.',
        );
      }
      rethrow;
    }
    _process = process;

    final stdoutDone = process.stdout
        .transform(const Utf8Decoder(allowMalformed: true))
        .transform(const LineSplitter())
        .forEach(onLine);
    final stderrDone = process.stderr
        .transform(const Utf8Decoder(allowMalformed: true))
        .transform(const LineSplitter())
        .forEach((line) => onLine('[stderr] $line'));

    try {
      final exitCode = await process.exitCode;
      await Future.wait<void>(<Future<void>>[stdoutDone, stderrDone]);
      return CommandResult(exitCode: exitCode);
    } finally {
      _process = null;
    }
  }

  Future<void> cancel() async {
    final process = _process;
    if (process == null) return;

    if (Platform.isWindows) {
      await Process.run(
        'taskkill',
        <String>['/PID', '${process.pid}', '/T', '/F'],
        runInShell: true,
      );
    } else {
      process.kill(ProcessSignal.sigterm);
    }
    _process = null;
  }
}
