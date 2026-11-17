# DERCAS — Sabor Politécnico (LogRod): sistema de pedidos del restaurante universitario

6 de noviembre de 2026

## 1. Introducción

| Campo | Detalle |
| --- | --- |
| Proyecto | Sabor Politécnico (repositorios logrod_backend, SaborPolitecnico-App y SaborpolitecnicoAdmin) |
| Tipo de documento | DERCAS — Documento de Especificaciones, Requerimientos y Criterios de Aceptación de Software |
| Versión del documento | 1.0 |
| Fuente | Código fuente del backend y de la app móvil (julio–noviembre 2026) |

### 1.1 Propósito

Este documento especifica los requerimientos funcionales y no funcionales de Sabor Politécnico y los criterios para aceptar el software. Se elaboró a partir del código ya construido, por lo que describe lo que el sistema hace hoy y marca lo que falta validar.

### 1.2 Alcance del producto

Sabor Politécnico digitaliza la venta de comida del restaurante universitario:

**catálogo → carrito → pedido → preparación en cocina → entrega → pago → historial y estadísticas.**

La versión actual atiende a la comunidad universitaria (estudiantes, docentes, personal administrativo) y a personas externas como clientes, y a cinco perfiles de personal: administrador, empleado, cajero, cocinero y mesero. Se entrega en tres piezas sobre una API REST Express y una base de datos PostgreSQL:

- **App móvil** (Flutter, Android e iOS) para los **clientes**: catálogo, carrito, pedidos, pagos y perfil.
- **Módulo de administración web** (repositorio `SaborpolitecnicoAdmin`) para el **personal**: pedidos, cocina, caja, catálogo, usuarios y reportes. **Por construir.**
- **Backend** (`logrod_backend`): la API que usan ambos.

El antiguo frontend web `logrod_frontend` (Angular) **ya no se usa** (decisión del 16-11-2026): los clientes compran solo desde la app y el personal trabaja en el módulo de administración.

### 1.3 Definiciones, acrónimos y abreviaturas

| Término | Definición |
| --- | --- |
| Cliente | Persona que compra en el restaurante: Estudiante, Docente, Personal Administrativo o Persona externa. |
| Empleado | Personal del restaurante; su cargo define el rol (admin, cajero, cocinero, mesero o empleado). |
| Pedido | Solicitud de uno o más productos, con fecha, hora, modalidad y estado. |
| Detalle de pedido | Línea del pedido: producto, cantidad, precio unitario y subtotal. |
| Modalidad | Forma de atención del pedido: presencial o en línea. |
| Pago | Registro único por pedido con valor, método (efectivo, tarjeta, transferencia) y estado. |
| OTP | Código de un solo uso de 6 dígitos enviado por correo; vence a los 15 minutos. |
| JWT | JSON Web Token; credencial firmada. Validez: 20 minutos para clientes y 8 horas para el personal, fija desde el inicio de sesión. |
| RF / RNF / RN / CA | Requerimiento funcional / no funcional / regla de negocio / criterio de aceptación. |

### 1.4 Referencias

- Repositorio logrod_backend (Express 5, Sequelize 6, PostgreSQL).
- Repositorio SaborPolitecnico-App (Flutter; app móvil del cliente).
- Repositorio SaborpolitecnicoAdmin (módulo de administración web del personal; por construir).
- Repositorio logrod_frontend (Angular): **descontinuado**; solo como referencia histórica de las pantallas del personal y de los colores de marca.
- ISO/IEC/IEEE 29148 — Especificación de requerimientos de software.
- ISO/IEC 25010 — Modelo de calidad del producto de software.

## 2. Descripción general del sistema

### 2.1 Perspectiva del producto

Sabor Politécnico reemplaza la toma de pedidos manual del restaurante por un flujo digital. El cliente arma su pedido desde el catálogo y lo sigue en tiempo real. El personal lo confirma, lo prepara, lo entrega y registra el pago desde un panel administrativo.

### 2.2 Interesados y perfiles de usuario

El rol del cliente se asigna al iniciar sesión. El rol del personal se deriva del campo cargo del empleado.

| Rol | Quién es | Qué puede hacer |
| --- | --- | --- |
| cliente | Estudiante, Docente, Personal Administrativo o Persona externa | Registrarse, ver catálogo, crear pedidos, seguirlos, pagarlos en línea y editar su perfil (no puede cancelarlos una vez hechos) |
| admin | Empleado con cargo admin o administrador | Todo: productos, categorías, usuarios, pedidos, pagos, estadísticas y eliminaciones |
| cajero | Empleado con cargo cajero | Pedidos, pagos, productos, categorías, dashboard e historial de ventas |
| empleado | Empleado con otro cargo | Igual que cajero |
| cocinero | Empleado con cargo cocinero | Ver pedidos y avanzar su preparación; no puede cancelarlos |
| mesero | Empleado con cargo mesero | Ver pedidos, crear pedidos para clientes y consultar clientes |

### 2.3 Funciones del producto (módulos)

| Módulo | Función |
| --- | --- |
| M1 Seguridad y usuarios | Inicio de sesión, recuperación de contraseña con OTP, roles, gestión de empleados y clientes |
| M2 Catálogo | Categorías y productos con precio, stock, estado y código de imagen |
| M3 Pedidos | Carrito, creación de pedidos, control de stock y ciclo de estados |
| M4 Pagos | Registro de pago por pedido (caja) y pago con tarjeta por Payphone (app) |
| M5 Seguimiento | Vista del cliente con estado de sus pedidos actualizado cada 3 segundos |
| M6 Reportes | Dashboard de estadísticas e historial de ventas por calendario |

### 2.4 Restricciones

- Backend en Node.js 18 o superior, Express 5 y Sequelize 6 sobre PostgreSQL.
- App móvil en Flutter, solo Android e iOS, para clientes.
- Módulo de administración web para el personal (`SaborpolitecnicoAdmin`); tecnología y hosting por definir.
- API publicada en Railway; base de datos en Supabase (PostgreSQL).
- Correo transaccional por SMTP (Brevo por defecto).
- Imágenes de producto: van empaquetadas en la app móvil (`assets/images/productos/<imagen_codigo>.webp`); la API solo guarda y envía `imagen_codigo`. Una imagen nueva requiere publicar una versión nueva de la app.

### 2.5 Supuestos y dependencias

- Existe al menos un empleado con cargo admin creado por el seeder.
- Los servicios externos (Supabase, Railway, Brevo, Payphone) están disponibles y con credenciales válidas en las variables de entorno.

### 2.6 Fuera del alcance

- Cobro real con tarjeta: el pago con tarjeta usa Payphone en su ambiente de pruebas, sin cobros reales. Pasar a producción requiere la cuenta del restaurante y una nueva aprobación.
- Facturación electrónica ante el SRI.
- Notificaciones push o por correo sobre el estado del pedido.

### 2.7 Identidad visual

El logo oficial del aplicativo es `assets/logo/SP_logo.jpg`. Muestra un birrete con un libro abierto, un tenedor y una cuchara, y vapor naranja, junto al texto "Sabor Politécnico".

| Elemento | Valor |
| --- | --- |
| Archivo | assets/logo/SP_logo.jpg (JPG, 2752×1536, fondo blanco) |
| Azul oscuro | #1A365D (color principal de marca) |
| Azul claro | #4A6FA5 (acento secundario) |
| Naranja | #F6AD55 (vapor) |
| Tipografía de la interfaz | Inter |

El logo se usará en la pantalla de inicio (splash), en el inicio de sesión y en las cabeceras de la app. El ícono del launcher requiere una versión cuadrada de 1024×1024 solo con el símbolo.

## 3. Requerimientos funcionales

Los 34 requerimientos están implementados en el código actual. Prioridad: Alta (imprescindible), Media (importante), Baja (deseable).

### M1 — Seguridad y usuarios

| ID | Nombre | Descripción | Usuario | Prioridad |
| --- | --- | --- | --- | --- |
| RF-01 | Registro de cliente | El sistema permitirá a un visitante registrarse con identificación, nombres, apellidos, correo, teléfono, tipo de cliente y contraseña, aceptando la versión vigente de los términos y la política de datos (se guarda versión y fecha). | Visitante | Alta |
| RF-02 | Inicio de sesión | El sistema autenticará con correo o identificación y contraseña, buscando primero en clientes y luego en empleados, y emitirá un JWT de 20 minutos para clientes y 8 horas para el personal, sin renovación. | Todos | Alta |
| RF-03 | Asignación de rol | El sistema asignará el rol cliente a los clientes y derivará el rol del personal a partir de su cargo. | Sistema | Alta |
| RF-04 | Cierre de sesión | El sistema eliminará el token y cerrará la sesión automáticamente ante una respuesta 401. En la app, la sesión del cliente se cierra al vencer el token (20 minutos desde el login) o tras 5 minutos sin uso, y se avisa en el inicio de sesión. | Todos | Alta |
| RF-05 | Recuperación de contraseña | El sistema enviará por correo un OTP de 6 dígitos y permitirá fijar una nueva contraseña con él. | Todos | Media |
| RF-02a | Ingreso con huella o rostro | En la app, el cliente podrá activar en su perfil el ingreso con la huella o el rostro del teléfono e iniciar sesión con ellos sin escribir la contraseña. La biometría no sale del teléfono; el servidor solo guarda una credencial por dispositivo, que cambia en cada ingreso, vence tras 30 días sin uso y se revoca al cambiar la contraseña o eliminar la cuenta. | cliente | Media |
| RF-06 | Edición de perfil | Cada usuario podrá editar sus datos; cambiar la contraseña exigirá un OTP. En la app, el cliente podrá además poner, cambiar o quitar una foto de perfil opcional (JPEG, PNG o WebP, máx. 600 KB). | Todos | Media |
| RF-07 | Gestión de empleados | El administrador podrá crear, listar, editar y eliminar empleados con su cargo y turno. | admin | Alta |
| RF-08 | Gestión de clientes | El administrador podrá crear, listar, editar y eliminar clientes. | admin | Media |

### M2 — Catálogo

| ID | Nombre | Descripción | Usuario | Prioridad |
| --- | --- | --- | --- | --- |
| RF-09 | Gestión de categorías | El personal podrá crear y editar categorías de nombre único; solo el administrador podrá eliminarlas. | admin, cajero, empleado | Alta |
| RF-10 | Gestión de productos | El personal podrá crear y editar productos con código único, nombre, descripción, precio, stock, estado y categoría; solo el administrador podrá eliminarlos. | admin, cajero, empleado | Alta |
| RF-11 | Imagen de producto | El personal podrá asignar a cada producto un código de imagen (`imagen_codigo`: minúsculas, números y guion bajo, máx. 60) que corresponde a un archivo de los assets de la app; sin imagen, la app muestra un placeholder. | admin, cajero, empleado | Media |
| RF-12 | Consulta del catálogo | Cualquier usuario podrá ver productos y categorías, y filtrar por categoría. | Todos | Alta |

### M3 — Pedidos

| ID | Nombre | Descripción | Usuario | Prioridad |
| --- | --- | --- | --- | --- |
| RF-13 | Carrito de compras | El cliente podrá agregar productos, cambiar cantidades y quitarlos antes de confirmar. El carrito se guarda en el servidor: no se pierde al cerrar la app ni al cambiar de teléfono, y se vacía al crear el pedido. | cliente | Alta |
| RF-14 | Crear pedido | El sistema registrará el pedido con fecha, hora, modalidad y detalles, calculará subtotales y total, y descontará el stock en una sola transacción. | cliente, mesero, cajero, admin | Alta |
| RF-15 | Pedido asistido | El personal podrá crear un pedido a nombre de un cliente desde el panel. | mesero, cajero, admin | Media |
| RF-16 | Tablero de pedidos | El personal verá los pedidos del día o de todos los días, con el tiempo transcurrido desde su creación. | Personal | Alta |
| RF-17 | Avanzar estado | El personal podrá iniciar la preparación, marcar listo y entregar un pedido. | admin, cajero, empleado, cocinero | Alta |
| RF-18 | Asignar responsables | El personal podrá asignar el empleado responsable y el de preparación. | admin, cajero, empleado, cocinero | Media |
| RF-19 | Cancelar pedido | El personal podrá cancelar un pedido no finalizado; el sistema devolverá el stock, rechazará su pago pendiente y marcará como reembolsado su pago aprobado. Una vez hecho el pedido, el cliente no puede cancelarlo. | Personal excepto cocinero | Alta |
| RF-20 | Eliminar pedido | El administrador podrá eliminar pedidos solicitados o cancelados, devolviendo el stock. | admin | Baja |

### M4 — Pagos

| ID | Nombre | Descripción | Usuario | Prioridad |
| --- | --- | --- | --- | --- |
| RF-21 | Registrar pago | El sistema registrará un pago por pedido con fecha, valor, método (efectivo, tarjeta o transferencia), referencia y estado. | cliente, cajero, empleado, admin | Alta |
| RF-22 | Pago en línea con tarjeta | El cliente podrá pagar con tarjeta desde que hace el pedido en la página de Payphone (ambiente de pruebas); el backend confirma el resultado con Payphone y registra el pago como aprobado. En la app se abre en una pestaña del navegador, nunca en un webview. | cliente | Media |
| RF-23 | Actualizar pago | El personal podrá cambiar método, referencia y estado del pago. | admin, cajero, empleado | Media |
| RF-24 | Consultar pagos | El personal podrá listar pagos y consultar el pago de un pedido. | admin, cajero, empleado | Media |
| RF-25 | Eliminar pago | El administrador podrá eliminar un pago. | admin | Baja |

### M5 — Seguimiento del cliente

| ID | Nombre | Descripción | Usuario | Prioridad |
| --- | --- | --- | --- | --- |
| RF-26 | Mis pedidos | El cliente verá sus pedidos (GET /pedidos/mios) con el paso actual del flujo de estados, sus productos y su pago, desde cualquier dispositivo. | cliente | Alta |
| RF-27 | Actualización en vivo | Mis pedidos, en la app, consultará el servidor cada 3 segundos mientras haya pedidos en curso y la app esté abierta. | cliente | Media |
| RF-28 | Detalle del pedido | El cliente podrá abrir el detalle de productos, cantidades y totales de un pedido. | cliente | Media |

### M6 — Reportes

| ID | Nombre | Descripción | Usuario | Prioridad |
| --- | --- | --- | --- | --- |
| RF-29 | Total de pedidos | El dashboard mostrará el número de pedidos del periodo. | admin, cajero, empleado | Alta |
| RF-30 | Ingresos | El dashboard sumará solo los pagos aprobados del periodo. | admin, cajero, empleado | Alta |
| RF-31 | Distribución | El dashboard mostrará los pedidos por estado y por modalidad. | admin, cajero, empleado | Media |
| RF-32 | Productos populares | El dashboard listará los 5 productos más vendidos por cantidad. | admin, cajero, empleado | Media |
| RF-33 | Filtro de fechas | El dashboard filtrará por todo el histórico, hoy o un rango desde–hasta. | admin, cajero, empleado | Media |
| RF-34 | Historial de ventas | El personal verá un calendario mensual que marca los días con ventas y lista los pedidos del día elegido. | admin, cajero, empleado | Media |

## 4. Requerimientos no funcionales

La columna Estado actual indica si el código actual ya cumple el requerimiento.

| Categoría | ID | Requerimiento | Estado actual |
| --- | --- | --- | --- |
| Seguridad | RNF-01 | Las contraseñas se guardarán con bcrypt (factor 10), nunca en texto plano. | Cumple |
| Seguridad | RNF-02 | Cada endpoint protegido exigirá un JWT válido y verificará el rol antes de ejecutar la acción. | Cumple en rutas; ver sección 11 |
| Seguridad | RNF-03 | Los textos se guardan tal cual y cada cliente (web, app, correo) los escapa al mostrarlos para prevenir XSS. | Cumple |
| Seguridad | RNF-04 | La API enviará cabeceras de seguridad HTTP (Helmet) y limitará los orígenes con CORS. | Cumple: en producción solo los dominios de CORS_ORIGIN |
| Seguridad | RNF-05 | Toda contraseña (registro, alta de empleado, cambio y restablecimiento) tendrá al menos 8 caracteres, una mayúscula, un número y un carácter especial. | Cumple |
| Seguridad | RNF-06 | La recuperación no revelará si un correo está registrado, ni siquiera cuando falla el envío del correo. | Cumple |
| Seguridad | RNF-07 | El secreto JWT y las credenciales vendrán solo de variables de entorno. | Cumple: el servidor no arranca sin JWT_SECRET |
| Integridad | RNF-08 | Crear, actualizar, cancelar y eliminar pedidos se hará en transacciones de base de datos. | Cumple |
| Integridad | RNF-09 | El total del pedido se calculará en el servidor con el precio vigente del producto. | Cumple |
| Rendimiento | RNF-10 | El 95 % de las peticiones responderá en menos de 2 segundos con 50 usuarios concurrentes. | Por medir |
| Rendimiento | RNF-11 | Las imágenes de producto se empaquetan en la app en formato WebP, optimizadas para móvil. | Cumple: 22 fotos WebP de 600×600 (< 100 KB) con sus créditos |
| Usabilidad | RNF-12 | La app estará en español (e inglés según el dispositivo) y se adaptará a cualquier pantalla: teléfonos desde 320 dp de ancho, horizontal, tabletas (contenido centrado, máx. 720 dp) y letra del sistema hasta ×2; el módulo de administración, en español y en pantallas de escritorio y tableta. | App: cumple (prueba automática en 5 tamaños y 2 tamaños de letra). Módulo de administración: por construir |
| Usabilidad | RNF-13 | El sistema mostrará mensajes claros de éxito y error mediante notificaciones (toast). | Cumple |
| Usabilidad | RNF-14 | El menú mostrará solo las opciones permitidas para el rol activo. | Cumple |
| Disponibilidad | RNF-15 | El sistema estará disponible en horario de atención, sujeto a los planes de Railway, Supabase y el hosting del módulo de administración. | Por validar |
| Mantenibilidad | RNF-16 | El backend separará rutas, controladores, modelos, middlewares y servicios, en capas: controlador (HTTP) → servicio (reglas y transacciones) → repositorio (base de datos), con la pasarela de pago detrás de un contrato. | Cumple (16-11-2026): ningún controlador ni servicio consulta la base directamente |
| Mantenibilidad | RNF-17 | El esquema de base de datos se versionará con migraciones de Sequelize. | Cumple |
| Mantenibilidad | RNF-18 | El código se analizará con SonarQube/SonarCloud. | Cumple (backend) |
| Mantenibilidad | RNF-19 | Backend, app y módulo de administración tendrán pruebas automatizadas. | Parcial: backend con 300 pruebas (Vitest + Supertest) y app con 242 (`flutter test`); módulo de administración por construir |
| Portabilidad | RNF-20 | El módulo de administración funcionará en las últimas versiones de Chrome, Edge y Firefox; la app, en Android e iOS vigentes. | Por validar |
| Legal | RNF-21 | El tratamiento de datos personales cumplirá la LOPDP del Ecuador. | Parcial: términos y política servidos por `GET /legal` y aceptados al registrarse; el cliente descarga sus datos y elimina su cuenta desde la app; páginas públicas en `/legal/*`; textos apoyados en la LOPDP, la LODC y la Ley de Comercio Electrónico (16-11-2026). Falta completar los datos del responsable y la revisión legal |

## 5. Reglas de negocio

### 5.1 Estados de un pedido

```mermaid
stateDiagram-v2
    [*] --> Solicitado
    Solicitado --> Confirmado
    Solicitado --> EnPreparacion : también directo, sin confirmar
    Confirmado --> EnPreparacion
    EnPreparacion --> Listo
    Listo --> Entregado
    Solicitado --> Cancelado
    Confirmado --> Cancelado
    EnPreparacion --> Cancelado
    Listo --> Cancelado
    Entregado --> [*]
    Cancelado --> [*]
    note right of Cancelado
        Devuelve el stock y rechaza el pago pendiente.
        El cocinero no puede cancelar.
    end note
```

Un pedido nace solicitado y termina entregado o cancelado. Desde solicitado puede pasar directo a preparación; ningún estado final admite cambios.

### 5.2 Reglas

| ID | Regla |
| --- | --- |
| RN-01 | Solo se aceptan las transiciones del diagrama 5.1; cualquier otra se rechaza indicando las válidas. |
| RN-02 | Desde confirmado en adelante, el pedido debe tener un empleado responsable asignado. |
| RN-03 | El cocinero no puede cancelar pedidos. |
| RN-04 | Al cancelar, se devuelve al stock la cantidad de cada producto una sola vez; el pago pendiente pasa a rechazado y el aprobado a reembolsado. |
| RN-05 | Solo se eliminan pedidos solicitados o cancelados; al eliminar se devuelve el stock. |
| RN-06 | Un pedido lleva al menos 1 producto; las líneas de un mismo producto se suman, y cada producto va entre 1 y 50 unidades enteras, existente, disponible y con stock suficiente. El stock se descuenta con la fila bloqueada para evitar la sobreventa. |
| RN-07 | El servidor calcula precio unitario (precio vigente), subtotal (precio × cantidad) y total (suma de subtotales). |
| RN-08 | La modalidad es presencial o en línea. |
| RN-09 | Un pedido tiene como máximo un pago. |
| RN-10 | En caja y en el panel, solo se registra pago si el pedido está confirmado o en un estado posterior. El pago con tarjeta por Payphone se permite desde que el pedido está solicitado. Nunca se paga un pedido cancelado; si se cancela después de pagado, el pago pasa a reembolsado y la devolución se hace desde Payphone. |
| RN-11 | El valor del pago debe ser exactamente el total del pedido. |
| RN-12 | No se puede aprobar el pago de un pedido cancelado. |
| RN-13 | Los ingresos del dashboard suman solo pagos aprobados (no los reembolsados), y los productos populares no cuentan pedidos cancelados. |
| RN-14 | En el panel, un pago con tarjeta o transferencia exige número de referencia (lo valida el módulo de administración; la API no lo exige). |
| RN-15 | El OTP tiene 6 dígitos y vence a los 15 minutos. Cada solicitud genera uno nuevo e invalida el anterior; se guarda como HMAC, se invalida tras 5 intentos fallidos y se borra al usarse. |
| RN-16 | Un perfil solo lo modifica el administrador o el propio usuario. |
| RN-17 | El código de producto y el nombre de categoría son únicos; el precio es mayor que 0 y el stock no es negativo. |
| RN-18 | La identificación y el correo son únicos entre clientes y, por separado, entre empleados. |
| RN-19 | El cliente de un pedido es el del token cuando lo crea un cliente; la fecha y la hora las pone el servidor (zona America/Guayaquil). Un cliente no asigna empleados a su pedido. |

## 6. Criterios de aceptación

Formato: **Dado** (contexto) · **Cuando** (acción) · **Entonces** (resultado esperado).

### 6.1 Criterios por requerimiento

| ID | Req. | Criterio de aceptación |
| --- | --- | --- |
| CA-01 | RF-01 | **Dado** un visitante con una identificación o correo ya registrado, **cuando** intenta registrarse, **entonces** la API responde 400 con "Ya existe un cliente con esa identificación o correo electrónico". |
| CA-02 | RF-02, RF-03 | **Dado** un empleado con cargo cajero y credenciales válidas, **cuando** inicia sesión con su correo o identificación, **entonces** recibe un JWT con rol cajero y ve el menú de su rol. |
| CA-03 | RF-02 | **Dadas** credenciales incorrectas, **cuando** se intenta iniciar sesión, **entonces** la API responde 401 "Credenciales inválidas" sin indicar qué dato falló. |
| CA-04 | RF-04 | **Dado** un token vencido, **cuando** la app o el módulo de administración hace una petición, **entonces** el interceptor recibe 401, cierra la sesión y redirige al login. |
| CA-05 | RF-05 | **Dado** un correo no registrado, **cuando** se solicita recuperación, **entonces** la respuesta es la misma que para un correo registrado. |
| CA-06 | RF-05 | **Dado** un OTP con más de 15 minutos, **cuando** se usa para restablecer la contraseña, **entonces** la API responde 400 y la contraseña no cambia. |
| CA-07 | RF-06, RN-16 | **Dado** un cliente autenticado, **cuando** intenta editar el perfil de otro cliente, **entonces** la API responde 403. |
| CA-08 | RF-07 | **Dado** un usuario cajero, **cuando** intenta abrir la gestión de usuarios del módulo de administración, **entonces** el módulo no se la muestra y la API responde 403 a GET /empleados. |
| CA-09 | RF-10, RN-17 | **Dado** un producto con precio 0 o un código repetido, **cuando** se guarda, **entonces** la API responde 400 con el motivo. |
| CA-10 | RF-11 | **Dado** un `imagen_codigo` con mayúsculas, espacios, puntos o barras, **cuando** se guarda el producto, **entonces** la API responde 400 y no lo guarda. |
| CA-11 | RF-14, RN-07 | **Dados** 2 unidades de un producto de $2.50 y 1 de $1.00, **cuando** se crea el pedido, **entonces** el total es $6.00 y el stock de cada producto baja en la cantidad pedida. |
| CA-12 | RF-14, RN-06 | **Dado** un producto con 3 unidades en stock, **cuando** se piden 4, **entonces** la API responde 400 "Stock insuficiente" y no se crea el pedido. |
| CA-13 | RF-14, RN-06 | **Dada** una cantidad de 51 unidades de un producto, **cuando** se crea el pedido, **entonces** se rechaza con "Cantidad máxima por producto: 50". |
| CA-14 | RF-17, RN-01 | **Dado** un pedido entregado, **cuando** se intenta cambiarlo a otro estado, **entonces** la API responde 400 indicando que es un estado final. |
| CA-15 | RF-17, RN-02 | **Dado** un pedido sin empleado responsable, **cuando** se intenta confirmarlo, **entonces** la API responde 400 pidiendo asignar uno. |
| CA-16 | RF-19, RN-03 | **Dado** un usuario cocinero, **cuando** intenta cancelar un pedido, **entonces** la API responde 403. |
| CA-17 | RF-19, RN-04 | **Dado** un pedido de 2 unidades con pago pendiente, **cuando** se cancela, **entonces** el stock sube en 2 y el pago queda rechazado. |
| CA-18 | RF-20, RN-05 | **Dado** un pedido en preparación, **cuando** el administrador intenta eliminarlo, **entonces** la API lo impide. |
| CA-19 | RF-21, RN-10 | **Dado** un pedido solicitado, **cuando** se registra un pago, **entonces** la API responde 400 pidiendo que esté confirmado. |
| CA-20 | RF-21, RN-11 | **Dado** un pedido de $6.00, **cuando** se registra un pago de $5.00, **entonces** la API lo rechaza. |
| CA-21 | RF-21, RN-09 | **Dado** un pedido que ya tiene pago, **cuando** se registra otro, **entonces** la API responde 400 "Este pedido ya tiene un pago registrado". |
| CA-22 | RF-22 | **Dado** un pedido solicitado de $6.00, **cuando** el cliente paga con tarjeta en Payphone y vuelve, **entonces** el backend confirma con Payphone y el pedido muestra un pago aprobado de $6.00 con tarjeta; si cancela en Payphone, no se registra pago. |
| CA-23 | RF-27 | **Dado** un pedido en curso abierto en Mis pedidos de la app, **cuando** el personal lo marca listo, **entonces** el cliente ve el cambio en 3 segundos o menos sin hacer nada. |
| CA-24 | RF-30, RN-13 | **Dados** un pago aprobado de $10 y uno pendiente de $5, **cuando** se abre el dashboard, **entonces** los ingresos muestran $10. |
| CA-25 | RF-33 | **Dada** una fecha con formato distinto de AAAA-MM-DD, **cuando** se piden estadísticas, **entonces** la API responde 400. |
| CA-26 | RF-34 | **Dado** un mes con ventas en 3 días, **cuando** se abre el historial, **entonces** el calendario marca esos 3 días y al elegir uno lista sus pedidos. |

### 6.2 Criterios de aceptación no funcionales

| ID | RNF | Criterio |
| --- | --- | --- |
| CA-27 | RNF-01 | Ninguna fila de Clientes ni Empleados guarda la contraseña en texto plano. |
| CA-28 | RNF-02 | Todas las rutas protegidas responden 401 sin token y 403 con un rol no permitido. |
| CA-29 | RNF-03 | Un nombre de producto con etiquetas script se guarda tal cual, la API lo devuelve igual y ni el módulo de administración ni la app lo ejecutan al mostrarlo. |
| CA-30 | RNF-10 | Una prueba de carga con 50 usuarios concurrentes da un percentil 95 menor a 2 segundos. |
| CA-31 | RNF-12 | Las 14 pantallas principales de la app se muestran sin desbordes ni desplazamiento horizontal a 320×568, 360×800, 800×360, 800×1280 y 1280×800 dp, con letra normal y ×2 (`test/app/responsive_layout_test.dart`). |

### 6.3 Criterio global de aceptación

El sistema se acepta cuando cumple todos los criterios de los requerimientos de prioridad Alta y al menos el 80 % de los demás, y cuando los hallazgos de seguridad de la sección 11 están resueltos o aceptados por escrito.

## 7. Especificación de la solución

### 7.1 Arquitectura seleccionada

El sistema es cliente-servidor en capas. Dos clientes usan la misma API: la app móvil (Flutter, Clean Architecture por features con MVVM) y el módulo de administración web (por construir). El backend es una API REST con capas de rutas, middlewares, controladores y modelos.

```mermaid
flowchart TB
    subgraph APP[App móvil · Flutter · Android e iOS · clientes]
        V[Vistas y ViewModels<br/>Cubit, go_router] --> I[ApiClient Dio<br/>añade Bearer token; 401 cierra sesión]
    end
    subgraph ADM[Módulo de administración web · personal · por construir]
        VA[Pantallas por rol] --> IA[Cliente HTTP<br/>añade Bearer token; 401 cierra sesión]
    end
    subgraph BE[Backend · API REST Express 5 · Railway]
        M[Middlewares<br/>Helmet, CORS, JSON, límite de peticiones] --> R[Rutas y permisos<br/>verifyToken, restrictTo]
        R --> C[Controladores<br/>solo HTTP]
        C --> S[Servicios<br/>reglas de negocio y transacciones]
        S --> RE[Repositorios<br/>únicos que usan Sequelize]
        RE --> MO[Modelos Sequelize<br/>11 modelos y migraciones]
    end
    I -- HTTPS · JSON · /api/v1 --> M
    IA -- HTTPS · JSON · /api/v1 --> M
    S --> PP[Pasarela de pago<br/>Payphone, contrato PasarelaPago]
    MO --> PG[(PostgreSQL<br/>Supabase, SSL)]
    S --> BR[Brevo<br/>correo con el OTP]
```

Cada petición sale del cliente HTTP de la app o del módulo, que añade el token, pasa por los middlewares y los permisos de la ruta y llega al controlador, que solo traduce HTTP; el servicio aplica las reglas y abre las transacciones, y el repositorio consulta la base (detalle en el README del backend, "Principios SOLID").

### 7.2 Modelo de datos

| Entidad | Campos principales | Relaciones |
| --- | --- | --- |
| Restaurante | nombre, ruc, telefono, correo, estado (activo/suspendido) | Tiene muchas Sucursales y Empleados |
| Sucursal | nombre (único en el restaurante), direccion, telefono, horario, activa, payphone_store_id | Pertenece a Restaurante; tiene Categorias, Productos, Pedidos y Empleados |
| Categoria | nombre (único en la sucursal) | Pertenece a Sucursal; tiene muchos Productos |
| Producto | codigo (único en la sucursal), nombre, descripcion, precio, cantidad_disponible, estado, imagen_codigo | Pertenece a Categoria y a Sucursal |
| Cliente | identificacion, nombres, apellidos, correo, telefono, tipo_cliente, contrasenia | Tiene muchos Pedidos |
| Empleado | identificacion, nombres, apellidos, correo, telefono, cargo, turno_trabajo, contrasenia | Pertenece a Restaurante y Sucursal (opcionales); responsable y preparador de Pedidos |
| Pedido | fecha, hora, modalidad, estado, valor_total | Pertenece a Sucursal, a Cliente y a dos Empleados; tiene Detalles y un Pago |
| DetallePedido | cantidad, precio_unitario, subtotal | Une Pedido con Producto |
| Pago | fecha, valor, metodo_pago, numero_referencia, estado | Uno por Pedido |
| FotoPerfil | datos (bytes), tipo | Una por Cliente (opcional); se borra con la cuenta |
| CarritoItem | cantidad, posicion | Une Cliente con Producto; se vacía al crear el pedido y al eliminar la cuenta |
| TransaccionPayphone | client_tx_id, monto, estado, payphone_id, codigo_autorizacion | Intentos de pago con tarjeta de un Pedido; sin datos de la tarjeta |

### 7.3 Tecnologías y herramientas

| Capa | Tecnología |
| --- | --- |
| App móvil | Flutter (Dart ^3.12), flutter_bloc, get_it, go_router, dio, flutter_secure_storage, local_auth (detalle en 13.5) |
| Módulo de administración | Por definir (repositorio `SaborpolitecnicoAdmin`) |
| Backend | Node.js 18+, Express 5, Sequelize 6 (pg), bcryptjs, jsonwebtoken, Helmet, cors, express-rate-limit, Nodemailer (o API de Brevo), morgan, dotenv |
| Base de datos | PostgreSQL en Supabase |
| Pruebas y calidad | Vitest + Supertest y SonarQube (backend), flutter_test, bloc_test y mocktail (app) |
| Despliegue | Railway (backend), Supabase (datos), Google Play y App Store (app), hosting del módulo de administración por definir |
| Control de versiones | Git |

## 8. Interfaces externas

### 8.1 Interfaces de usuario

**App móvil (clientes).** Pantallas y rutas en 13.5. Solo entra el rol `cliente`; al personal se le indica usar el módulo de administración.

**Módulo de administración web (personal), por construir** en `SaborpolitecnicoAdmin`. Pantallas mínimas que cubren los requerimientos (las rutas son orientativas; tomadas del antiguo `logrod_frontend`). Solo entra el personal; un cliente recibe un mensaje para usar la app.

| Ruta | Pantalla | Roles | Requerimientos |
| --- | --- | --- | --- |
| /login | Inicio de sesión del personal | Público | RF-02, RF-03 |
| /recuperar-contrasenia | Código OTP y nueva contraseña | Público | RF-05 |
| /dashboard | Estadísticas con filtro de fechas | admin, empleado, cajero | RF-29 a RF-33 |
| /pedidos | Tablero de pedidos (del día o todos, con tiempo transcurrido), asignación de responsables, cambio de estado, cancelación, pedido asistido y cobro en caja | admin, empleado, cajero, cocinero, mesero (cada uno con sus acciones) | RF-15 a RF-21, RF-23 |
| /historial | Calendario de ventas y pedidos del día elegido | admin, empleado, cajero | RF-34 |
| /productos | Productos y categorías, con `imagen_codigo` (no se suben imágenes) | admin, empleado, cajero (eliminar solo admin) | RF-09 a RF-11 |
| /usuarios | Empleados y clientes | admin | RF-07, RF-08 |
| Mi perfil | Editar datos y cambiar la contraseña con OTP | Todo el personal | RF-06 |

En el cobro, el módulo exige número de referencia para tarjeta o transferencia (RN-14) y muestra el estado de pago `reembolsado`.

### 8.2 Interfaces de software (API REST)

Base: /api/v1. Formato JSON con la forma {success, message, data}. Las rutas protegidas exigen la cabecera Authorization: Bearer token.

| Método | Endpoint | Acceso |
| --- | --- | --- |
| GET | /health, /openapi.json | Público |
| POST | /auth/login | Público |
| POST | /auth/forgot-password | Público |
| POST | /auth/reset-password | Público |
| POST | /auth/biometrico | Público (credencial del dispositivo) |
| POST | /auth/biometrico/activar | cliente |
| DELETE | /auth/biometrico | cliente |
| GET | /categorias, /categorias/:id | Público |
| POST, PUT | /categorias, /categorias/:id | admin, empleado, cajero |
| DELETE | /categorias/:id | admin |
| GET | /productos, /productos/:id | Público |
| POST, PUT | /productos, /productos/:id | admin, empleado, cajero |
| DELETE | /productos/:id | admin |
| POST | /clientes | Público (registro) |
| GET | /clientes | admin, empleado, cajero, mesero |
| GET, PUT | /clientes/:id | admin, cliente |
| DELETE | /clientes/:id | admin |
| GET, POST | /empleados | admin |
| GET | /empleados/:id | admin, empleado, cajero, mesero |
| PUT | /empleados/:id | Todo el personal |
| DELETE | /empleados/:id | admin |
| GET | /legal, /legal/terminos, /legal/privacidad | Público |
| GET | /sucursales, /sucursales/:id | Público (activas de restaurantes activos, con `abierta`) |
| GET | /sucursales/gestion | admin (las de su alcance) |
| POST, PUT | /sucursales, /sucursales/:id | admin (crear: superadmin o admin_restaurante; el admin de sucursal solo edita teléfono y horario) |
| GET, POST, PUT | /restaurantes, /restaurantes/:id | admin (crear y suspender: solo superadmin) |
| GET, PUT | /perfil | cliente |
| GET, PUT | /carrito | cliente |
| GET, PUT, DELETE | /perfil/foto | cliente |
| POST | /pagos/payphone/preparar | cliente |
| GET | /pagos/mios | cliente |
| GET | /privacidad/mis-datos | cliente |
| DELETE | /privacidad/mi-cuenta | cliente |
| GET | /pedidos/stats?desde&hasta | admin, empleado, cajero |
| GET | /pedidos?cliente_id | Todo el personal (un cliente recibe solo los suyos) |
| GET | /pedidos/mios | cliente |
| GET | /pedidos/:id | Usuario autenticado |
| POST | /pedidos | cliente, admin, empleado, cajero, mesero |
| PUT | /pedidos/:id | admin, empleado, cajero, cocinero |
| DELETE | /pedidos/:id | admin |
| GET | /pagos | admin, empleado, cajero |
| GET | /pagos/:id, /pagos/pedido/:pedidoId | Usuario autenticado |
| POST | /pagos | cliente, admin, empleado, cajero, cocinero |
| PUT | /pagos/:id | admin, empleado, cajero |
| DELETE | /pagos/:id | admin |

Páginas HTML públicas (fuera de /api/v1): `/legal/terminos`, `/legal/privacidad`, `/legal/eliminar-cuenta` (con los colores de marca, para las fichas de las tiendas) y `/pagos/payphone/ir`, `/pagos/payphone/retorno` (pago con tarjeta).

El contrato completo (cuerpos, respuestas, errores, roles y reglas) está en el backend: `src/docs/openapi.js`, servido en `GET /api/v1/openapi.json` (OpenAPI 3.1). Un test del backend falla si una ruta no está en el contrato. Ver también la sección 13.

### 8.3 Interfaces de comunicación y servicios externos

| Servicio | Uso | Protocolo |
| --- | --- | --- |
| PostgreSQL en Supabase | Base de datos | TCP con SSL en producción |
| Brevo | Correo con el OTP | SMTP, puerto 587 |
| Payphone (ambiente de pruebas) | Pago con tarjeta: botón de pago por redirección (Prepare / Confirm) | HTTPS |
| Railway | Hosting de la API | HTTPS |
| Hosting del módulo de administración | Por definir; su dominio va en `CORS_ORIGIN` | HTTPS |

## 9. Otros requisitos

### 9.1 Leyes a considerar

- Ley Orgánica de Protección de Datos Personales (LOPDP) del Ecuador: el sistema guarda identificación, nombres, correo y teléfono de clientes y empleados.
- Si se pasa a cobro real con tarjeta, el proveedor de pagos deberá cumplir PCI DSS; el sistema no debe guardar datos de tarjeta.

### 9.2 Licenciamiento, instalación y estándares

- Backend con licencia ISC (package.json); todas las dependencias son de código abierto.
- Instalación: ver 13.6.2 (backend y app). El módulo de administración documentará la suya en su README.
- Análisis estático con SonarQube en el backend y `flutter analyze` (flutter_lints) en la app.

### 9.3 Documentación a entregar

- Este DERCAS.
- README de cada repositorio con instalación y variables de entorno.
- Documentación de la API: OpenAPI 3.1 en `GET /api/v1/openapi.json` (`logrod_backend/src/docs/openapi.js`).
- Resultados de las pruebas del backend (`npm test`) y de la app (`flutter test`).

## 10. Matriz de trazabilidad

| Módulo | Requerimientos funcionales | Reglas | Criterios de aceptación | App móvil (cliente) | Módulo de administración (personal) |
| --- | --- | --- | --- | --- | --- |
| M1 Seguridad y usuarios | RF-01 a RF-08, RF-02a | RN-15, RN-16, RN-18 | CA-01 a CA-08 | /login, /registro, /recuperar-contrasenia, /perfil | /login, /recuperar-contrasenia, /usuarios, Mi perfil |
| M2 Catálogo | RF-09 a RF-12 | RN-17 | CA-09, CA-10 | /menu | /productos |
| M3 Pedidos | RF-13 a RF-20 | RN-01 a RN-08, RN-19 | CA-11 a CA-18 | /menu, /carrito | /pedidos |
| M4 Pagos | RF-21 a RF-25 | RN-09 a RN-12, RN-14 | CA-19 a CA-22 | /pedidos/:id, /pedidos/:id/pago, /perfil/pagos | /pedidos |
| M5 Seguimiento | RF-26 a RF-28 | RN-01 | CA-23 | /pedidos, /pedidos/:id | — |
| M6 Reportes | RF-29 a RF-34 | RN-13 | CA-24 a CA-26 | — | /dashboard, /historial |

## 11. Aspectos pendientes y observaciones del código

La revisión del código encontró 20 puntos (los 11 a 18 en la revisión del 11-11-2026 y los 19 y 20 el 12-11-2026) que impiden cumplir algunos requerimientos o debilitan la seguridad. Los de severidad Alta deben resolverse antes de aceptar el sistema.

| N.º | Observación | Afecta | Severidad | Propuesta |
| --- | --- | --- | --- | --- |
| 1 | El cliente ve el botón Cancelar en Seguimiento, pero PUT /pedidos/:id no incluye el rol cliente y responde 403. | RF-19 | Alta | **Decidido (12-11-2026): el cliente no cancela un pedido una vez hecho.** La API ya lo impide y la app no ofrece cancelar. (La web que mostraba el botón se descontinuó.) |
| 2 | GET /pedidos solo admite personal; el cliente arma Mis pedidos desde el almacenamiento del navegador y pierde su lista al cambiar de equipo. | RF-26 | Alta | Crear GET /pedidos/mios filtrado por el cliente del token. **Resuelto (12-11-2026).** La app lo usa. |
| 3 | GET /pedidos/:id, /pagos/:id y /pagos/pedido/:pedidoId no verifican que el pedido sea del usuario: cualquier cuenta puede ver pedidos y pagos ajenos. | RNF-02 | Alta | Validar propiedad cuando el rol es cliente. **Resuelto (11-11-2026).** |
| 4 | POST /pedidos toma cliente_id del cuerpo: un cliente podría crear pedidos a nombre de otro. | RF-14 | Alta | Usar el id del token cuando el rol es cliente. **Resuelto (12-11-2026).** |
| 5 | Un cliente puede registrar un pago con estado aprobado directamente; la pasarela simulada además muestra éxito aunque la API rechace el pago. | RF-22, RN-13 | Alta | Forzar estado pendiente para clientes y mostrar el error real. **Backend resuelto (11-11-2026): el pago del cliente queda pendiente y solo de sus pedidos. Desde el 13-11-2026 el pago con tarjeta lo aprueba solo el backend tras confirmar con Payphone. La pasarela simulada de la web se descontinuó.** |
| 6 | El secreto JWT tiene un valor por defecto escrito en el código. | RNF-07 | Alta | Exigir JWT_SECRET y detener el arranque si falta. **Resuelto (11-11-2026).** |
| 7 | CORS acepta cualquier origen (\*) si no se configura CORS_ORIGIN. | RNF-04 | Media | Fijar el dominio del panel web en producción. **Resuelto (12-11-2026).** CORS_ORIGIN admite varios dominios; sin configurar, en producción no acepta orígenes web. |
| 8 | El OTP se guarda en texto plano y no hay límite de intentos ni de peticiones al login. | RF-05, RNF-02 | Media | Guardar el OTP con hash y limitar intentos. **Resuelto (11-11-2026): HMAC, 5 intentos y límite de peticiones en /auth.** |
| 9 | El backend no tiene pruebas automatizadas (el script test solo imprime un error). | RNF-19 | Media | Agregar pruebas de controladores con Jest o Vitest y Supertest. **En curso: 28 pruebas de seguridad.** |
| 10 | No existe documentación OpenAPI de la API. | 9.3 | Baja | Agregar Swagger. **Resuelto (16-11-2026):** OpenAPI 3.1 en `GET /api/v1/openapi.json`, verificado por test contra las rutas. |
| 11 | Un empleado podía cambiar su propio cargo a admin y obtener ese rol en el siguiente login; además las respuestas exponían el OTP vigente. | RNF-02 | Alta | **Resuelto (11-11-2026).** |
| 12 | Faltaban migraciones de `reset_password_*` y `Pedidos.empleado_preparacion_id`: en una base nueva fallaban el login y la creación de pedidos. | RNF-17 | Alta | **Resuelto (11-11-2026).** |
| 13 | Si un producto se repite en un pedido, el stock se descuenta mal y al cancelar se devuelve de más; tampoco se bloquea la fila (sobreventa con pedidos simultáneos). | RF-14, RN-04 | Alta | Agrupar detalles por producto y descontar con bloqueo (`SELECT ... FOR UPDATE`). **Resuelto (12-11-2026).** |
| 14 | `cliente_id`, `fecha` y `hora` del pedido vienen del cuerpo de la petición. | RF-14 | Alta | Tomarlos del token y del reloj del servidor. **Resuelto (12-11-2026).** |
| 15 | Al cancelar un pedido con pago aprobado, el pago sigue aprobado y suma en los ingresos. | RN-04, RN-13 | Media | Marcarlo como rechazado/reembolsado al cancelar. **Resuelto (12-11-2026).** Nuevo estado de pago `reembolsado`. |
| 16 | El manejador de errores responde HTTP 200 a errores como un JSON mal formado y expone mensajes internos de la base de datos. | RNF-13 | Media | Corregir el cálculo del código y ocultar mensajes internos en producción. **Resuelto (12-11-2026).** |
| 17 | El sanitizador guarda los textos con HTML escapado (`O'Brien` → `O&#x27;Brien`); la app móvil los mostraría así. | RNF-03 | Media | Escapar al mostrar, no al guardar. **Resuelto (12-11-2026).** Migración que restaura los textos ya guardados. |
| 18 | El registro de clientes no exige la política de contraseñas (RNF-05). | RF-01 | Media | Aplicar la misma validación que en el restablecimiento. **Resuelto (12-11-2026).** También en el alta de empleados y el cambio de contraseña del perfil. |
| 20 | El rol del JWT se fijaba al iniciar sesión: un cambio de cargo o la eliminación del usuario no afectaban a las sesiones abiertas (hasta 8 horas). | RNF-02 | Media | Cargar el rol vigente desde la base en cada petición. **Resuelto (12-11-2026).** |
| 19 | Las tablas en Supabase no tenían Row Level Security: la API REST de Supabase, con la clave pública `anon`, permitía leer y modificar clientes, empleados, pedidos y pagos sin pasar por el backend. | RNF-02, RNF-21 | Alta | Activar RLS sin políticas y revocar los permisos de `anon` y `authenticated`; el backend entra como dueño de las tablas. **Resuelto (12-11-2026).** |

Puntos que deben validarse con el responsable del restaurante:

- Si se integrará una pasarela de pago real o el cobro seguirá en caja.
- Si el límite de 50 unidades por producto se mantiene.
- El horario de atención que define la disponibilidad exigida (RNF-15).

## 12. Ampliación planificada: plataforma de varios restaurantes

**Estado: en construcción.** Hechas las etapas 1 (backend en capas), 2 (tablas `Restaurantes` y `Sucursales`; catálogo, pedidos y personal con su sucursal; datos actuales en «Sabor Politécnico / Principal»; RN-20) y 3 (alcance del personal en todas las consultas, cargos `superadmin` y `admin_restaurante`, RN-21, RN-22 con sucursal inactiva, restaurante suspendido y horario, RN-24 y CA-32 a CA-35 con pruebas) y la gestión por API de restaurantes y sucursales (RF-35 a RF-37: `/restaurantes`, `/sucursales`, lista pública con `abierta`), 16-11-2026. Etapa 5 hecha en la app: lista de restaurantes y sucursales (recuerda la última; con una sola la elige sola), menú de la sucursal elegida, aviso si está cerrada, carrito de una sola sucursal (el backend también lo exige) y restaurante y sucursal en Mis pedidos y Mis pagos. Faltan las imágenes en el servidor (etapa 4), Payphone por sucursal y reportes consolidados (etapa 6). Decisión del 16-11-2026: Sabor Politécnico pasará a ser una **plataforma** que usan **varios restaurantes** (negocios distintos), cada uno con una o más **sucursales**. Una cadena es el caso de un restaurante con varias sucursales. Los requerimientos de las secciones 3 a 6 siguen vigentes hasta que esta ampliación se implemente; entonces se integrarán en ellas.

```text
Plataforma (Sabor Politécnico)
 └── Restaurante (negocio): datos legales, logo, credenciales de Payphone (futuro)
      └── Sucursal: dirección, horario, StoreId, menú, personal
           └── Categorías, productos, pedidos
```

### 12.1 Decisiones

| Tema | Decisión |
| --- | --- |
| App | **Una sola app** compartida: el cliente elige restaurante y sucursal. Una app con la marca de cada restaurante (marca blanca) queda para más adelante. |
| Menú | **Propio por sucursal**: cada sucursal crea sus categorías y productos, con su precio, stock e imagen. |
| Elección de sucursal (app) | El cliente elige de una **lista** (restaurante, sucursal, dirección, horario, abierta/cerrada) y la app **recuerda** la última. Sin permiso de ubicación. |
| Personal | **Superadmin de la plataforma** (crea y suspende restaurantes), **admin de restaurante** (gestiona todas sus sucursales) y personal **por sucursal** (admin, cajero, empleado, cocinero, mesero), que solo ve la suya. |
| Pagos con tarjeta | **Por ahora, una sola cuenta Payphone** (la actual) para todos los restaurantes, con una tienda (StoreId) por sucursal cuando se creen. El diseño admite que cada restaurante tenga **su propia cuenta** más adelante: credenciales opcionales por restaurante (Token cifrado) y, si no tiene, se usa la de la plataforma. |
| Clientes | Una sola cuenta de cliente para toda la plataforma; puede pedir en cualquier restaurante. |
| Datos personales (LOPDP) | Mientras todo se cobre en la cuenta de la plataforma, la plataforma actúa como responsable. Al sumar restaurantes de otros dueños hace falta un contrato con cada uno (encargo o corresponsabilidad del tratamiento) y actualizar términos y política (subir `VERSION_LEGAL`). |
| Cobro entre plataforma y restaurantes | Mientras haya una sola cuenta Payphone, el dinero de todos entra a ella y la plataforma liquida a cada restaurante por fuera del sistema. Esto debe validarse con un asesor contable y legal antes de sumar restaurantes de otros dueños; la meta es que cada uno tenga su propia cuenta. |

### 12.2 Requerimientos nuevos (M7 — Restaurantes y sucursales)

| ID | Nombre | Descripción | Usuario | Prioridad |
| --- | --- | --- | --- | --- |
| RF-35 | Gestión de restaurantes | El superadmin podrá crear, editar, activar y suspender restaurantes (nombre, RUC, logo, contacto) y asignar su administrador. | superadmin | Alta |
| RF-36 | Gestión de sucursales | El admin de restaurante podrá crear, editar, activar y desactivar sus sucursales con nombre, dirección, teléfono, horario y StoreId de Payphone. | admin de restaurante | Alta |
| RF-37 | Lista de restaurantes y sucursales | El cliente verá los restaurantes y sucursales activos con dirección, horario y si están abiertos, y elegirá una sucursal; la app recordará la elección. | cliente | Alta |
| RF-38 | Menú por sucursal | Cada sucursal gestionará sus propias categorías y productos; el cliente verá el menú de la sucursal elegida. | personal de la sucursal | Alta |
| RF-39 | Pedido por sucursal | Cada pedido pertenecerá a una sola sucursal; el carrito no mezclará productos de sucursales distintas. | cliente, personal | Alta |
| RF-40 | Personal por restaurante y sucursal | Cada empleado pertenecerá a un restaurante y, salvo su admin, a una sucursal; solo verá y gestionará datos de su alcance. | superadmin, admin de restaurante | Alta |
| RF-41 | Reportes | El admin de restaurante verá las estadísticas de cada sucursal y el consolidado; el de sucursal, solo la suya; el superadmin, el resumen de la plataforma. | superadmin, admin | Media |
| RF-42 | Credenciales de pago por restaurante | El sistema admitirá credenciales de Payphone propias por restaurante; sin ellas usará la cuenta de la plataforma. | superadmin | Baja |

### 12.3 Reglas nuevas

| ID | Regla |
| --- | --- |
| RN-20 | Un pedido solo incluye productos de su sucursal; el servidor rechaza productos de otra. |
| RN-21 | El personal solo lee y modifica datos de su restaurante y, si pertenece a una sucursal, de esa sucursal (productos, pedidos, pagos, empleados, estadísticas). El alcance sale del token, nunca de un parámetro del cliente. |
| RN-22 | Una sucursal inactiva o fuera de horario, o un restaurante suspendido, no recibe pedidos nuevos; los pedidos en curso siguen su flujo. |
| RN-23 | El pago con tarjeta se prepara con las credenciales del restaurante del pedido (o las de la plataforma si no tiene) y con el StoreId de su sucursal, si lo tiene. |
| RN-24 | Solo el superadmin crea restaurantes; solo el admin de restaurante (o el superadmin) crea sucursales y asigna empleados entre ellas. |
| RN-25 | Las credenciales de pago se guardan cifradas y nunca se devuelven en ninguna respuesta de la API. |

### 12.4 Criterios de aceptación

| ID | Req. | Criterio de aceptación |
| --- | --- | --- |
| CA-32 | RF-40, RN-21 | **Dado** un cajero de la sucursal A, **cuando** consulta los pedidos o un pedido de la sucursal B por su id, **entonces** no los ve (lista sin ellos; 404 por id). |
| CA-33 | RF-40, RN-21 | **Dado** el admin del restaurante X, **cuando** consulta productos, pedidos o empleados del restaurante Y, **entonces** no los ve. |
| CA-34 | RF-39, RN-20 | **Dado** un carrito de la sucursal A, **cuando** se envía con un producto de la sucursal B, **entonces** la API responde 400 y no crea el pedido. |
| CA-35 | RF-37, RN-22 | **Dada** una sucursal cerrada o un restaurante suspendido, **cuando** el cliente intenta pedir, **entonces** la app lo indica y la API rechaza el pedido. |
| CA-36 | RF-42, RN-23 | **Dado** un restaurante sin credenciales propias, **cuando** se paga un pedido suyo, **entonces** se usa la cuenta de la plataforma con el StoreId de la sucursal; con credenciales propias, se usan las suyas. |
| CA-37 | RN-25 | Ninguna respuesta de la API incluye el Token de Payphone de un restaurante. |
| CA-38 | RF-41 | **Dados** pagos aprobados en dos sucursales del restaurante X, **cuando** su admin abre el dashboard, **entonces** ve los ingresos de cada una y el total, sin datos de otros restaurantes. |

### 12.5 Cambios en el modelo de datos

| Entidad | Cambio |
| --- | --- |
| Restaurante (nueva) | nombre, RUC, logo, contacto, estado (activo/suspendido); credenciales de Payphone opcionales (cifradas) |
| Sucursal (nueva) | `restaurante_id`, nombre, dirección, teléfono, horario, activa, `payphone_store_id` (opcional) |
| Categoria, Producto, Pedido | `sucursal_id` obligatorio; nombre de categoría y código de producto únicos **por sucursal** |
| Empleado | `restaurante_id` (nulo solo para el superadmin) y `sucursal_id` (nulo para el admin de restaurante); nuevos cargos `superadmin` y `admin_restaurante` |
| Cliente, Pago, FotoPerfil, TransaccionPayphone | Sin cambios (el pago y la transacción heredan restaurante y sucursal del pedido) |

Migración: se crea un restaurante y una sucursal iniciales y todos los datos actuales pasan a ellos, de modo que el sistema sigue funcionando igual mientras se construye el resto.

### 12.6 Implicaciones técnicas

- **Backend:** la migración a capas (README del backend, "Principios SOLID") va primero: el filtro por restaurante y sucursal se aplica en los repositorios, en un solo lugar, y la pasarela de pago recibe las credenciales del restaurante y el StoreId de la sucursal.
- **Imágenes de producto:** con menú propio por sucursal, empaquetarlas en la app ya no escala (cada producto nuevo exigiría publicar la app). Vuelven a guardarse en el servidor (p. ej. Supabase Storage) y la app las descarga y guarda en caché; las fotos empaquetadas quedan como respaldo.
- **App:** pantalla de restaurantes y sucursales antes del menú; restaurante y sucursal en el carrito, en Mis pedidos y en Mis pagos.
- **Módulo de administración:** panel de superadmin; selector de sucursal para el admin de restaurante; vistas limitadas a la sucursal para el resto del personal.

## 13. Especificación técnica para reconstruir el sistema

Esta sección, junto con las secciones 3 a 8, basta para volver a construir el backend y la app móvil sin el código actual. El módulo de administración (`SaborpolitecnicoAdmin`, por construir) se especifica a nivel de pantallas (8.1) y consume la misma API; su contrato es el mismo OpenAPI.

**Fuente de verdad del contrato:** `logrod_backend/src/docs/openapi.js` (OpenAPI 3.1, servido en `GET /api/v1/openapi.json`). Trae cada endpoint con su cuerpo, respuesta, errores, roles (`x-roles`) y reglas (`x-reglas`). Si esta sección y el contrato difieren, manda el contrato.

### 13.1 Orden de construcción

1. Base de datos (13.3) con migraciones versionadas, en el orden de 13.3.4.
2. Backend: configuración (13.6) → middlewares (13.2) → modelos → autenticación → catálogo → clientes y empleados → pedidos → pagos → Payphone → perfil, carrito, privacidad y legal → semilla (13.7).
3. Pruebas del backend (13.8) contra una base PostgreSQL aparte.
4. App móvil (13.5): base técnica → auth → menú → carrito → pedidos y pagos → perfil y privacidad.
5. Despliegue (13.6.3).

### 13.2 Convenciones de la API

| Tema | Regla |
| --- | --- |
| Base y formato | `/api/v1`, JSON UTF-8. Éxito: `{success: true, message?, data}`. Error: `{success: false, message}` con el código HTTP correspondiente. `POST /auth/login` y `POST /auth/biometrico` devuelven `{success, message, token, user}` en la raíz. |
| Autenticación | `Authorization: Bearer <JWT>` HS256 firmado con `JWT_SECRET`. Claims: `id`, `identificacion`, `nombres`, `apellidos`, `correo_electronico`, `rol`. Cliente: 20 min; personal: 8 h; sin renovación. |
| `verifyToken` | 401 "Acceso no autorizado. Token no proporcionado." / "Token inválido o expirado". En cada petición vuelve a leer al usuario de la base: si no existe o está eliminado, 401 "La sesión ya no es válida. Inicia sesión de nuevo."; el rol usado es el vigente (cargo actual). |
| `restrictTo(...roles)` | 403 "No tiene permisos para realizar esta acción". `tokenOpcional` (solo en `POST /clientes`) lee el token si viene, sin exigirlo. |
| Rol del personal | `cargo` sin distinguir mayúsculas: `admin`, `administrador`, `admin_restaurante` o `superadmin` → admin; `cajero`, `cocinero`, `mesero` → ese rol; cualquier otro → `empleado`. |
| Alcance del personal (RN-21) | Nivel según el cargo: `superadmin` → plataforma; `admin_restaurante` → todas las sucursales de su `restaurante_id`; el resto → solo su `sucursal_id` (sin sucursal, nada). Se lee de la base en cada petición. Fuera del alcance: 404. `GET /productos` y `/categorias` aceptan `?sucursal_id`. Quien tiene nivel mayor indica `sucursal_id` al crear. Nadie asigna un cargo de más alcance que el suyo (403). |
| Errores | JSON mal formado → 400 "El cuerpo de la petición no es un JSON válido"; cuerpo muy grande → 413; validación, único, clave foránea o dato inválido de la base → 400 con mensaje legible; ruta inexistente → 404; en producción los 500 responden "Error interno del servidor" sin detalles. |
| Límites | Cuerpo JSON 100 KB (1 MB solo en `/api/v1/perfil/foto`). Ventanas de 15 min con 429 "Demasiados intentos...": login 10 por IP+correo, forgot-password 5 y reset-password 10 por correo, biometrico 20 por IP. Se apagan con `RATE_LIMIT_ENABLED=false` (tests). |
| Cabeceras | Helmet en todo; `trust proxy` en producción (Railway). CORS: lista de `CORS_ORIGIN` separada por comas; vacío = cualquier origen en desarrollo y ninguno en producción (la app móvil no envía `Origin`). |
| Textos | Se guardan tal cual (sin escapar HTML); se recortan espacios. Correos en minúsculas. |
| Importes | `numeric(10,2)` en la base; la API los envía como número (no string). Redondeo a 2 decimales en cada subtotal y en el total. |
| Fecha y hora | `fecha` (`AAAA-MM-DD`) y `hora` (`HH:mm:ss`) del pedido en `APP_TIMEZONE` (America/Guayaquil), puestas por el servidor. Las demás marcas de tiempo, ISO 8601 UTC. |
| Contraseñas | bcrypt factor 10. Política (RNF-05): mín. 8, una mayúscula, un número y un carácter especial; mensajes: "La contraseña debe tener al menos 8 caracteres", "...una letra mayúscula", "...un número", "...un carácter especial". |
| Datos ocultos | `Cliente` y `Empleado` nunca devuelven `contrasenia` ni `reset_password_*` (en `toJSON`). |

### 13.3 Base de datos (PostgreSQL)

#### 13.3.1 Tipos enumerados

| Tipo | Valores |
| --- | --- |
| `Clientes.tipo_cliente` | Estudiante, Docente, Personal Administrativo, Persona externa |
| `Productos.estado` | disponible, no disponible |
| `Pedidos.estado` | solicitado, confirmado, en preparación, listo, entregado, cancelado |
| `Pedidos.modalidad` | presencial, en línea |
| `Pagos.metodo_pago` | efectivo, tarjeta, transferencia |
| `Pagos.estado` | pendiente, aprobado, rechazado, reembolsado |
| `TransaccionesPayphone.estado` | iniciada, aprobada, cancelada |

#### 13.3.2 Tablas

Todas tienen `createdAt` y `updatedAt` (`timestamptz`, obligatorios). `!` = NOT NULL.

| Tabla | Columnas |
| --- | --- |
| Restaurantes | id PK, nombre varchar(150)!, ruc varchar(13) **único**, telefono varchar(20), correo_electronico varchar(150), estado enum(activo, suspendido)! default activo |
| Sucursales | id PK, restaurante_id int! → Restaurantes, nombre varchar(150)!, direccion varchar(255)!, telefono varchar(20), horario jsonb (`{"lunes": [["07:00","16:00"]]}`), activa boolean! default true, payphone_store_id varchar(100); **único** (restaurante_id, nombre) |
| Categorias | id serial PK, nombre varchar(100)!, sucursal_id int! → Sucursales; **único** (sucursal_id, nombre) |
| Productos | id PK, codigo varchar(50)!, sucursal_id int! → Sucursales (**único** (sucursal_id, codigo)), nombre varchar(150)!, descripcion text, precio numeric(10,2)! (> 0), cantidad_disponible int! default 0 (≥ 0), estado enum! default disponible, categoria_id int! → Categorias, imagen_codigo varchar(60) (`^[a-z0-9_]{1,60}$`) |
| Clientes | id PK, identificacion varchar(20)! **único**, nombres varchar(100)!, apellidos varchar(100)!, correo_electronico varchar(150)! **único**, telefono varchar(20), tipo_cliente enum!, contrasenia varchar(255)! (hash), reset_password_token varchar(255) (HMAC del OTP), reset_password_expires timestamptz, reset_password_attempts int! default 0, legal_version varchar(20), legal_aceptado_en timestamptz, eliminado_en timestamptz |
| Empleados | id PK, identificacion varchar(20)! **único**, nombres, apellidos varchar(100)!, correo_electronico varchar(150)! **único**, telefono varchar(20), cargo varchar(100), turno_trabajo varchar(50), contrasenia varchar(255)!, reset_password_token, reset_password_expires, reset_password_attempts int! default 0, restaurante_id int → Restaurantes (null solo superadmin), sucursal_id int → Sucursales (null para el admin de restaurante) |
| Pedidos | id PK, fecha date!, hora time!, modalidad enum!, estado enum! default solicitado, valor_total numeric(10,2)!, cliente_id int! → Clientes, empleado_id int → Empleados, empleado_preparacion_id int → Empleados, sucursal_id int! → Sucursales |
| DetallePedidos | id PK, pedido_id int! → Pedidos, producto_id int! → Productos, cantidad int!, precio_unitario numeric(10,2)!, subtotal numeric(10,2)! |
| Pagos | id PK, pedido_id int! **único** → Pedidos, fecha timestamptz!, valor numeric(10,2)!, metodo_pago enum!, numero_referencia varchar(100), estado enum! default pendiente |
| FotosPerfil | cliente_id int PK → Clientes, datos bytea!, tipo varchar(20)! (image/jpeg, image/png, image/webp) |
| TransaccionesPayphone | id PK, pedido_id int! → Pedidos, client_tx_id varchar(50)! **único**, monto numeric(10,2)!, estado enum! default iniciada, payphone_id bigint, codigo_autorizacion varchar(50) |
| CredencialesBiometricas | id PK, cliente_id int! → Clientes, token_hash varchar(64)! (SHA-256 hex), dispositivo varchar(100), ultimo_uso timestamptz! |
| CarritoItems | (cliente_id, producto_id) PK compuesta, ambas → Clientes y Productos, cantidad int! (1–50), posicion int! default 0 |

#### 13.3.3 Claves foráneas, índices y seguridad

- `ON DELETE`: Productos→Categorias **RESTRICT**; Pedidos→Clientes **RESTRICT**; Pedidos→Empleados (ambas) **SET NULL**; DetallePedidos→Pedidos **CASCADE** y →Productos **RESTRICT**; Pagos, TransaccionesPayphone→Pedidos **CASCADE**; FotosPerfil, CredencialesBiometricas, CarritoItems→Clientes **CASCADE**; CarritoItems→Productos **CASCADE**; Sucursales→Restaurantes, Categorias/Productos/Pedidos→Sucursales y Empleados→Restaurantes/Sucursales **RESTRICT**.
- Índice en cada clave foránea, en `Pedidos.fecha` y en `Pedidos (sucursal_id, fecha)`.
- En Supabase: RLS activado en todas las tablas **sin políticas** y permisos revocados a `anon` y `authenticated`; solo el backend (dueño de las tablas, por `DATABASE_URL`) lee y escribe.

#### 13.3.4 Migraciones (Sequelize, `src/migrations/*.cjs`, 26 en orden)

Crear categorías, productos, clientes, empleados, pedidos, detalle_pedidos, pagos → ajustes de `tipo_cliente` → imagen de producto → recuperación de contraseña → `empleado_preparacion_id` → intentos de OTP → RLS y revocación de permisos → `imagen_url` reemplazada por `imagen_codigo` → estado de pago `reembolsado` → índices de claves foráneas → restaurar textos escapados → aceptación legal → `eliminado_en` → FotosPerfil → TransaccionesPayphone → CredencialesBiometricas → CarritoItems → Restaurantes y Sucursales (con el restaurante y la sucursal iniciales, `sucursal_id` en categorías, productos, pedidos y empleados, y únicos por sucursal). En una reconstrucción desde cero se pueden fusionar en una sola migración que cree el esquema final de 13.3.2.

### 13.4 Algoritmos y flujos del backend

**Inicio de sesión.** Buscar cliente por correo (minúsculas) o identificación, excluyendo eliminados; si no, empleado. Comparar con bcrypt. Fallo → 401 "Credenciales inválidas" (mismo mensaje en ambos casos). Éxito → JWT y `user` sin secretos con `rol`.

**Recuperación (OTP).** `forgot-password`: si el correo existe (cliente o empleado), generar 6 dígitos con `crypto.randomInt`, guardar `HMAC-SHA256(JWT_SECRET, otp)`, vencimiento a 15 min e intentos 0, y enviarlo por correo (API de Brevo si hay `BREVO_API_KEY`; si no, SMTP). Siempre responder el mismo mensaje, aunque el correo no exista o falle el envío; en desarrollo el OTP se escribe en el log. `reset-password` y los cambios de contraseña con `otp`: comparar en tiempo constante; si no coincide, sumar un intento y a los 5 invalidar; vencido o inválido → 400; al usarse, borrar token, vencimiento e intentos.

**Registro.** Si quien llama no es personal: exigir `acepta_terminos === true` y `version_legal === VERSION_LEGAL` (si es otra: 400 indicando que los términos se actualizaron) y guardar `legal_version` y `legal_aceptado_en`. Validar política de contraseña, tipo de cliente y unicidad ("Ya existe un cliente con esa identificación o correo electrónico").

**Ingreso biométrico.** Activar: secreto de 32 bytes aleatorios en base64url (43 caracteres); guardar `SHA-256(secreto)` en hex; credencial = `<id>.<secreto>`; si el cliente pasa de 5, borrar las de `ultimo_uso` más antiguo. Ingresar: separar id y secreto, buscar por id, comparar hashes en tiempo constante, rechazar si `ultimo_uso` tiene más de 30 días o el cliente está eliminado; rotar el secreto con un `UPDATE ... WHERE token_hash = <anterior>` (si no actualiza filas, otra petición ganó → 401) y emitir JWT. Al cambiar la contraseña del cliente (hook `afterUpdate`) o eliminar la cuenta se borran todas sus credenciales.

**Crear pedido.** En una transacción: (1) validar modalidad y que `detalles` no esté vacío; (2) agrupar por `producto_id` sumando cantidades; cada cantidad entera ≥ 1 y total por producto ≤ 50; (3) `SELECT ... FOR UPDATE` de los productos ordenados por id (evita interbloqueos); (4) cada producto debe existir, estar `disponible` y tener stock suficiente; (5) descontar stock, `precio_unitario` = precio vigente, `subtotal` = round2(precio × cantidad), total = round2(Σ subtotales); (6) crear el pedido `solicitado` con fecha y hora locales; (7) si quien crea es cliente: `cliente_id` del token, sin empleados, y borrar su carrito. Si es personal: `cliente_id` obligatorio y existente, y la sucursal del pedido en su alcance. Sucursal inactiva o restaurante suspendido: 400 "Esta sucursal no está recibiendo pedidos por ahora" (RN-22).

**Actualizar pedido.** Validar la transición (tabla 5.1); desde `confirmado` exigir `empleado_id`; el cocinero no cancela (403). Al cancelar, en la misma transacción: devolver el stock de cada detalle una sola vez y pasar el pago `pendiente` → `rechazado` y `aprobado` → `reembolsado`. Estados finales no admiten cambios.

**Eliminar pedido.** Solo `solicitado` o `cancelado` y sin pago; si no estaba cancelado, devolver el stock.

**Pago manual.** Uno por pedido; `valor` igual a `valor_total`; pedido `confirmado` o posterior y no cancelado. Si lo registra un cliente: solo de sus pedidos y queda `pendiente` siempre. No se aprueba el pago de un pedido cancelado. (RN-14, referencia obligatoria con tarjeta o transferencia, lo valida el módulo de administración, no la API.)

**Pago con Payphone.** `preparar`: pedido del cliente, no cancelado, sin pago aprobado ni reembolsado; crear la transacción `iniciada` con `client_tx_id = "SP<pedido>-<12 hex>"` y llamar a `POST {PAYPHONE_API_URL}/api/button/Prepare` con `Authorization: Bearer PAYPHONE_TOKEN` y `{amount, amountWithoutTax (centavos), currency: "USD", clientTransactionId, reference, responseUrl, cancellationUrl, storeId?, lang: "es"}`; devolver `<origen de PAYPHONE_RESPONSE_URL>/pagos/payphone/ir?u=<payWithCard>`. La página `/ir` solo redirige a `https://*.payphonetodoesposible.com` y fija `Referrer-Policy: origin` (Payphone exige el `Referer` del dominio registrado). `retorno`: con `cancelado` o sin `id` marca la transacción `cancelada`; si no, llama a `POST /api/button/V2/Confirm {id, clientTxId}`; aprobado solo si `statusCode === 3`, `clientTransactionId` coincide y `amount` coincide con el monto guardado; entonces, en una transacción idempotente, marca la transacción `aprobada` (con `payphone_id` y código de autorización) y crea o actualiza el pago: tarjeta, referencia `Payphone <transactionId>`, `aprobado` (o `reembolsado` si el pedido ya estaba cancelado). La página resultante enlaza a `APP_DEEP_LINK/pedidos/<id>/pago`. Nunca se guardan datos de la tarjeta.

**Foto de perfil.** Base64 decodificado ≤ 600 KB; tipo por los primeros bytes: JPEG `FF D8 FF`, PNG `89 50 4E 47 0D 0A 1A 0A`, WebP `RIFF....WEBP`; otro → 400. Una fila por cliente (upsert).

**Carrito.** `PUT` reemplaza todo en una transacción (borrar e insertar con `posicion` = orden recibido); ignora productos inexistentes; validaciones en el contrato. Se vacía al crear pedido el cliente y al eliminar la cuenta.

**Eliminar cuenta.** Verificar contraseña; rechazar si hay pedidos que no estén entregados ni cancelados; en una transacción borrar foto, carrito y credenciales, y anonimizar: identificación `ELIMINADO-<id>`, nombres `Cliente`, apellidos `eliminado`, correo `eliminado-<id>@eliminado.invalid`, teléfono null, contraseña aleatoria con hash, datos de OTP y legales null, `eliminado_en` = ahora. La fila se conserva por los pedidos y pagos.

**Estadísticas.** Solo del alcance de quien las pide. `desde`/`hasta` opcionales en `AAAA-MM-DD` (400 si no). Clientes: los registrados (superadmin) o los que pidieron en su alcance. Ingresos = suma de pagos `aprobado` de pedidos del periodo; productos populares = top 5 por unidades sin pedidos cancelados; distribución por los 6 estados y por modalidad.

**Textos legales.** `src/legal/documentos.js` define `VERSION_LEGAL` (hoy `2026-11-16.4`), `RESPONSABLE`, `DOCUMENTOS_LEGALES` (`terminos`, `privacidad`) y `ELIMINAR_CUENTA`, cada uno `{tipo, titulo, version, secciones: [{titulo, parrafos[]}]}`. La API los sirve en JSON y `src/legal/paginas.js` genera el HTML público con los colores de marca (2.7, tabla de AGENTS.md). Cualquier cambio de contenido sube `VERSION_LEGAL` y obliga a aceptar de nuevo al registrarse.

### 13.5 App móvil (Flutter)

| Tema | Especificación |
| --- | --- |
| Proyecto | Paquete `sabor_politecnico`, Dart SDK ^3.12.2, solo Android e iOS. ID `com.saborpolitecnico.app`; nombre "Sabor Politécnico". |
| Dependencias | flutter_bloc ^9.1.1, equatable ^3, get_it ^9.3.0, go_router ^18.1.4, dio ^5.11.1, flutter_secure_storage ^11.2.0, google_fonts ^8.2.1, share_plus ^13.3.1, image_picker ^1.2.4, url_launcher ^6.3.3, local_auth ^3.0.2, flutter_localizations; dev: bloc_test, mocktail, flutter_lints ^6. |
| Arquitectura | Clean Architecture por feature (`data` / `domain` / `presentation`) con MVVM (Cubit). Detalle, convenciones y reglas en AGENTS.md. Features: `auth`, `legal`, `menu`, `cart`, `orders`, `profile`. |
| URL de la API | `--dart-define=API_BASE_URL=<servidor>/api/v1`; por defecto `http://10.0.2.2:3000/api/v1` (emulador Android) o `http://localhost:3000/api/v1` (iOS). |
| Rutas | `/splash`, `/login`, `/registro`, `/recuperar-contrasenia`; con sesión (barra inferior): `/menu`, `/menu/sucursales`, `/carrito`, `/pedidos`, `/pedidos/:id`, `/pedidos/:id/pago`, `/perfil`, `/perfil/editar`, `/perfil/contrasenia`, `/perfil/privacidad`, `/perfil/pagos`; con o sin sesión: `/legal/:tipo`. |
| Sesión | JWT en `flutter_secure_storage`; cierre al vencer el `exp`, tras 5 min sin tocar la pantalla (también en segundo plano o con la app cerrada) y ante cualquier 401; estado `expired` muestra "Tu sesión expiró". |
| Tiempo real | Mis pedidos se recarga cada 3 s solo si hay pedidos en curso y la app está en primer plano. |
| Carrito | Se guarda en el servidor 500 ms después de cada cambio, con reintento; al entrar se recupera; tope por producto: stock y 50. |
| Pago | Página de Payphone en pestaña del navegador del sistema (`LaunchMode.inAppBrowserView`), nunca en webview; vuelve con el deep link `saborpolitecnico://app/pedidos/<id>/pago`. |
| Idiomas y tema | Español (por defecto) e inglés con ARB; tema claro y oscuro según el sistema; fuente Inter; colores de AGENTS.md. |
| Imágenes | `assets/images/productos/<imagen_codigo>.webp` (600×600, < 100 KB) con créditos en `image_credits.dart` y `CREDITOS_IMAGENES.md`; logo `assets/logo/SP_logo.jpg`. |
| Android | Permisos `INTERNET` y `USE_BIOMETRIC`; `MainActivity` extiende `FlutterFragmentActivity`; `launchMode="singleTask"`; intent-filter `VIEW` + `BROWSABLE` con esquema `saborpolitecnico` y host `app`; `http` permitido solo en los manifiestos de debug y profile. |
| iOS | `CFBundleDisplayName` "Sabor Politécnico"; `CFBundleURLTypes` con esquema `saborpolitecnico`; `NSFaceIDUsageDescription`, `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`; `NSAppTransportSecurity` → `NSAllowsLocalNetworking`. |

### 13.6 Configuración y despliegue

#### 13.6.1 Variables de entorno del backend

| Variable | Obligatoria | Uso |
| --- | --- | --- |
| `DATABASE_URL` | Sí | Cadena de PostgreSQL (SSL en producción). |
| `JWT_SECRET` | Sí (sin ella no arranca) | Firma del JWT y clave del HMAC del OTP. |
| `PORT` | No (3000) | Puerto HTTP. |
| `NODE_ENV` | No | `production` oculta errores internos, activa `trust proxy` y CORS estricto. |
| `JWT_EXPIRES_CLIENTE` / `JWT_EXPIRES_PERSONAL` | No (`20m` / `8h`) | Vigencia del token. |
| `CORS_ORIGIN` | En producción | Dominio(s) del módulo de administración, separados por comas (la app móvil no lo necesita). |
| `RATE_LIMIT_ENABLED` | No (`true`) | `false` en tests. |
| `APP_TIMEZONE` | No (America/Guayaquil) | Fecha y hora de los pedidos. |
| `BREVO_API_KEY` | No | Envío del OTP por la API de Brevo; si falta, se usa SMTP. |
| `SMTP_HOST`, `SMTP_PORT`, `SMTP_USER`, `SMTP_PASS`, `EMAIL_FROM` | Si no hay `BREVO_API_KEY` | Correo SMTP (Brevo, puerto 587). |
| `PAYPHONE_API_URL` | No (`https://pay.payphonetodoesposible.com`) | API de Payphone. |
| `PAYPHONE_TOKEN` | Para pagar con tarjeta | Token de la app de Payphone Developer (secreto; nunca en el repositorio). |
| `PAYPHONE_STORE_ID` | No | Tienda; sin él Payphone usa la del token. |
| `PAYPHONE_RESPONSE_URL` | Para pagar con tarjeta | `<servidor>/pagos/payphone/retorno`; su dominio debe estar registrado en Payphone como *Dominio web*. |
| `APP_DEEP_LINK` | No (`saborpolitecnico://app`) | Enlace de vuelta a la app. |

#### 13.6.2 Instalación local

Backend: `npm install`; base con `podman compose up -d` (o `docker compose`, archivo `compose.yaml`); copiar `.env.example` a `.env`; `npx sequelize-cli db:migrate`; `npm run seed`; `npm run dev`. App: `flutter pub get` y `flutter run` (el emulador Android llega al PC por `10.0.2.2`).

#### 13.6.3 Producción

- API en Railway (Node 18+, `npm start`), rama `develop` hoy; al publicar: plan con servicio siempre encendido, rama `main`, `NODE_ENV=production`.
- Base en Supabase con RLS como en 13.3.3; migraciones con `npx sequelize-cli db:migrate` apuntando a su `DATABASE_URL`.
- App: `flutter build appbundle --dart-define=API_BASE_URL=<https>/api/v1 --build-name=X.Y.Z --build-number=N`; release exige HTTPS.
- Payphone: app tipo Web en Payphone Developer con el dominio de la API; ambiente de pruebas hasta tener la cuenta del restaurante.
- Releases: al fusionar `develop` → `main` el CI corre las pruebas y crea la etiqueta `vX.Y.Z` (AGENTS.md → Versiones y releases).

### 13.7 Datos iniciales (semilla, `npm run seed`)

Categorías: Entradas, Platos Fuertes, Postres, Bebidas. Productos (código, nombre, precio, stock; `imagen_codigo` = nombre en minúsculas sin tildes con `_`):

| Categoría | Productos |
| --- | --- |
| Entradas | P001 Empanadas de Carne $4.50 (30); P005 Tequeños de Queso $4.00 (25); P006 Nachos Supremos $6.50 (20); P007 Canastitas de Verde con Camarón $5.50 (20); P008 Alitas BBQ Artesanales $6.00 (25) |
| Platos Fuertes | P002 Bandeja Paisa $14.90 (20); P009 Lomo Saltado Criollo $12.50 (25); P010 Churrasco Politécnico $11.00 (20); P011 Seco de Chivo Tradicional $9.50 (18); P012 Pollo a la Plancha con Champiñones $8.50 (30); P013 Hamburguesa Especial Sabor Poli $7.50 (35) |
| Postres | P003 Flan de Caramelo Casero $3.50 (15); P014 Cheesecake de Frutos Rojos $4.25 (20); P015 Volcán de Chocolate $4.50 (15); P016 Tres Leches de Maracuyá $3.75 (22); P017 Helado Artesanal de Paila $3.00 (30) |
| Bebidas | P004 Limonada de Coco Frappé $3.00 (50); P018 Jugo Natural de Maracuyá $2.00 (40); P019 Chicha Morada Tradicional $2.25 (35); P020 Cerveza Artesanal Poli IPA $4.00 (30); P021 Café Espresso Doble $1.75 (60); P022 Té Helado de Durazno $2.00 (45) |

Usuarios de prueba (solo desarrollo; cambiar las contraseñas antes de producción): `admin@logrod.com` (admin, `admin123`); empleados con `empleado123`: `empleado@logrod.com`, `luis.morales@`, `sofia.ramirez@` (mesero), `jorge.torres@`, `laura.diaz@` (cajero), `roberto.sanchez@`, `maria.lopez@` (cocinero), `pedro.garcia@` (chef → rol empleado), todos `@logrod.com`; cliente `cliente@logrod.com` / `cliente123`. Las descripciones exactas están en `src/seeders/seed.js`.

### 13.8 Verificación de una reconstrucción

Una reconstrucción es correcta cuando:

1. La suite del backend (`npm test`, Vitest + Supertest, 300 pruebas, contra una base `logrod_test` que se recrea con las migraciones) pasa completa. Cubre seguridad y propiedad de datos, pedidos y stock, pagos y Payphone (simulado), OTP, sesión, biometría, perfil, carrito, privacidad, legal y que el contrato OpenAPI coincide con las rutas.
2. La suite de la app (`flutter test`, 242 pruebas) pasa y `flutter analyze` queda sin errores.
3. Se cumplen los criterios de aceptación de la sección 6 con la semilla de 13.7.

## 14. Aprobación del documento

| Rol | Nombre | Firma | Fecha |
| --- | --- | --- | --- |
| Elaborado por (desarrollador) | | | |
| Revisado por (docente de la asignatura) | | | |
| Aprobado por (responsable del restaurante) | | | |
