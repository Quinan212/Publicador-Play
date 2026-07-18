# Maillet Play Publisher

Aplicación Flutter para Windows que compila proyectos Flutter Android y publica sus AAB mediante Google Play Developer API.

## Versión

- Aplicación: `1.0.0`
- Build: `1`
- Plataforma: Windows x64
- Package Dart: `maillet_play_publisher`

## Funciones implementadas

- Perfiles ilimitados de proyectos Flutter; adecuada para administrar 13 o más proyectos.
- Perfil inicial de **Correlativas**:
  - Ruta: `C:\Users\alanm\Desktop\StudioProjects\Correlativas`
  - Package: `ar.maillet.correlativas_historia`
  - Canal: `production`
  - Estado: `completed`
  - `--no-tree-shake-icons` activado.
- Importación de una cuenta de servicio JSON.
- Almacenamiento de la credencial mediante `flutter_secure_storage` en Windows.
- Consulta del mayor `versionCode` existente en Google Play.
- Regla de versionado:
  - remoto 758 + local 758 → compila 759;
  - remoto 758 + local 759 → reutiliza 759.
- Ejecución directa de `flutter pub get` y `flutter build appbundle` sin PowerShell intermedio.
- Soporte para flavor, `--dart-define`, argumentos adicionales y ruta AAB personalizada.
- Actualización opcional del `pubspec.yaml` después de una compilación correcta.
- Publicación con el flujo oficial de ediciones:
  1. crear edit;
  2. subir AAB;
  3. actualizar track;
  4. confirmar edit.
- Reenvío del AAB existente sin recompilar.
- Confirmación escrita `PUBLICAR` cuando el canal es `production`.
- Consola integrada con salida estándar y errores separados.
- Cancelación del árbol de procesos Flutter/Gradle en Windows.
- Historial local de las últimas 250 operaciones.
- Importación y exportación de perfiles sin incluir credenciales.
- Generación de ZIP portable y, opcionalmente, instalador EXE con Inno Setup.

## Seguridad

La credencial JSON no forma parte del ejecutable, del repositorio ni de las exportaciones de perfiles. Se importa en la primera ejecución y se guarda mediante el almacenamiento seguro del sistema.

No agregue archivos de cuenta de servicio al proyecto, GitHub ni carpetas sincronizadas públicamente.

## Crear el proyecto

Desde la carpeta que contiene `CREAR_PROYECTO_COMPLETO.ps1`:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\CREAR_PROYECTO_COMPLETO.ps1
```

Para crear y compilar el release:

```powershell
.\CREAR_PROYECTO_COMPLETO.ps1 -BuildRelease
```

Para intentar generar también el instalador EXE, con Inno Setup 6 instalado:

```powershell
.\CREAR_PROYECTO_COMPLETO.ps1 -BuildRelease -CreateInstaller
```

## Ejecutar en desarrollo

```powershell
cd C:\Users\alanm\Desktop\StudioProjects\MailletPlayPublisher
flutter run -d windows
```

## Compilar manualmente

```powershell
flutter pub get
flutter analyze
flutter test
flutter build windows --release
```

El ejecutable queda normalmente en:

```text
build\windows\x64\runner\Release\maillet_play_publisher.exe
```

## Primera ejecución

1. Abrir **Configuración**.
2. Pulsar **Administrar credencial**.
3. Importar el JSON de la cuenta de servicio que ya tiene permisos en Play Console.
4. Seleccionar **Correlativas**.
5. Ejecutar **Probar entorno**.
6. Agregar los otros proyectos desde **Agregar proyecto**.
7. Usar **Compilar y publicar** cuando una versión esté probada.

## Permisos de red

Una aplicación Win32 de escritorio no requiere declarar un permiso Android ni una capacidad UWP para usar Internet. El firewall de Windows puede mostrar una solicitud según la política del equipo. El instalador incluido genera una aplicación Win32 tradicional, sin sandbox MSIX.

## Dependencias principales

- `flutter_secure_storage`: credencial cifrada del usuario.
- `googleapis_auth`: autenticación OAuth 2.0 con cuenta de servicio.
- `http`: llamadas REST y carga por streaming del AAB.
- `file_picker`: selección de proyectos y credenciales.
- `path_provider`: almacenamiento de perfiles e historial en AppData.

## Ubicación de datos

Los perfiles e historial se guardan bajo el directorio de soporte de la aplicación en el usuario de Windows. La credencial se almacena por separado mediante el backend seguro de Windows.

## Limitaciones deliberadas

- La aplicación no crea cuentas de servicio ni concede permisos en Play Console.
- Google puede bloquear una publicación por declaraciones pendientes, revisión, políticas o publicación gestionada.
- El botón de producción realiza una publicación real. La confirmación escrita reduce ejecuciones accidentales.
- Cada proyecto debe compilar correctamente por separado antes de automatizar su publicación.
