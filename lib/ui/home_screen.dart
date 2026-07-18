import 'package:flutter/material.dart';

import '../controllers/app_controller.dart';
import '../models/project_profile.dart';
import 'dialogs/credential_dialog.dart';
import 'dialogs/project_dialog.dart';
import 'dialogs/publish_confirmation_dialog.dart';
import 'history_screen.dart';
import 'settings_screen.dart';
import 'widgets/log_panel.dart';
import 'widgets/project_dashboard.dart';
import 'widgets/project_sidebar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    required this.controller,
    super.key,
  });

  final AppController controller;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _pageIndex = 0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        return Scaffold(
          body: SafeArea(
            child: Row(
              children: <Widget>[
                ProjectSidebar(
                  controller: widget.controller,
                  pageIndex: _pageIndex,
                  onPageChanged: (value) => setState(() => _pageIndex = value),
                  onAddProject: _addProject,
                  onEditProject: _editProject,
                  onDeleteProject: _deleteProject,
                ),
                Expanded(
                  child: Column(
                    children: <Widget>[
                      Expanded(child: _page()),
                      if (_pageIndex == 0)
                        SizedBox(
                          height: 300,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                            child: LogPanel(controller: widget.controller),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _page() {
    return switch (_pageIndex) {
      0 => ProjectDashboard(
          controller: widget.controller,
          onBuildAndPublish: _buildAndPublish,
          onPublishExisting: _publishExisting,
          onManageCredential: _manageCredential,
        ),
      1 => HistoryScreen(controller: widget.controller),
      _ => SettingsScreen(
          controller: widget.controller,
          onManageCredential: _manageCredential,
        ),
    };
  }

  Future<void> _addProject() async {
    final result = await showDialog<ProjectProfile>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const ProjectDialog(),
    );
    if (result != null) await _guard(() => widget.controller.saveProject(result));
  }

  Future<void> _editProject(ProjectProfile project) async {
    final result = await showDialog<ProjectProfile>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ProjectDialog(initial: project),
    );
    if (result != null) await _guard(() => widget.controller.saveProject(result));
  }

  Future<void> _deleteProject(ProjectProfile project) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar proyecto'),
        content: Text(
          'Se eliminará el perfil “${project.name}”. Los archivos del proyecto no se modificarán.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed == true) await _guard(() => widget.controller.deleteProject(project.id));
  }

  Future<void> _manageCredential() async {
    await showDialog<void>(
      context: context,
      builder: (_) => CredentialDialog(controller: widget.controller),
    );
  }

  Future<void> _buildAndPublish(ProjectProfile project) async {
    final request = await showDialog<PublishRequest>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PublishConfirmationDialog(
        project: project,
        existingAab: false,
      ),
    );
    if (request == null) return;
    await _guard(() => widget.controller.buildAndPublish(request.releaseNotes));
  }

  Future<void> _publishExisting(ProjectProfile project) async {
    final request = await showDialog<PublishRequest>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PublishConfirmationDialog(
        project: project,
        existingAab: true,
      ),
    );
    if (request == null) return;
    await _guard(() => widget.controller.publishExisting(request.releaseNotes));
  }

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString()),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }
}
