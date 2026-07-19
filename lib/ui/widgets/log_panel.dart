import 'package:flutter/material.dart';

import '../../controllers/app_controller.dart';
import '../../core/app_theme.dart';

class LogPanel extends StatefulWidget {
  const LogPanel({
    required this.controller,
    super.key,
  });

  final AppController controller;

  @override
  State<LogPanel> createState() => _LogPanelState();
}

class _LogPanelState extends State<LogPanel> {
  final _scrollController = ScrollController();
  int _lastLength = 0;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final logs = widget.controller.logs;
    if (logs.length != _lastLength) {
      _lastLength = logs.length;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
          );
        }
      });
    }

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 8, 8),
            child: Row(
              children: <Widget>[
                const Icon(Icons.terminal, size: 20),
                const SizedBox(width: 8),
                const Text('Registro de ejecución'),
                const Spacer(),
                IconButton(
                  tooltip: 'Limpiar',
                  onPressed: widget.controller.busy ? null : widget.controller.clearLogs,
                  icon: const Icon(Icons.delete_sweep_outlined),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(12),
              color: AppPalette.background,
              child: logs.isEmpty
                  ? const Center(child: Text('Todavía no hay registros.'))
                  : SelectionArea(
                      child: ListView.builder(
                        controller: _scrollController,
                        itemCount: logs.length,
                        itemBuilder: (context, index) {
                          final line = logs[index];
                          final error = line.contains('ERROR') || line.contains('[stderr]');
                          return Text(
                            line,
                            style: TextStyle(
                              fontFamily: 'Consolas',
                              fontSize: 12.5,
                              height: 1.45,
                              color: error
                                  ? Theme.of(context).colorScheme.error
                                  : AppPalette.text,
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
