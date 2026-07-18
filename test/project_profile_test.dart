import 'package:flutter_test/flutter_test.dart';
import 'package:maillet_play_publisher/models/project_profile.dart';

void main() {
  test('ProjectProfile conserva todos los campos al serializar', () {
    const profile = ProjectProfile(
      id: 'demo',
      name: 'Demo',
      projectPath: r'C:\Proyectos\Demo',
      packageName: 'ar.maillet.demo',
      flavor: 'prod',
      dartDefines: <String>['ENV=prod'],
      extraBuildArgs: <String>['--obfuscate'],
      noTreeShakeIcons: true,
    );

    final restored = ProjectProfile.fromJson(profile.toJson());
    expect(restored.id, profile.id);
    expect(restored.packageName, profile.packageName);
    expect(restored.flavor, 'prod');
    expect(restored.dartDefines, <String>['ENV=prod']);
    expect(restored.extraBuildArgs, <String>['--obfuscate']);
    expect(restored.noTreeShakeIcons, isTrue);
  });
}
