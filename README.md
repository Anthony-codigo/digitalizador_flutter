# Digitalizador Flutter 📸📄

Aplicación móvil desarrollada en Flutter para la digitalización automática de documentos. Permite capturar imágenes, procesarlas localmente y exportar los datos extraídos a la nube de Google.

## ✨ Características principaless
- **Captura y Edición:** Selección desde cámara/galería con recorte y compresión (optimizado a ≤ 100 KB).
- **OCR Local:** Extracción de texto utilizando **Google ML Kit** directamente en el dispositivo (sin costos de API Cloud).
- **Integración con Google Cloud:** - Subida automática de imágenes a **Google Drive**.
  - Registro de datos extraídos en **Google Sheets** (una fila por línea detectada).
- **Persistencia:** Guarda automáticamente los IDs de carpetas y hojas mediante `SharedPreferences`.

## 🏗️ Arquitectura del Proyecto
El proyecto sigue una estructura de **Clean Architecture** simplificada para facilitar el mantenimiento:

- `lib/domain`: Entidades y casos de uso (Lógica de negocio).
- `lib/data`: Datasources (Drive, Sheets, OCR) e implementaciones de repositorios.
- `lib/presentation`: UI (Páginas, ViewModels y Widgets).
- `lib/core`: Constantes y utilidades globales.

## 🚀 Instalación y Configuración

### Requisitos previos
- Flutter SDK (Canal estable)
- JDK 17
- Una cuenta de Google Cloud Console con las APIs de Drive y Sheets activadas.

### Configuración de Google Cloud
1. Crea un proyecto en [Google Cloud Console](https://console.cloud.google.com/).
2. Configura la **Pantalla de consentimiento OAuth** (Usuarios externos).
3. Habilita las APIs: **Google Drive API** y **Google Sheets API**.
4. Crea credenciales de **ID de cliente OAuth 2.0**:
   - **Android:** Registra tu SHA-1 (debug y/o release).
   - **Web:** Obtén el `client_id` para usarlo como `serverClientId`.

### Configuración del código
Actualiza tu ID de cliente en `lib/core/constants/app_constants.dart`:
```dart
static const String googleServerClientId = 'TU_CLIENTE_WEB.apps.googleusercontent.com';