import 'dart:convert';
import 'dart:io';

import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;

import 'credential_service.dart';

class GooglePlayApiException implements Exception {
  const GooglePlayApiException({
    required this.statusCode,
    required this.message,
    this.reason,
  });

  final int statusCode;
  final String message;
  final String? reason;

  @override
  String toString() {
    final reasonText = reason == null ? '' : ' ($reason)';
    return 'Google Play API HTTP $statusCode$reasonText: $message';
  }
}

class UploadBundleResult {
  const UploadBundleResult({
    required this.versionCode,
    required this.sha256,
  });

  final int versionCode;
  final String sha256;
}

class PublishApiResult {
  const PublishApiResult({
    required this.versionCode,
    required this.editId,
    required this.track,
    required this.status,
  });

  final int versionCode;
  final String editId;
  final String track;
  final String status;
}

class GooglePlayApi {
  GooglePlayApi(this._credentialService);

  static const _scope = 'https://www.googleapis.com/auth/androidpublisher';
  static const _base = 'https://androidpublisher.googleapis.com/androidpublisher/v3';
  static const _uploadBase =
      'https://androidpublisher.googleapis.com/upload/androidpublisher/v3';

  final CredentialService _credentialService;

  Future<T> _withClient<T>(Future<T> Function(http.Client client) action) async {
    final credentialJson = await _credentialService.readCredential();
    if (credentialJson == null) {
      throw StateError('No hay una credencial de Google Play configurada.');
    }

    final credentials = ServiceAccountCredentials.fromJson(
      Map<String, dynamic>.from(credentialJson),
    );
    final client = await clientViaServiceAccount(credentials, const <String>[_scope]);
    try {
      return await action(client);
    } finally {
      client.close();
    }
  }

  Future<int> getMaxVersionCode(String packageName) async {
    return _withClient((client) async {
      final editId = await _createEdit(client, packageName);
      try {
        final uri = Uri.parse(
          '$_base/applications/${Uri.encodeComponent(packageName)}/edits/'
          '${Uri.encodeComponent(editId)}/bundles',
        );
        final response = await client.get(uri).timeout(const Duration(minutes: 2));
        final json = _decodeResponse(response);
        final bundles = json['bundles'];
        if (bundles is! List || bundles.isEmpty) return 0;
        var maximum = 0;
        for (final bundle in bundles.whereType<Map>()) {
          final value = bundle['versionCode'];
          final parsed = value is num ? value.toInt() : int.tryParse('$value') ?? 0;
          if (parsed > maximum) maximum = parsed;
        }
        return maximum;
      } finally {
        await _deleteEditQuietly(client, packageName, editId);
      }
    });
  }

  Future<void> testAccess(String packageName) async {
    await _withClient((client) async {
      final editId = await _createEdit(client, packageName);
      await _deleteEditQuietly(client, packageName, editId);
    });
  }

  Future<PublishApiResult> publish({
    required String packageName,
    required File aab,
    required String track,
    required String status,
    required String releaseName,
    required String releaseLanguage,
    required String releaseNotes,
    required void Function(String message) onProgress,
  }) async {
    if (!aab.existsSync()) {
      throw StateError('No existe el AAB: ${aab.path}');
    }

    return _withClient((client) async {
      String? editId;
      var committed = false;
      try {
        onProgress('1/4 Creando edición en Google Play...');
        editId = await _createEdit(client, packageName);

        onProgress('2/4 Subiendo AAB (${aab.lengthSync()} bytes)...');
        final upload = await _uploadBundle(
          client: client,
          packageName: packageName,
          editId: editId,
          aab: aab,
        );

        onProgress(
          "3/4 Asignando versionCode ${upload.versionCode} al canal '$track'...",
        );
        await _updateTrack(
          client: client,
          packageName: packageName,
          editId: editId,
          track: track,
          status: status,
          releaseName: releaseName,
          releaseLanguage: releaseLanguage,
          releaseNotes: releaseNotes,
          versionCode: upload.versionCode,
        );

        onProgress('4/4 Confirmando la edición...');
        await _commitEdit(client, packageName, editId);
        committed = true;

        return PublishApiResult(
          versionCode: upload.versionCode,
          editId: editId,
          track: track,
          status: status,
        );
      } finally {
        if (!committed && editId != null) {
          await _deleteEditQuietly(client, packageName, editId);
        }
      }
    });
  }

  Future<String> _createEdit(http.Client client, String packageName) async {
    final uri = Uri.parse(
      '$_base/applications/${Uri.encodeComponent(packageName)}/edits',
    );
    final response = await client
        .post(
          uri,
          headers: const <String, String>{'Content-Type': 'application/json'},
          body: '{}',
        )
        .timeout(const Duration(minutes: 2));
    final json = _decodeResponse(response);
    final id = json['id'];
    if (id is! String || id.isEmpty) {
      throw const FormatException('Google Play no devolvió un editId válido.');
    }
    return id;
  }

  Future<UploadBundleResult> _uploadBundle({
    required http.Client client,
    required String packageName,
    required String editId,
    required File aab,
  }) async {
    final uri = Uri.parse(
      '$_uploadBase/applications/${Uri.encodeComponent(packageName)}/edits/'
      '${Uri.encodeComponent(editId)}/bundles?uploadType=media',
    );
    final request = _FileUploadRequest('POST', uri, aab)
      ..headers['Content-Type'] = 'application/octet-stream';

    final streamed = await client.send(request).timeout(const Duration(minutes: 30));
    final body = await streamed.stream.bytesToString();
    final response = http.Response(
      body,
      streamed.statusCode,
      headers: streamed.headers,
      request: streamed.request,
      reasonPhrase: streamed.reasonPhrase,
    );
    final json = _decodeResponse(response);
    final versionValue = json['versionCode'];
    final versionCode = versionValue is num
        ? versionValue.toInt()
        : int.tryParse('$versionValue');
    if (versionCode == null) {
      throw const FormatException('La carga no devolvió un versionCode válido.');
    }
    return UploadBundleResult(
      versionCode: versionCode,
      sha256: (json['sha256'] as String?) ?? '',
    );
  }

  Future<void> _updateTrack({
    required http.Client client,
    required String packageName,
    required String editId,
    required String track,
    required String status,
    required String releaseName,
    required String releaseLanguage,
    required String releaseNotes,
    required int versionCode,
  }) async {
    final uri = Uri.parse(
      '$_base/applications/${Uri.encodeComponent(packageName)}/edits/'
      '${Uri.encodeComponent(editId)}/tracks/${Uri.encodeComponent(track)}',
    );

    final release = <String, Object?>{
      'name': releaseName,
      'versionCodes': <String>['$versionCode'],
      'status': status,
    };
    if (releaseNotes.trim().isNotEmpty) {
      release['releaseNotes'] = <Map<String, String>>[
        <String, String>{
          'language': releaseLanguage,
          'text': releaseNotes.trim(),
        },
      ];
    }

    final response = await client
        .put(
          uri,
          headers: const <String, String>{'Content-Type': 'application/json'},
          body: jsonEncode(<String, Object?>{
            'track': track,
            'releases': <Map<String, Object?>>[release],
          }),
        )
        .timeout(const Duration(minutes: 2));
    _decodeResponse(response);
  }

  Future<void> _commitEdit(
    http.Client client,
    String packageName,
    String editId,
  ) async {
    final uri = Uri.parse(
      '$_base/applications/${Uri.encodeComponent(packageName)}/edits/'
      '${Uri.encodeComponent(editId)}:commit',
    );
    final response = await client
        .post(
          uri,
          headers: const <String, String>{'Content-Type': 'application/json'},
          body: '{}',
        )
        .timeout(const Duration(minutes: 3));
    _decodeResponse(response);
  }

  Future<void> _deleteEditQuietly(
    http.Client client,
    String packageName,
    String editId,
  ) async {
    try {
      final uri = Uri.parse(
        '$_base/applications/${Uri.encodeComponent(packageName)}/edits/'
        '${Uri.encodeComponent(editId)}',
      );
      await client.delete(uri).timeout(const Duration(minutes: 1));
    } catch (_) {
      // La edición caduca automáticamente; el borrado es una limpieza de cortesía.
    }
  }

  Map<String, Object?> _decodeResponse(http.Response response) {
    Object? decoded;
    if (response.body.trim().isNotEmpty) {
      try {
        decoded = jsonDecode(response.body);
      } on FormatException {
        decoded = null;
      }
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      String message = response.body.trim();
      String? reason;
      if (decoded is Map) {
        final error = decoded['error'];
        if (error is Map) {
          message = (error['message'] as String?) ?? message;
          final errors = error['errors'];
          if (errors is List && errors.isNotEmpty && errors.first is Map) {
            reason = (errors.first as Map)['reason'] as String?;
          }
          reason ??= error['status'] as String?;
        }
      }
      throw GooglePlayApiException(
        statusCode: response.statusCode,
        message: message.isEmpty ? 'Respuesta sin detalle.' : message,
        reason: reason,
      );
    }

    if (decoded == null) return <String, Object?>{};
    if (decoded is! Map) {
      throw const FormatException('Google Play devolvió una respuesta inesperada.');
    }
    return decoded.cast<String, Object?>();
  }
}

class _FileUploadRequest extends http.BaseRequest {
  _FileUploadRequest(super.method, super.url, this.file) {
    contentLength = file.lengthSync();
  }

  final File file;

  @override
  http.ByteStream finalize() {
    super.finalize();
    return http.ByteStream(file.openRead());
  }
}
