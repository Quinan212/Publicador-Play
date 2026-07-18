import 'package:flutter/material.dart';

import 'app.dart';
import 'controllers/app_controller.dart';
import 'services/credential_service.dart';
import 'services/flutter_detector.dart';
import 'services/google_play_api.dart';
import 'services/local_store.dart';
import 'services/process_runner.dart';
import 'services/project_validator.dart';
import 'services/publisher_service.dart';
import 'services/version_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final credentialService = CredentialService();
  final googlePlayApi = GooglePlayApi(credentialService);
  final controller = AppController(
    localStore: LocalStore(),
    credentialService: credentialService,
    publisherService: PublisherService(
      googlePlayApi: googlePlayApi,
      processRunner: ProcessRunner(),
      versionService: VersionService(),
      projectValidator: ProjectValidator(),
    ),
    flutterDetector: FlutterDetector(),
  );
  await controller.initialize();

  runApp(MailletPlayPublisherApp(controller: controller));
}
