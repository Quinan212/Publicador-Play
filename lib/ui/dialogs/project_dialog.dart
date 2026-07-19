import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../models/project_profile.dart';
import '../../services/flutter_detector.dart';

class ProjectDialog extends StatefulWidget {
  const ProjectDialog({
    this.initial,
    super.key,
  });

  final ProjectProfile? initial;

  @override
  State<ProjectDialog> createState() => _ProjectDialogState();
}

class _ProjectDialogState extends State<ProjectDialog> {
  final _formKey = GlobalKey<FormState>();
  final _flutterDetector = FlutterDetector();
  late final TextEditingController _name;
  late final TextEditingController _path;
  late final TextEditingController _package;
  late final TextEditingController _track;
  late final TextEditingController _status;
  late final TextEditingController _language;
  late final TextEditingController _flutter;
  late final TextEditingController _flavor;
  late final TextEditingController _defines;
  late final TextEditingController _extraArgs;
  late final TextEditingController _aabPath;
  late final TextEditingController _notes;
  bool _detectingFlutter = false;
  late bool _noTreeShakeIcons;
  late bool _updatePubspec;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _name = TextEditingController(text: initial?.name ?? '');
    _path = TextEditingController(text: initial?.projectPath ?? '');
    _package = TextEditingController(text: initial?.packageName ?? '');
    _track = TextEditingController(text: initial?.track ?? 'production');
    _status = TextEditingController(text: initial?.releaseStatus ?? 'completed');
    _language = TextEditingController(text: initial?.releaseLanguage ?? 'es-419');
    _flutter = TextEditingController(text: initial?.flutterExecutable ?? 'flutter');
    _flavor = TextEditingController(text: initial?.flavor ?? '');
    _defines = TextEditingController(text: initial?.dartDefines.join('\n') ?? '');
    _extraArgs = TextEditingController(text: initial?.extraBuildArgs.join('\n') ?? '');
    _aabPath = TextEditingController(
      text: initial?.aabRelativePath ??
          r'build\app\outputs\bundle\release\app-release.aab',
    );
    _notes = TextEditingController(
      text: initial?.defaultReleaseNotes ?? 'Actualización automática.',
    );
    _noTreeShakeIcons = initial?.noTreeShakeIcons ?? false;
    _updatePubspec = initial?.updatePubspecAfterBuild ?? true;

    // Si el campo Flutter dice 'flutter' (valor por defecto), intentar detectar
    if (_flutter.text == 'flutter' || _flutter.text.isEmpty) {
      _detectFlutter();
    }
  }

  Future<void> _detectFlutter() async {
    setState(() => _detectingFlutter = true);
    try {
      final detected = await _flutterDetector.detect();
      if (detected != null && mounted) {
        _flutter.text = detected;
      }
    } catch (_) {}
    if (mounted) setState(() => _detectingFlutter = false);
  }

  Future<void> _browseFlutter() async {
    final result = await FilePicker.pickFiles(
      dialogTitle: 'Seleccionar flutter.bat o flutter',
      type: FileType.any,
      allowMultiple: false,
    );
    final path = result?.files.single.path;
    if (path != null && mounted) {
      _flutter.text = path;
    }
  }

  @override
  void dispose() {
    for (final controller in <TextEditingController>[
      _name,
      _path,
      _package,
      _track,
      _status,
      _language,
      _flutter,
      _flavor,
      _defines,
      _extraArgs,
      _aabPath,
      _notes,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initial == null ? 'Agregar proyecto' : 'Editar proyecto'),
      content: SizedBox(
        width: 720,
        height: 650,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _field(_name, 'Nombre visible', required: true),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(child: _field(_path, 'Carpeta del proyecto Flutter', required: true)),
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      tooltip: 'Elegir carpeta',
                      onPressed: _pickDirectory,
                      icon: const Icon(Icons.folder_open, color: Colors.white),
                      style: IconButton.styleFrom(
                        backgroundColor: AppPalette.blue,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _field(
                  _package,
                  'Package name de Google Play',
                  required: true,
                  hint: 'ar.maillet.mi_app',
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(child: _field(_track, 'Canal', required: true)),
                    const SizedBox(width: 12),
                    Expanded(child: _field(_status, 'Estado', required: true)),
                    const SizedBox(width: 12),
                    Expanded(child: _field(_language, 'Idioma de notas', required: true)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      flex: 3,
                      child: _field(_flutter, 'Ejecutable Flutter', required: true),
                    ),
                    const SizedBox(width: 6),
                    _FlutterActionButton(
                      tooltip: 'Detectar Flutter automáticamente',
                      icon: Icons.search,
                      loading: _detectingFlutter,
                      onPressed: _detectingFlutter ? null : _detectFlutter,
                    ),
                    const SizedBox(width: 4),
                    _FlutterActionButton(
                      tooltip: 'Examinar carpeta...',
                      icon: Icons.folder_open,
                      loading: false,
                      onPressed: _browseFlutter,
                    ),
                    const SizedBox(width: 12),
                    Expanded(flex: 2, child: _field(_flavor, 'Flavor opcional')),
                  ],
                ),
                const SizedBox(height: 12),
                _field(
                  _aabPath,
                  'Ruta relativa del AAB',
                  required: true,
                ),
                const SizedBox(height: 12),
                _multiline(
                  _defines,
                  'Dart defines, uno por línea',
                  hint: 'API_URL=https://...\nENV=production',
                ),
                const SizedBox(height: 12),
                _multiline(
                  _extraArgs,
                  'Argumentos adicionales, uno por línea',
                  hint: '--obfuscate\n--split-debug-info=build/symbols',
                ),
                const SizedBox(height: 12),
                _multiline(_notes, 'Notas de versión predeterminadas', maxLines: 3),
                const SizedBox(height: 8),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Compilar con --no-tree-shake-icons'),
                  subtitle: const Text('Útil para proyectos que crean IconData dinámicamente.'),
                  value: _noTreeShakeIcons,
                  onChanged: (value) => setState(() => _noTreeShakeIcons = value),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Actualizar pubspec.yaml después de compilar'),
                  value: _updatePubspec,
                  onChanged: (value) => setState(() => _updatePubspec = value),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Guardar'),
        ),
      ],
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool required = false,
    String? hint,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label, hintText: hint),
      validator: required
          ? (value) => value == null || value.trim().isEmpty ? 'Campo obligatorio' : null
          : null,
    );
  }

  Widget _multiline(
    TextEditingController controller,
    String label, {
    String? hint,
    int maxLines = 4,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(labelText: label, hintText: hint, alignLabelWithHint: true),
    );
  }

  Future<void> _pickDirectory() async {
    final selected = await FilePicker.getDirectoryPath(
      dialogTitle: 'Seleccionar proyecto Flutter',
      initialDirectory: _path.text.trim().isEmpty ? null : _path.text.trim(),
    );
    if (selected != null) _path.text = selected;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    List<String> lines(TextEditingController controller) => controller.text
        .split(RegExp(r'\r?\n'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    final id = widget.initial?.id ??
        '${_package.text.trim()}-${DateTime.now().microsecondsSinceEpoch}';
    Navigator.pop(
      context,
      ProjectProfile(
        id: id,
        name: _name.text.trim(),
        projectPath: _path.text.trim(),
        packageName: _package.text.trim(),
        track: _track.text.trim(),
        releaseStatus: _status.text.trim(),
        releaseLanguage: _language.text.trim(),
        flutterExecutable: _flutter.text.trim(),
        flavor: _flavor.text.trim(),
        dartDefines: lines(_defines),
        extraBuildArgs: lines(_extraArgs),
        aabRelativePath: _aabPath.text.trim(),
        noTreeShakeIcons: _noTreeShakeIcons,
        updatePubspecAfterBuild: _updatePubspec,
        defaultReleaseNotes: _notes.text.trim(),
      ),
    );
  }
}

class _FlutterActionButton extends StatelessWidget {
  const _FlutterActionButton({
    required this.tooltip,
    required this.icon,
    required this.loading,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final bool loading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56, // misma altura que el TextFormField
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(4),
        child: InkWell(
          borderRadius: BorderRadius.circular(4),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Center(
              child: loading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(icon, size: 22),
            ),
          ),
        ),
      ),
    );
  }
}
