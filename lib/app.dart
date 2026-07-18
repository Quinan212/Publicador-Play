import 'package:flutter/material.dart';

import 'controllers/app_controller.dart';
import 'core/app_theme.dart';
import 'ui/home_screen.dart';

class MailletPlayPublisherApp extends StatelessWidget {
  const MailletPlayPublisherApp({
    required this.controller,
    super.key,
  });

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Maillet Play Publisher',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      home: HomeScreen(controller: controller),
    );
  }
}
