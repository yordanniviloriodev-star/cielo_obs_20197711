# 🌠 cielo_obs_20197711: Observaciones del Cielo RD

App móvil (Android) para registrar **sin internet** fenómenos visibles en el cielo de República Dominicana: halos solares, nubes lenticulares, fases lunares, lluvias de meteoros, satélites, aves migratorias, etc.

**Autor:** Yordanni Vilorio Jiminian · **Matrícula:** 2019-7711
**Asignatura:** Introducción al Desarrollo de Aplicaciones Móviles (TDS-011), ITLA

---

## ✨ Funcionalidades

| Requisito | Cómo se cumple |
|---|---|
| Registro de observaciones | Título, fecha/hora, GPS (opcional), ubicación en texto, duración (seg/min), categoría, condiciones del cielo, dirección y altura en el cielo, descripción, foto y nota de voz |
| Registro rápido en campo | Chips de "Registro rápido" (un toque llena título y categoría). Solo el título es obligatorio |
| Sin GPS | Campo de texto para sector/municipio/provincia |
| Listado con filtros | Búsqueda por texto + filtros por **rango de fechas**, **categoría** y **lugar** |
| Detalle | Todos los datos, foto (con zoom), reproductor de la nota de voz y **mapa básico offline** con el punto GPS |
| Acerca de | Foto, nombre, apellido, matrícula y frase motivadora (editables) |
| Seguridad | Botón **Borrar Todo**: borra el archivo de la base de datos, todas las fotos, audios y la caché. Pide escribir `BORRAR` para evitar accidentes |
| Diseño | Tema noche (azul + dorado) y día (celeste), íconos de luna, estrellas y nubes |
| Ícono | Incluye el nombre de la app y la matrícula: `cielo_obs_20197711` |
| Offline | La versión release **no declara el permiso INTERNET**: es imposible que use la red |
| Extra opcional | Compartir una observación como JSON + foto (hoja de compartir de Android) |

## 🧰 Tecnología

- **Flutter** (canal stable, Dart ≥ 3.6), **Android minSdk 24** (Android 7.0+)
- Librerías:

| Paquete | Uso |
|---|---|
| `sqflite` | Base de datos local SQLite |
| `path`, `path_provider` | Rutas y carpetas privadas de la app |
| `image_picker` | Cámara / galería |
| `geolocator` | GPS (funciona por satélite, sin internet) |
| `record` | Grabar notas de voz (AAC `.m4a`) |
| `audioplayers` | Reproducir notas de voz |
| `share_plus` | (Opcional) compartir JSON |
| `flutter_localizations` | Calendario y reloj en español |

## 📂 Estructura del código

```
lib/
├── main.dart                 # Punto de entrada, temas e idioma
├── estado.dart               # Estado global simple (tema y "datos cambiaron")
├── theme.dart                # Paleta noche/día
├── models/                   # Observacion, Perfil, Filtros (clases de datos)
├── data/db_helper.dart       # SQLite: crear tablas, CRUD, filtros, borrar todo
├── services/
│   ├── media_service.dart    # Fotos/audios en almacenamiento interno
│   └── location_service.dart # Permisos y lectura del GPS
├── screens/                  # Home, Lista, Formulario, Detalle, Acerca de, Editar perfil
├── widgets/                  # Mapa offline, grabadora/reproductor, filtros, Borrar Todo, cielo
└── utils/                    # Constantes (categorías...) y formato de fechas
```

## 🗄️ Base de datos (SQLite)

Archivo `cielo_obs.db` en la carpeta privada de la app.

**Tabla `observacion`:** `id` (PK autoincrement), `titulo`, `fecha_hora` (ISO-8601), `lat`, `lng`, `ubicacion_texto`, `duracion_seg`, `categoria`, `condiciones_cielo`, `direccion`, `altura`, `descripcion`, `foto_path`, `audio_path`, `creado_en`.
Índices en `fecha_hora` y `categoria` para que los filtros sean rápidos.

**Tabla `perfil`** (un registro, `id = 1`): `nombre`, `apellido`, `matricula`, `foto_path`, `frase`.

Las fotos y audios **no** se guardan dentro de la base: se guardan como archivos en `documentos/media/` y la base guarda solo la **ruta**. Así la base se mantiene pequeña y rápida.

## ▶️ Ejecutar en la PC (Android Studio)

```bash
# 1. Dentro de la carpeta del proyecto, generar lo que falta de Android
#    (no sobrescribe el manifest ni los íconos que ya vienen)
flutter create --platforms=android --org com.yordanni --project-name cielo_obs_20197711 .

# 2. En android/app/build.gradle.kts cambiar:
#    minSdk = flutter.minSdkVersion   ->   minSdk = 24

# 3. Descargar librerías, probar y ejecutar
flutter pub get
flutter test
flutter run
```

## 📦 Generar el APK

**Opción A, local:**
```bash
flutter build apk --release
# Resultado: build/app/outputs/flutter-apk/app-release.apk
```

**Opción B, automática con GitHub Actions** (incluida en `.github/workflows/build-apk.yml`):
1. Sube el proyecto a un repositorio llamado `cielo_obs_20197711`.
2. En cada `push` a `main`, GitHub compila el APK y lo publica en *Releases*.
3. Enlace fijo de descarga (el mismo del QR):
   `https://github.com/yordanniviloriodev-star/cielo_obs_20197711/releases/latest/download/cielo_obs_20197711.apk`

## 📱 Guía rápida de uso

1. **Nueva observación** (botón dorado) → toca un atajo de *Registro rápido* o escribe el título.
2. Toca **Capturar GPS** (o escribe la ubicación si no hay señal).
3. Elige condiciones, dirección, altura; añade foto y/o nota de voz → **Guardar**.
4. En la lista usa la 🔍 búsqueda o el botón de **filtros** (fecha, categoría, lugar).
5. Toca una observación para ver el **detalle**, escuchar el audio y ver el **mapa**.
6. Al terminar la jornada: **Acerca de → Borrar Todo** (o menú ⋮ → Borrar Todo).

## ✅ Cómo comprobar que funciona offline

1. Activa **modo avión** en el teléfono.
2. Crea observaciones con foto, audio y GPS (el GPS funciona en modo avión si la ubicación está encendida).
3. Usa filtros, el detalle y el mapa: todo funciona porque nada depende de la red.

## 🔐 Seguridad y privacidad

- Todo se guarda en el **almacenamiento interno privado** de la app (otras apps no pueden leerlo).
- No hay permiso de internet: los datos nunca salen del teléfono, salvo que el usuario use *Compartir*.
- **Borrar Todo** elimina el archivo `.db`, la carpeta `media/` y la caché temporal.
- Las consultas SQL usan parámetros `?` (evita inyección SQL).
