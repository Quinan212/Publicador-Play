import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../controllers/app_controller.dart';
import '../../models/project_profile.dart';

class ProjectDashboard extends StatelessWidget {
  const ProjectDashboard({
    required this.controller,
    required this.onBuildAndPublish,
    required this.onPublishExisting,
    required this.onManageCredential,
    super.key,
  });

  final AppController controller;
  final ValueChanged<ProjectProfile> onBuildAndPublish;
  final ValueChanged<ProjectProfile> onPublishExisting;
  final VoidCallback onManageCredential;

  @override
  Widget build(BuildContext context) {
    final project = controller.selectedProject;
    if (project == null) {
      return const Center(child: Text('Agregá un proyecto para comenzar.'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(project.name, style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 4),
                    SelectableText(project.packageName),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _StatusPill(
                icon: controller.flutterCheckDone
                    ? (controller.hasFlutter ? Icons.flutter_dash : Icons.mobile_off)
                    : Icons.hourglass_top,
                text: controller.flutterCheckDone
                    ? (controller.hasFlutter
                          ? 'Flutter detectado'
                          : 'Flutter no encontrado')
                    : 'Buscando Flutter...',
                positive: controller.hasFlutter,
                onTap: null,
              ),
              const SizedBox(width: 8),
              _StatusPill(
                icon: controller.hasCredential ? Icons.key : Icons.key_off,
                text: controller.hasCredential ? 'Credencial conectada' : 'Sin credencial',
                positive: controller.hasCredential,
                onTap: onManageCredential,
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (controller.flutterCheckDone && !controller.hasFlutter)
            Container(
              padding: const EdgeInsets.all(14),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.tertiaryContainer,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                children: <Widget>[
                  const Icon(Icons.info_outline, size: 22),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Flutter no está disponible en este equipo. '
                      'Usá "Reenviar AAB existente" si ya tenés un AAB compilado, '
                      'o instalá Flutter y usá "Detectar Flutter" en Editar proyecto.',
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => controller.reDetectFlutter().catchError((_) {}),
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Re-detectar'),
                  ),
                ],
              ),
            ),
          if (controller.lastError != null)
            Container(
              padding: const EdgeInsets.all(14),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(4),
              ),
              child: SelectableText(controller.lastError!),
            ),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: <Widget>[
              _InfoCard(
                label: 'Canal',
                value: project.track,
                icon: Icons.public,
              ),
              _InfoCard(
                label: 'Estado',
                value: project.releaseStatus,
                icon: Icons.verified_outlined,
              ),
              _InfoCard(
                label: 'Próximo versionCode',
                value: controller.inspectedNextVersionCode?.toString() ?? 'Sin consultar',
                icon: Icons.numbers,
              ),
              _InfoCard(
                label: 'Tree shake de iconos',
                value: project.noTreeShakeIcons ? 'Desactivado' : 'Activado',
                icon: Icons.font_download_outlined,
              ),
            ],
          ),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text('Acciones', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: <Widget>[
                      FilledButton.icon(
                        onPressed: controller.busy || !controller.hasCredential || !controller.hasFlutter
                            ? null
                            : () => onBuildAndPublish(project),
                        icon: const Icon(Icons.rocket_launch),
                        label: const Text('Compilar y publicar'),
                      ),
                      OutlinedButton.icon(
                        onPressed: controller.busy || !controller.hasCredential || !controller.hasFlutter
                            ? null
                            : () => _ignore(controller.buildOnly()),
                        icon: const Icon(Icons.build_outlined),
                        label: const Text('Solo compilar'),
                      ),
                      OutlinedButton.icon(
                        onPressed: controller.busy || !controller.hasCredential
                            ? null
                            : () => onPublishExisting(project),
                        icon: const Icon(Icons.cloud_upload_outlined),
                        label: const Text('Reenviar AAB existente'),
                      ),
                      OutlinedButton.icon(
                        onPressed: controller.busy || !controller.hasCredential
                            ? null
                            : () => _ignore(controller.inspectNextVersion()),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Consultar versión'),
                      ),
                      OutlinedButton.icon(
                        onPressed: controller.busy || !controller.hasCredential || !controller.hasFlutter
                            ? null
                            : () => _ignore(controller.testEnvironment()),
                        icon: const Icon(Icons.fact_check_outlined),
                        label: const Text('Probar entorno'),
                      ),
                      if (controller.busy)
                        FilledButton.tonalIcon(
                          onPressed: () => _ignore(controller.cancelCurrentOperation()),
                          icon: const Icon(Icons.stop_circle_outlined),
                          label: const Text('Cancelar'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: <Widget>[
                      TextButton.icon(
                        onPressed: controller.openProjectFolder,
                        icon: const Icon(Icons.folder_open),
                        label: const Text('Abrir proyecto'),
                      ),
                      TextButton.icon(
                        onPressed: controller.openAabFolder,
                        icon: const Icon(Icons.inventory_2_outlined),
                        label: const Text('Abrir AAB'),
                      ),
                      TextButton.icon(
                        onPressed: controller.openPlayConsole,
                        icon: const Icon(Icons.open_in_new),
                        label: const Text('Abrir Play Console'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Configuración activa', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  _Detail(label: 'Proyecto', value: project.projectPath),
                  _Detail(label: 'AAB', value: project.aabRelativePath),
                  _Detail(label: 'Flutter', value: project.flutterExecutable),
                  if (project.flavor.isNotEmpty)
                    _Detail(label: 'Flavor', value: project.flavor),
                  if (project.dartDefines.isNotEmpty)
                    _Detail(label: 'Dart defines', value: project.dartDefines.join(', ')),
                  if (project.extraBuildArgs.isNotEmpty)
                    _Detail(label: 'Argumentos', value: project.extraBuildArgs.join(' ')),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _ignore(Future<void> future) {
    future.catchError((_) {});
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.label, required this.value, required this.icon});
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 210,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: <Widget>[
              Icon(icon),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(label, style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 3),
                    Text(value, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.icon,
    required this.text,
    required this.positive,
    this.onTap,
  });
  final IconData icon;
  final String text;
  final bool positive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fgColor = positive ? AppPalette.blue : AppPalette.red;
    final bgColor = fgColor.withValues(alpha: 0.12);

    return ActionChip(
      avatar: Icon(icon, size: 18, color: fgColor),
      label: Text(
        text,
        style: TextStyle(
          color: fgColor,
          fontWeight: FontWeight.w600,
        ),
      ),
      onPressed: onTap,
      backgroundColor: bgColor,
      side: BorderSide(color: fgColor.withValues(alpha: 0.24)),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 110,
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
          Expanded(child: SelectableText(value)),
        ],
      ),
    );
  }
}
