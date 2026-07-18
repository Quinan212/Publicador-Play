import 'package:flutter/material.dart';

import '../controllers/app_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    required this.controller,
    required this.onManageCredential,
    super.key,
  });

  final AppController controller;
  final VoidCallback onManageCredential;

  @override
  Widget build(BuildContext context) {
    final info = controller.credentialInfo;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text('Configuración', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Google Play', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 10),
                  Text(
                    info == null
                        ? 'No hay una cuenta de servicio importada.'
                        : 'Cuenta: ${info.clientEmail}\nProyecto Cloud: ${info.projectId}',
                  ),
                  const SizedBox(height: 14),
                  FilledButton.tonalIcon(
                    onPressed: controller.busy ? null : onManageCredential,
                    icon: const Icon(Icons.key),
                    label: const Text('Administrar credencial'),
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
                  Text('Perfiles', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 10),
                  const Text(
                    'Exportá los perfiles para respaldar las rutas y configuraciones de tus proyectos. '
                    'La credencial privada nunca se incluye en ese archivo.',
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    children: <Widget>[
                      OutlinedButton.icon(
                        onPressed: controller.busy
                            ? null
                            : () => controller.exportProjects().catchError((_) {}),
                        icon: const Icon(Icons.file_upload_outlined),
                        label: const Text('Exportar perfiles'),
                      ),
                      OutlinedButton.icon(
                        onPressed: controller.busy
                            ? null
                            : () => controller.importProjects().catchError((_) {}),
                        icon: const Icon(Icons.file_download_outlined),
                        label: const Text('Importar perfiles'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Aplicación', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
                  SizedBox(height: 10),
                  Text('Maillet Play Publisher 1.0.0 (build 1)'),
                  SizedBox(height: 5),
                  Text(
                    'Aplicación local para Windows. Las publicaciones de producción requieren '
                    'confirmación escrita y se realizan mediante la API oficial de Google Play.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
