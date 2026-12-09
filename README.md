![Logo de Asistencia Maestros](icon.png)

# Asistencia Maestros

Aplicación para tablet que digitaliza el control de asistencia de los profesores de la universidad. Reemplaza el recorrido en papel que hace el prefecto por una tabla de salones y horas en la que se marca la asistencia con un toque.

## Qué es

Asistencia Maestros es una aplicación desarrollada con Flutter para tabletas de 10 pulgadas, a pantalla completa. Muestra el horario del turno matutino (8:00 a 16:00) como una tabla de salones por hora, con una hoja por día de lunes a viernes.

El prefecto toca el bloque de hora y salón para registrar que el profesor llegó. El sistema aplica las reglas de puntualidad y colorea cada bloque según el resultado.

| Estado     | Regla                                                    | Color              |
| ---------- | -------------------------------------------------------- | ------------------ |
| Asistencia | Se marca dentro de los primeros 10 minutos               | Verde              |
| Retardo    | Se marca entre el minuto 10 y el 15                      | Amarillo o naranja |
| Falta      | No asiste o llega después del minuto 15                  | Rojo               |
| Comisión   | Evento extraordinario; se descuenta de retardos o faltas | Por definir        |

Otras funciones:

- Un bloque sin clase asignada aparece deshabilitado.
- Mantener presionado un bloque marcado permite corregir un error. Si la corrección ocurre dentro de los primeros 15 minutos de la clase, se guarda una auditoría.
- Un espacio vacío se convierte en falta cuando el prefecto termina de recorrer las aulas.
- El reporte de maestros se podrá imprimir (contenido por definir).

## Por qué esta idea y no otra

La primera idea fue un generador de horarios. Se cambió porque el horario de cada grupo y salón ya existe y lo fija rectoría, así que generarlo no resolvía un problema real.

El problema real es que la asistencia se registra hoy en hojas impresas desde Excel, que el prefecto llena a mano. Eso es lento, se presta a errores y dificulta hacer reportes. Digitalizar ese proceso existente es útil desde el primer día y no obliga a cambiar la forma de trabajar.

## Prerrequisitos

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (canal estable) con Dart incluido.
- Android Studio, para el SDK de Android y el emulador.
- Visual Studio Code con las extensiones de Flutter y Dart (opcional).
- Git.
- Para probar en dispositivo: una tablet Android con la depuración USB activada, o un emulador de tablet de 10 pulgadas.
- Para Windows: Visual Studio con la carga de trabajo "Desarrollo para el escritorio con C++".

Para comprobar que todo está bien:

```bash
flutter doctor
```

## Cómo instalarla

### Android

1. Abre la sección **Releases** de este repositorio y descarga el archivo `.apk` más reciente, o usa el enlace directo:
   `https://github.com/thylopsis/u-a/releases/latest/download/asistencia_maestros.apk`
2. Cópialo a la tablet.
3. Ábrelo y permite la instalación de aplicaciones de origen desconocido si el sistema lo pide.
4. Abre la aplicación **Asistencia**.

### Windows

La aplicación también puede ejecutarse en Windows. Consulta la sección **Cómo desarrollar** (`flutter run -d windows`).

### iOS

No está disponible por ahora. El diseño y las pruebas se hacen para Android y Windows.

## Cómo funciona

1. Al abrir la aplicación se carga un conjunto de datos de ejemplo (profesores, salones y horarios).
2. La primera pantalla permite seleccionar al profesor.
3. En la tabla del día, el prefecto toca el bloque de hora y salón del profesor para confirmar su asistencia.
4. Si pasan 10 minutos sin confirmar, el bloque se marca como retardo; después de 15, como falta.
5. Una pulsación larga sobre un bloque ya marcado permite corregirlo.
6. Al terminar el recorrido, los espacios vacíos se registran como falta.

**Estado del proyecto:** es un prototipo. No usa una base de datos externa; los datos se crean dentro de la aplicación y se reinician al cerrarla. La versión final contemplará una base de datos.

## Stack tecnológico

### De la app

| Capa         | Tecnología                                  |
| ------------ | ------------------------------------------- |
| Interfaz     | Flutter con Material 3 (tema oscuro)        |
| Lenguaje     | Dart                                        |
| Arquitectura | MVVM                                        |
| Datos        | Repositorio en memoria con datos de ejemplo |
| Plataformas  | Android (tablet de 10 pulgadas) y Windows   |

Estructura de `lib/`:

```
lib/
├── data/         repositorios y datos de ejemplo
├── models/       clases del dominio
├── services/     lógica de apoyo
├── utils/        utilidades
├── viewmodels/   estado y lógica de cada pantalla
├── views/        pantallas y widgets
└── main.dart     punto de entrada
```

### Del desarrollo

- Visual Studio Code y Android Studio como entornos de trabajo.
- Git y GitHub para el control de versiones.
- GitHub Actions para generar el release automático del APK.

## Cómo desarrollar

```bash
git clone https://github.com/thylopsis/u-a.git
cd u-a
flutter pub get
flutter run
```

Para elegir el destino:

```bash
flutter devices
flutter run -d windows        # escritorio
flutter run -d <id_del_dispositivo>   # tablet o emulador Android
```

Mientras la app está corriendo, `r` recarga los cambios y `R` reinicia la aplicación.

## Cómo compilar

### Manualmente

```bash
flutter build apk --release
```

El archivo queda en `build/app/outputs/flutter-apk/app-release.apk`.

### Automáticamente

Cada vez que se hace push a `main`, el workflow de `.github/workflows/release.yml` compila la aplicación y publica un release con el APK. El archivo más reciente siempre está en:

```
https://github.com/thylopsis/u-a/releases/latest/download/asistencia_maestros.apk
```

## Licencia

Proyecto académico.
