import 'package:flutter/material.dart';

import '../../controllers/app_controller.dart';
import '../../core/app_theme.dart';
import '../../models/project_profile.dart';

class ProjectSidebar extends StatelessWidget {
  const ProjectSidebar({
    required this.controller,
    required this.pageIndex,
    required this.onPageChanged,
    required this.onAddProject,
    required this.onEditProject,
    required this.onDeleteProject,
    super.key,
  });

  final AppController controller;
  final int pageIndex;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onAddProject;
  final ValueChanged<ProjectProfile> onEditProject;
  final ValueChanged<ProjectProfile> onDeleteProject;

  @override
  Widget build(BuildContext context) {
    final selected = controller.selectedProject;
    return Container(
      width: 290,
      decoration: const BoxDecoration(
        color: AppPalette.surface,
        border: Border(right: BorderSide(color: AppPalette.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Padding(
            padding: EdgeInsets.fromLTRB(18, 20, 18, 14),
            child: Row(
              children: <Widget>[
                Icon(Icons.rocket_launch_rounded),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Maillet Play Publisher',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
                  ),
                ),
              ],
            ),
          ),
          _NavigationButton(
            selected: pageIndex == 0,
            icon: Icons.dashboard_outlined,
            label: 'Publicar',
            onTap: () => onPageChanged(0),
          ),
          _NavigationButton(
            selected: pageIndex == 1,
            icon: Icons.history,
            label: 'Historial',
            onTap: () => onPageChanged(1),
          ),
          _NavigationButton(
            selected: pageIndex == 2,
            icon: Icons.settings_outlined,
            label: 'Configuración',
            onTap: () => onPageChanged(2),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(18, 22, 18, 8),
            child: Text(
              'PROYECTOS',
              style: TextStyle(fontSize: 11, letterSpacing: 1.2, color: Colors.white60),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              itemCount: controller.projects.length,
              itemBuilder: (context, index) {
                final project = controller.projects[index];
                final isSelected = selected?.id == project.id;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Material(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primaryContainer
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(4),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(4),
                      onTap: controller.busy
                          ? null
                          : () {
                              controller.selectProject(project.id);
                              onPageChanged(0);
                            },
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
                        child: Row(
                          children: <Widget>[
                            const Icon(Icons.android, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    project.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontWeight: FontWeight.w600),
                                  ),
                                  Text(
                                    project.packageName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              enabled: !controller.busy,
                              tooltip: 'Opciones',
                              onSelected: (value) {
                                if (value == 'edit') onEditProject(project);
                                if (value == 'delete') onDeleteProject(project);
                              },
                              itemBuilder: (context) => const <PopupMenuEntry<String>>[
                                PopupMenuItem(value: 'edit', child: Text('Editar')),
                                PopupMenuItem(value: 'delete', child: Text('Eliminar')),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: FilledButton.icon(
              onPressed: controller.busy ? null : onAddProject,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text('Agregar proyecto', style: TextStyle(color: Colors.white)),
              style: FilledButton.styleFrom(
                backgroundColor: AppPalette.blue,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavigationButton extends StatelessWidget {
  const _NavigationButton({
    required this.selected,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(4),
        child: ListTile(
          selected: selected,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          leading: Icon(icon),
          title: Text(label),
          onTap: onTap,
        ),
      ),
    );
  }
}
