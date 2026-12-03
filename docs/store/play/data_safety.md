# Seguridad de los datos (Google Play) — borrador

Borrador para Play Console → Contenido de la app → Seguridad de los datos. Sale de lo que la app y el backend recogen hoy (`backend/src/legal/documentos.js`, política `VERSION_LEGAL` 2026-12-01.2, y el código de la app). **Revisarlo con la política antes de enviarlo**: si cambia una integración, cambia el formulario.

Definiciones de Google que importan aquí:
- **Recopilar** = el dato sale del teléfono (a nuestro servidor o a un SDK de terceros).
- Lo que se procesa **solo en el teléfono** no se declara como recopilado.
- **Compartir** = transferir a un tercero. Los encargados que tratan datos por nuestra cuenta (Railway, Supabase, Brevo, Firebase) **no** cuentan como compartir. Payphone recibe los datos de la tarjeta directamente del usuario en su página, no desde la app.

## Preguntas generales

| Pregunta | Respuesta |
|---|---|
| ¿La app recopila o comparte alguno de los tipos de datos requeridos? | Sí |
| ¿Todos los datos se encriptan en tránsito? | Sí (HTTPS obligatorio en release; Firebase y Payphone usan TLS) |
| ¿Ofreces una forma de solicitar que se borren los datos? | Sí: en la app (Perfil → Privacidad y datos → Eliminar mi cuenta) y en la web `<servidor>/legal/eliminar-cuenta` |
| ¿Cumple la Política de Familias? | No aplica (no dirigida a menores) |
| ¿Validación independiente de seguridad (MASA)? | No |

## Datos recopilados

| Categoría (Play) | Tipo | ¿Recopilado? | ¿Compartido? | ¿Opcional? | Finalidades | Origen en el sistema |
|---|---|---|---|---|---|---|
| Información personal | Nombre | Sí | No | No | Funcionalidad de la app, Administración de la cuenta | Registro (nombres, apellidos); Google lo entrega al ingresar con Google |
| Información personal | Dirección de correo | Sí | No | No | Funcionalidad, Administración de la cuenta, Comunicaciones (códigos OTP por correo) | Registro; Google |
| Información personal | ID de usuario | Sí | No | No | Administración de la cuenta | Cédula/RUC/pasaporte; identificador de la cuenta de Google |
| Información personal | Número de teléfono | Sí | No | **Sí** | Funcionalidad de la app | Registro / Perfil (opcional) |
| Información financiera | Historial de compras | Sí | No | No | Funcionalidad de la app | Pedidos, montos, método y estado de pago, referencia de Payphone |
| Información financiera | Info. de pago (tarjeta) | **No** | — | — | — | La tarjeta se escribe en la página de Payphone; SaborHub solo recibe número de transacción, código de autorización, monto y resultado |
| Fotos y videos | Fotos | Sí | No | **Sí** | Funcionalidad de la app (foto de perfil) | Perfil → foto (JPEG 512 px, `PUT /perfil/foto`) |
| Ubicación | Aproximada | **No** | — | — | — | Permiso `ACCESS_COARSE_LOCATION`, opcional. Se usa solo en el teléfono para ordenar y elegir el local más cercano; no se guarda ni se envía |
| Ubicación | Precisa | **No** | — | — | — | Permiso `ACCESS_FINE_LOCATION`, opcional (desde Android 12 el usuario elige precisa o aproximada; la app funciona con cualquiera o sin ninguna). Lectura breve (hasta ~10 s, solo con la app abierta) para mostrar la distancia exacta; se trata solo en el teléfono, no se guarda, no se envía ni se comparte |
| Actividad en la app | Otras acciones (carrito) | Sí | No | No | Funcionalidad de la app | Carrito guardado en la cuenta (`PUT /carrito`) |
| Información y rendimiento de la app | Registros de fallos | Sí | No | **Sí** (interruptor en Privacidad y datos) | Analíticas (diagnóstico de fallos) | Firebase Crashlytics: modelo y sistema, versión, pantalla (`ruta`), `sucursal_id`, traza; sin nombre, correo ni pedidos |
| Información y rendimiento de la app | Diagnóstico | Sí | No | No | Funcionalidad de la app, Prevención de fraudes y seguridad | Registros del servidor (IP, fecha y hora de las solicitudes) |
| Identificadores del dispositivo u otros | ID del dispositivo u otros | Sí | No | **Sí** | Funcionalidad de la app (avisos) ; Prevención de fraudes y seguridad (credencial biométrica) | Token de FCM (solo si se permiten las notificaciones); ID aleatorio de instalación de Crashlytics; credencial del ingreso con huella (guardada como hash) |

No se recopilan: datos de salud, biométricos (la huella o el rostro no salen del teléfono), contactos, mensajes, archivos, calendario, audio, historial web, publicidad ni ubicación (la aproximada y la precisa se tratan solo en el teléfono; ver filas de Ubicación).

## Notas para el formulario

- **Ingreso con Google**: Google entrega nombre, correo y un identificador; ya están declarados en Información personal.
- **Firebase Remote Config** no recibe datos personales (solo descarga configuración).
- **Tipografía (Google Fonts)**: la app descarga la fuente desde servidores de Google, que pueden registrar la IP. Hoy no se declara como recopilación propia; para evitarlo del todo se puede empaquetar Inter en `assets/` (pendiente opcional).
- **Retención**: cuenta hasta su eliminación; pedidos y pagos se conservan **anonimizados** por obligación tributaria (declararlo así en la pregunta de eliminación: «algunos datos se conservan por motivos legales»).
- **URL de la política de privacidad**: `<servidor>/legal/privacidad`.
- **URL de eliminación de cuenta**: `<servidor>/legal/eliminar-cuenta`.
