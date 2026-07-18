import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ServiceAccountInfo {
  const ServiceAccountInfo({
    required this.clientEmail,
    required this.projectId,
  });

  final String clientEmail;
  final String projectId;
}

class CredentialService {
  CredentialService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const _credentialKey = 'google_play_service_account_json_v1';
  final FlutterSecureStorage _storage;

  Future<bool> hasCredential() async =>
      (await _storage.containsKey(key: _credentialKey));

  Future<Map<String, Object?>?> readCredential() async {
    final raw = await _storage.read(key: _credentialKey);
    if (raw == null || raw.trim().isEmpty) return null;
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return null;
    return decoded.cast<String, Object?>();
  }

  Future<ServiceAccountInfo?> readInfo() async {
    final json = await readCredential();
    if (json == null) return null;
    return ServiceAccountInfo(
      clientEmail: (json['client_email'] as String?) ?? '',
      projectId: (json['project_id'] as String?) ?? '',
    );
  }

  Future<ServiceAccountInfo?> importFromPicker() async {
    final result = await FilePicker.pickFiles(
      dialogTitle: 'Seleccionar credencial JSON de Google Play',
      type: FileType.custom,
      allowedExtensions: const <String>['json'],
      allowMultiple: false,
      withData: false,
    );
    final path = result?.files.single.path;
    if (path == null) return null;
    return importFromFile(File(path));
  }

  Future<ServiceAccountInfo> importFromFile(File file) async {
    final raw = await file.readAsString();
    final decoded = jsonDecode(raw);
    if (decoded is! Map) {
      throw const FormatException('El archivo JSON no contiene un objeto válido.');
    }
    final json = decoded.cast<String, Object?>();
    _validate(json);
    await _storage.write(key: _credentialKey, value: jsonEncode(json));
    return ServiceAccountInfo(
      clientEmail: json['client_email'] as String,
      projectId: json['project_id'] as String,
    );
  }

  Future<void> deleteCredential() async {
    await _storage.delete(key: _credentialKey);
  }

  void _validate(Map<String, Object?> json) {
    const required = <String>[
      'type',
      'project_id',
      'private_key',
      'client_email',
      'token_uri',
    ];
    for (final key in required) {
      final value = json[key];
      if (value is! String || value.trim().isEmpty) {
        throw FormatException('La credencial no contiene el campo obligatorio "$key".');
      }
    }
    if (json['type'] != 'service_account') {
      throw const FormatException(
        'El JSON seleccionado no corresponde a una cuenta de servicio.',
      );
    }
  }
}
