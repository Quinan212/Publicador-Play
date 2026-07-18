import 'package:flutter/material.dart';

import '../../controllers/app_controller.dart';

class CredentialDialog extends StatelessWidget {
  const CredentialDialog({
    required this.controller,
    super.key,
  });

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final info = controller.credentialInfo;
    return AlertDialog(
      title: const Text('Credencial de Google Play'),
      content: SizedBox(
        width: 560,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (info == null) ...<Widget>[
              const Text(
                'Importá el JSON de una cuenta de servicio. El contenido se guarda mediante '
                'el almacenamiento seguro de Windows y no se copia dentro de los proyectos.',
              ),
            ] else ...<Widget>[
              const Text('Cuenta conectada'),
              const SizedBox(height: 8),
              SelectableText(info.clientEmail),
              const SizedBox(height: 4),
              Text('Proyecto de Google Cloud: ${info.projectId}'),
            ],
          ],
        ),
      ),
      actions: <Widget>[
        if (info != null)
          TextButton.icon(
            onPressed: controller.busy
                ? null
                : () async {
                    await controller.removeCredential();
                    if (context.mounted) Navigator.pop(context);
                  },
            icon: const Icon(Icons.delete_outline),
            label: const Text('Eliminar'),
          ),
        OutlinedButton.icon(
          onPressed: controller.busy
              ? null
              : () async {
                  final imported = await controller.importCredential();
                  if (imported != null && context.mounted) Navigator.pop(context);
                },
          icon: const Icon(Icons.key),
          label: Text(info == null ? 'Importar JSON' : 'Reemplazar JSON'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cerrar'),
        ),
      ],
    );
  }
}
