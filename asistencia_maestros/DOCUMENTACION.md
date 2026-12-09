# Control de asistencia de maestros — Prototipo

Universidad Politécnica. Documento vivo: se actualiza conforme avanza la app.

## 1. Objetivo

Digitalizar el recorrido que hoy hace el prefecto en papel: revisar en cada aula si el maestro está presente a la hora de su clase y registrar asistencia, retardo o falta.

## 2. Alcance del prototipo

- **Sin base de datos completa.** Los datos viven en memoria y se pierden al cerrar la app.
- **Los maestros y sus horarios son de solo lectura.** En la versión final vendrán de una base de datos externa que la app no puede editar; por eso no hay opciones para agregar, editar ni eliminar maestros. Para las pruebas la app carga maestros y horarios de ejemplo al iniciar.
- **Sin cuentas de usuario.** Cualquier persona con acceso al equipo puede usar la app. Esto puede cambiar en el futuro por temas de seguridad.
- Un solo turno (matutino, de 8:00 a 16:00), por lo que el turno no se muestra ni se define en ninguna parte.
- Funciona en laptop, tablet y teléfono (el diseño se adapta al ancho de la pantalla).

## 3. Reglas de negocio

### 3.1 Estado automático con el reloj

No existe el estado "pendiente". Cuando empieza una clase, el maestro se da por **asistiendo** y el reloj va cambiando su estado mientras el prefecto no lo confirme:

| Minutos desde que empezó la clase | Estado   | Color            |
| --------------------------------- | -------- | ---------------- |
| 0 a 9                             | Presente | Verde            |
| 10 a 15                           | Retardo  | Amarillo/naranja |
| 16 o más                          | Falta    | Rojo             |

Razón: si el maestro está en un laboratorio fuera del edificio de aulas, el prefecto puede tardar en llegar a marcarlo.

### 3.2 Confirmación del prefecto

- El prefecto elige **Presente**, **Falta** o **Retardo** y pulsa **Confirmar asistencia**. Al confirmar, el estado queda fijo y el reloj ya no lo cambia.
- Se puede volver a abrir y pulsar **Actualizar asistencia** para corregir un error.
- Se registra solo la clase actual.

### 3.3 Aulas y laboratorios

- Hay 18 aulas (Aula 1 a Aula 18) y 8 laboratorios (Laboratorio 1 a Laboratorio 8).
- Los laboratorios no tienen horario fijo: no se sabe qué día ni a qué hora irá un maestro. Si el maestro no está en su aula, lo más probable es que esté en un laboratorio o en un evento.
- Por eso, en el panel del maestro hay una lista **¿Asistió a un laboratorio?** (Ninguno, Laboratorio 1 a 8), aparte de la asistencia principal. Al elegir un laboratorio el estado pasa a Presente, y la tarjeta del maestro muestra el laboratorio.

### 3.4 Otras reglas

- Las comisiones (eventos extraordinarios) las registra el coordinador, no el prefecto; se descuentan de retardos o faltas.
- Reporte impreso: contenido por definir.

## 4. Tecnología y arquitectura

- Flutter (Dart), Material 3 en tema oscuro.
- Patrón **MVVM** con `ChangeNotifier`, sin paquetes externos.

```
lib/
├── main.dart
├── models/        Maestro, BloqueClase, RegistroAsistencia
├── data/          MaestrosRepository, AsistenciaRepository (en memoria)
├── services/      RelojService
├── viewmodels/    AsistenciaViewModel
├── views/         pantalla, tarjeta, panel, reloj
└── utils/         horario, estado_ui
```

| Capa      | Archivo                                | Responsabilidad                                                                                                                         |
| --------- | -------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------- |
| Modelo    | `models/maestro.dart`                  | Un maestro: id y nombre                                                                                                                 |
| Modelo    | `models/bloque_clase.dart`             | Una clase del horario: maestro, día (1 a 5), hora (0 a 7) y aula (1 a 18)                                                               |
| Modelo    | `models/registro_asistencia.dart`      | Estado confirmado (presente, retardo, falta), laboratorio y nota                                                                        |
| Datos     | `data/maestros_repository.dart`        | Maestros y horarios de ejemplo, solo lectura                                                                                            |
| Datos     | `data/asistencia_repository.dart`      | Asistencias confirmadas, por maestro, día y hora                                                                                        |
| Servicio  | `services/reloj_service.dart`          | Hora de la app; permite simular otra fecha y hora para pruebas                                                                          |
| ViewModel | `viewmodels/asistencia_viewmodel.dart` | Clase actual y estado de cada maestro, conteos, confirmación. Revisa la hora cada segundo y avisa a la pantalla cuando cambia el minuto |
| Vista     | `views/asistencia_page.dart`           | Pantalla única: encabezado, cuadrícula de maestros, resumen y panel                                                                     |
| Vista     | `views/tarjeta_maestro.dart`           | Tarjeta de un maestro                                                                                                                   |
| Vista     | `views/panel_maestro.dart`             | Horario del día y formulario de asistencia                                                                                              |
| Vista     | `views/detalle_maestro_page.dart`      | El mismo panel, en página propia, para pantallas angostas                                                                               |
| Vista     | `views/reloj.dart`                     | Reloj en vivo; al tocarlo se simula otra hora                                                                                           |
| Utilidad  | `utils/horario.dart`                   | Estructura del turno, bloque de una hora, formatos de hora y fecha                                                                      |
| Utilidad  | `utils/estado_ui.dart`                 | Colores e íconos por estado y regla de tiempo (0–9, 10–15, 16+)                                                                         |

## 5. Pantalla única: Asistencia por maestro

Antes eran dos pantallas (selección de maestros y asistencia); ahora son una sola, con el panel del maestro al lado.

**Encabezado:** ícono, "Control de asistencia", "Universidad Politécnica" y el reloj con hora, día y fecha. Sin turno, sin cuenta de usuario.

**Cuadrícula de maestros:**

- Cada tarjeta muestra ícono, nombre, **aula y horario de la clase actual** ("Aula 3 · 9:00–10:00") y el estado (Presente, Retardo, Falta). Sin materia.
- Si no tiene clase en este momento (fin de semana, fuera del turno o hora libre): "No tiene clase ahora" y estado "Sin clase".
- Si se registró un laboratorio, aparece en la tarjeta.
- Sin barra de búsqueda ni filtro por estado: son pocos maestros.
- **Un clic** resalta la tarjeta. **Doble clic** abre el horario del maestro en el panel de la derecha.

**Resumen (parte de abajo):** cuántos maestros están Presentes, con Falta, con Retardo y Sin clase en este momento.

**Panel del maestro:**

- Nombre y si la asistencia está confirmada, sin confirmar o sin clase.
- Horario de hoy: cada clase con su hora y aula, la actual marcada como AHORA y las pasadas con su estado.
- Asistencia de la clase actual: botones Presente / Falta / Retardo.
- Lista de laboratorios y nota opcional.
- Botón **Confirmar asistencia**.

**Pantallas angostas (teléfono):** el panel no cabe al lado, así que un toque sobre el maestro lo abre en su propia página.

**Pruebas fuera de horario:** como las clases solo existen de lunes a viernes de 8:00 a 16:00, al tocar el reloj se puede simular otra fecha y hora (aparece "Hora simulada"). Es solo una ayuda del prototipo.

## 6. Cómo ejecutar

1. `flutter create asistencia` y borrar el contenido de `lib/`.
2. Copiar la carpeta `lib/` de este proyecto.
3. `flutter run` (laptop, tablet o teléfono). No se necesitan paquetes adicionales.

## 7. Decisiones tomadas

- Una sola pantalla con panel lateral, siguiendo los bocetos.
- Los maestros no se pueden agregar ni editar desde la app (base de datos externa).
- Sin estado "pendiente": el estado lo marca el reloj hasta que el prefecto confirma.
- Estructura del turno como supuesto: 8 bloques de 60 minutos. Se cambia en un solo lugar (`utils/horario.dart`).
- Sin autenticación en el prototipo.

## 8. Pendientes por confirmar

- Estructura exacta de las horas del turno (los bocetos muestran bloques de 50 minutos, por ejemplo 8:50–9:40; la app usa bloques de 60).
- Auditoría de correcciones (guardar quién y cuándo corrigió una asistencia).
- Cómo llegarán los maestros y horarios desde la base de datos externa.
- Reporte imprimible y su contenido.
- Registro de comisiones (coordinador) y su color.
- Seguridad: inicio de sesión en una versión futura.
