# Configuración local de Firebase

FlowCash no guarda credenciales de Firebase en Git. Estos archivos se generan o descargan para cada entorno y están excluidos por `.gitignore`:

- `android/app/google-services.json`: en Firebase Console, abre **Configuración del proyecto → Tus apps → Android** y descarga el archivo de configuración.
- `lib/firebase_options.dart`: desde la raíz del proyecto, ejecuta `flutterfire configure --project=flowcash-88543 --platforms=android`.

El archivo `.env.example` enumera identificadores de configuración sin valores. La app Flutter usa el archivo local generado por FlutterFire; no carga estos identificadores desde un `.env`.

Para volver a configurar Firebase en otra máquina, instala e inicia sesión en Firebase CLI, activa FlutterFire CLI y ejecuta el comando anterior. No copies `google-services.json` ni `firebase_options.dart` al repositorio.
