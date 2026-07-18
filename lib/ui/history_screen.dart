import 'package:flutter/material.dart';

import '../controllers/app_controller.dart';
import '../core/formatters.dart';
import '../models/publish_record.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({required this.controller, super.key});
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final history = controller.history;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text('Historial', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 4),
          const Text('Se conservan las últimas 250 operaciones.'),
          const SizedBox(height: 16),
          Expanded(
            child: history.isEmpty
                ? const Card(child: Center(child: Text('Todavía no hay operaciones.')))
                : Card(
                    child: ListView.separated(
                      itemCount: history.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final record = history[index];
                        return ListTile(
                          leading: CircleAvatar(
                            child: Icon(_icon(record.outcome)),
                          ),
                          title: Text(
                            '${record.projectName} · versionCode ${record.versionCode}',
                          ),
                          subtitle: Text(
                            '${readableTimestamp(record.finishedAt)} · ${record.track}\n'
                            '${record.message}',
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                          isThreeLine: true,
                          trailing: Text(record.outcome.name),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  IconData _icon(PublishOutcome outcome) => switch (outcome) {
        PublishOutcome.success => Icons.check_circle_outline,
        PublishOutcome.failed => Icons.error_outline,
        PublishOutcome.cancelled => Icons.cancel_outlined,
        PublishOutcome.buildOnly => Icons.inventory_2_outlined,
      };
}
