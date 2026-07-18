import 'package:flutter/material.dart';

import '../../models/project_profile.dart';

class PublishRequest {
  const PublishRequest({required this.releaseNotes});
  final String releaseNotes;
}

class PublishConfirmationDialog extends StatefulWidget {
  const PublishConfirmationDialog({
    required this.project,
    required this.existingAab,
    super.key,
  });

  final ProjectProfile project;
  final bool existingAab;

  @override
  State<PublishConfirmationDialog> createState() =>
      _PublishConfirmationDialogState();
}

class _PublishConfirmationDialogState extends State<PublishConfirmationDialog> {
  late final TextEditingController _notes;
  final _confirmation = TextEditingController();

  @override
  void initState() {
    super.initState();
    _notes = TextEditingController(text: widget.project.defaultReleaseNotes);
    _confirmation.addListener(_refresh);
  }

  @override
  void dispose() {
    _confirmation.removeListener(_refresh);
    _confirmation.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final isProduction = widget.project.track == 'production';
    final confirmationRequired = isProduction;
    final valid = !confirmationRequired || _confirmation.text.trim() == 'PUBLICAR';

    return AlertDialog(
      icon: Icon(
        isProduction ? Icons.warning_amber_rounded : Icons.cloud_upload_outlined,
      ),
      title: Text(widget.existingAab ? 'Reenviar AAB existente' : 'Compilar y publicar'),
      content: SizedBox(
        width: 560,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('Proyecto: ${widget.project.name}'),
            Text('Paquete: ${widget.project.packageName}'),
            Text('Canal: ${widget.project.track}'),
            Text('Estado: ${widget.project.releaseStatus}'),
            const SizedBox(height: 16),
            TextField(
              controller: _notes,
              minLines: 3,
              maxLines: 5,
              maxLength: 500,
              decoration: const InputDecoration(
                labelText: 'Notas de la versión',
                alignLabelWithHint: true,
              ),
            ),
            if (confirmationRequired) ...<Widget>[
              const SizedBox(height: 12),
              const Text(
                'Esta acción apunta directamente a producción. Escribí PUBLICAR para confirmar.',
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _confirmation,
                decoration: const InputDecoration(labelText: 'Confirmación'),
              ),
            ],
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton.icon(
          onPressed: valid
              ? () => Navigator.pop(
                    context,
                    PublishRequest(releaseNotes: _notes.text.trim()),
                  )
              : null,
          icon: const Icon(Icons.rocket_launch),
          label: const Text('Continuar'),
        ),
      ],
    );
  }
}
