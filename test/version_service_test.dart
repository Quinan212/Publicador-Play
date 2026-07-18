import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:maillet_play_publisher/services/version_service.dart';

void main() {
  group('VersionService', () {
    final service = VersionService();

    test('incrementa uno sobre el máximo remoto cuando local y remoto coinciden', () {
      expect(
        service.chooseNextBuildNumber(
          localBuildNumber: 758,
          remoteMaxBuildNumber: 758,
        ),
        759,
      );
    });

    test('reutiliza el build local cuando supera al remoto', () {
      expect(
        service.chooseNextBuildNumber(
          localBuildNumber: 759,
          remoteMaxBuildNumber: 758,
        ),
        759,
      );
    });

    test('lee y actualiza pubspec sin modificar la versión semántica', () async {
      final directory = await Directory.systemTemp.createTemp('mpp-version-test');
      addTearDown(() => directory.delete(recursive: true));
      final pubspec = File('${directory.path}${Platform.pathSeparator}pubspec.yaml');
      await pubspec.writeAsString('name: demo\nversion: 2.4.1+758\n');

      final before = await service.read(directory.path);
      expect(before.name, '2.4.1');
      expect(before.buildNumber, 758);

      await service.updateBuildNumber(directory.path, 759);
      final after = await service.read(directory.path);
      expect(after.full, '2.4.1+759');
    });
  });
}
