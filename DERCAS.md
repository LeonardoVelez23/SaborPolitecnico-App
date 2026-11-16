# DERCAS — Sabor Politécnico (LogRod): sistema de pedidos del restaurante universitario

6 de noviembre de 2026

## 1. Introducción

| Campo | Detalle |
| --- | --- |
| Proyecto | Sabor Politécnico (repositorios logrod_backend y logrod_frontend) |
| Tipo de documento | DERCAS — Documento de Especificaciones, Requerimientos y Criterios de Aceptación de Software |
| Versión del documento | 1.0 |
| Fuente | Código fuente de ambos repositorios (julio–agosto 2026) |

### 1.1 Propósito

Este documento especifica los requerimientos funcionales y no funcionales de Sabor Politécnico y los criterios para aceptar el software. Se elaboró a partir del código ya construido, por lo que describe lo que el sistema hace hoy y marca lo que falta validar.

### 1.2 Alcance del producto

Sabor Politécnico digitaliza la venta de comida del restaurante universitario:

**catálogo → carrito → pedido → preparación en cocina → entrega → pago → historial y estadísticas.**

La versión actual atiende a la comunidad universitaria (estudiantes, docentes, personal administrativo) y a personas externas como clientes, y a cinco perfiles de personal: administrador, empleado, cajero, cocinero y mesero. Se entrega como aplicación web Angular con renderizado en servidor (SSR) sobre una API REST Express y una base de datos PostgreSQL.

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
| SSR | Server-Side Rendering: la página se genera en el servidor antes de llegar al navegador. |
| RF / RNF / RN / CA | Requerimiento funcional / no funcional / regla de negocio / criterio de aceptación. |

### 1.4 Referencias

- Repositorio logrod_backend (Express 5, Sequelize 6, PostgreSQL).
- Repositorio logrod_frontend (Angular 22, Bootstrap 5, SSR en Netlify) y su nota de arquitectura front.txt.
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
| M4 Pagos | Registro de pago por pedido y pasarela de pago simulada |
| M5 Seguimiento | Vista del cliente con estado de sus pedidos actualizado cada 3 segundos |
| M6 Reportes | Dashboard de estadísticas e historial de ventas por calendario |

### 2.4 Restricciones

- Backend en Node.js 18 o superior, Express 5 y Sequelize 6 sobre PostgreSQL.
- Frontend en Angular 22 con componentes standalone y SSR, desplegado en Netlify.
- API publicada en Railway; base de datos en Supabase (PostgreSQL).
- Correo transaccional por SMTP (Brevo por defecto).
- Imágenes de producto: van empaquetadas en la app móvil (`assets/images/productos/<imagen_codigo>.webp`); la API solo guarda y envía `imagen_codigo`. Una imagen nueva requiere publicar una versión nueva de la app.

### 2.5 Supuestos y dependencias

- Existe al menos un empleado con cargo admin creado por el seeder.
- Los servicios externos (Supabase, Railway, Netlify, Brevo) están disponibles y con credenciales válidas en las variables de entorno.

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
| RF-27 | Actualización en vivo | La vista de seguimiento consultará el servidor cada 3 segundos sin recargar la página. | cliente | Media |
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
| Usabilidad | RNF-12 | La interfaz estará en español y se adaptará a celular y escritorio con Bootstrap 5. | Cumple |
| Usabilidad | RNF-13 | El sistema mostrará mensajes claros de éxito y error mediante notificaciones (toast). | Cumple |
| Usabilidad | RNF-14 | El menú mostrará solo las opciones permitidas para el rol activo. | Cumple |
| Disponibilidad | RNF-15 | El sistema estará disponible en horario de atención, sujeto a los planes de Railway, Netlify y Supabase. | Por validar |
| Mantenibilidad | RNF-16 | El backend separará rutas, controladores, modelos, middlewares y servicios. | Cumple |
| Mantenibilidad | RNF-17 | El esquema de base de datos se versionará con migraciones de Sequelize. | Cumple |
| Mantenibilidad | RNF-18 | El código se analizará con SonarQube/SonarCloud. | Cumple (backend) |
| Mantenibilidad | RNF-19 | El frontend tendrá pruebas unitarias con Vitest y reporte de cobertura; el backend tendrá pruebas automatizadas. | Parcial: el backend tiene pruebas de seguridad (Vitest + Supertest); faltan las de pedidos y catálogo |
| Portabilidad | RNF-20 | El frontend funcionará en las últimas versiones de Chrome, Edge y Firefox. | Por validar |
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
| RN-14 | En el panel, un pago con tarjeta o transferencia exige número de referencia. |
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
| CA-04 | RF-04 | **Dado** un token vencido, **cuando** el frontend hace una petición, **entonces** el interceptor recibe 401, cierra la sesión y redirige al login. |
| CA-05 | RF-05 | **Dado** un correo no registrado, **cuando** se solicita recuperación, **entonces** la respuesta es la misma que para un correo registrado. |
| CA-06 | RF-05 | **Dado** un OTP con más de 15 minutos, **cuando** se usa para restablecer la contraseña, **entonces** la API responde 400 y la contraseña no cambia. |
| CA-07 | RF-06, RN-16 | **Dado** un cliente autenticado, **cuando** intenta editar el perfil de otro cliente, **entonces** la API responde 403. |
| CA-08 | RF-07 | **Dado** un usuario cajero, **cuando** intenta abrir Control de Usuarios, **entonces** el guard lo impide y la API responde 403 a GET /empleados. |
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
| CA-23 | RF-27 | **Dado** un pedido abierto en Seguimiento, **cuando** el personal lo marca listo, **entonces** el cliente ve el cambio en 3 segundos o menos sin recargar. |
| CA-24 | RF-30, RN-13 | **Dados** un pago aprobado de $10 y uno pendiente de $5, **cuando** se abre el dashboard, **entonces** los ingresos muestran $10. |
| CA-25 | RF-33 | **Dada** una fecha con formato distinto de AAAA-MM-DD, **cuando** se piden estadísticas, **entonces** la API responde 400. |
| CA-26 | RF-34 | **Dado** un mes con ventas en 3 días, **cuando** se abre el historial, **entonces** el calendario marca esos 3 días y al elegir uno lista sus pedidos. |

### 6.2 Criterios de aceptación no funcionales

| ID | RNF | Criterio |
| --- | --- | --- |
| CA-27 | RNF-01 | Ninguna fila de Clientes ni Empleados guarda la contraseña en texto plano. |
| CA-28 | RNF-02 | Todas las rutas protegidas responden 401 sin token y 403 con un rol no permitido. |
| CA-29 | RNF-03 | Un nombre de producto con etiquetas script se guarda tal cual, la API lo devuelve igual y ni la web ni la app lo ejecutan al mostrarlo. |
| CA-30 | RNF-10 | Una prueba de carga con 50 usuarios concurrentes da un percentil 95 menor a 2 segundos. |
| CA-31 | RNF-12 | Las pantallas de catálogo, seguimiento y pedidos se usan sin desplazamiento horizontal a 360 px de ancho. |

### 6.3 Criterio global de aceptación

El sistema se acepta cuando cumple todos los criterios de los requerimientos de prioridad Alta y al menos el 80 % de los demás, y cuando los hallazgos de seguridad de la sección 11 están resueltos o aceptados por escrito.

## 7. Especificación de la solución

### 7.1 Arquitectura seleccionada

El sistema es cliente-servidor en capas. El frontend usa MVVM con Signals de Angular y componentes standalone; el backend es una API REST con capas de rutas, middlewares, controladores y modelos.

```mermaid
flowchart TB
    U[Navegador del usuario]
    subgraph FE[Frontend · Angular 22 con SSR · Netlify]
        G[Guards<br/>authGuard, roleGuard] --> V[Vistas<br/>9 pantallas standalone, MVVM con Signals]
        V --> S[Servicios HTTP<br/>7 servicios de API con RxJS]
        S --> I[Interceptor JWT<br/>añade Bearer token; 401 cierra sesión]
    end
    subgraph BE[Backend · API REST Express 5 · Railway]
        M[Middlewares<br/>Helmet, CORS, sanitizador XSS] --> R[Rutas y permisos<br/>verifyToken, restrictTo]
        R --> C[Controladores<br/>8 controladores, reglas y transacciones]
        C --> MO[Modelos Sequelize<br/>7 modelos y migraciones]
    end
    U --> FE
    I -- HTTPS · JSON · /api/v1 --> M
    MO --> PG[(PostgreSQL<br/>Supabase, SSL)]
    C --> BR[Brevo SMTP<br/>correo con el OTP]
```

Cada petición pasa por el interceptor, que añade el token, y luego por los middlewares y los permisos de la ruta antes de llegar al controlador.

### 7.2 Modelo de datos

| Entidad | Campos principales | Relaciones |
| --- | --- | --- |
| Categoria | nombre (único) | Tiene muchos Productos |
| Producto | codigo (único), nombre, descripcion, precio, cantidad_disponible, estado, imagen_codigo | Pertenece a Categoria |
| Cliente | identificacion, nombres, apellidos, correo, telefono, tipo_cliente, contrasenia | Tiene muchos Pedidos |
| Empleado | identificacion, nombres, apellidos, correo, telefono, cargo, turno_trabajo, contrasenia | Responsable y preparador de Pedidos |
| Pedido | fecha, hora, modalidad, estado, valor_total | Pertenece a Cliente y a dos Empleados; tiene Detalles y un Pago |
| DetallePedido | cantidad, precio_unitario, subtotal | Une Pedido con Producto |
| Pago | fecha, valor, metodo_pago, numero_referencia, estado | Uno por Pedido |
| FotoPerfil | datos (bytes), tipo | Una por Cliente (opcional); se borra con la cuenta |
| CarritoItem | cantidad, posicion | Une Cliente con Producto; se vacía al crear el pedido y al eliminar la cuenta |
| TransaccionPayphone | client_tx_id, monto, estado, payphone_id, codigo_autorizacion | Intentos de pago con tarjeta de un Pedido; sin datos de la tarjeta |

### 7.3 Tecnologías y herramientas

| Capa | Tecnología |
| --- | --- |
| Frontend | Angular 22, TypeScript 6, RxJS 7.8, Bootstrap 5.3, Bootstrap Icons, Angular SSR |
| Backend | Node.js 18+, Express 5, Sequelize 6, bcryptjs, jsonwebtoken, Helmet, Multer, Nodemailer, AWS SDK S3 |
| Base de datos | PostgreSQL en Supabase |
| Pruebas y calidad | Vitest con cobertura V8 (frontend), SonarQube (backend), Prettier |
| Despliegue | Netlify (frontend), Railway (backend), Supabase (datos e imágenes) |
| Control de versiones | Git |

## 8. Interfaces externas

### 8.1 Interfaces de usuario

| Ruta | Pantalla | Roles |
| --- | --- | --- |
| /login | Inicio de sesión y registro de cliente | Público |
| /forgot-password, /reset-password | Solicitud de OTP y nueva contraseña | Público |
| /catalog | Catálogo por categoría, carrito y envío del pedido | Usuario autenticado |
| /tracking | Mis pedidos, detalle, pago en línea simulado y cancelación | Usuario autenticado |
| /admin/dashboard | Estadísticas con filtro de fechas | admin, empleado, cajero |
| /admin/orders | Tablero de pedidos, asignación, cambio de estado, pedido asistido y cobro | admin, empleado, cajero, cocinero, mesero |
| /admin/historial | Calendario de ventas y detalle por día | admin, empleado, cajero |
| /admin/products | Productos, categorías e imágenes | admin |
| /admin/usuarios | Empleados y clientes | admin |

El layout principal incluye el modal Mi perfil, donde cada usuario edita sus datos y cambia su contraseña con OTP.

### 8.2 Interfaces de software (API REST)

Base: /api/v1. Formato JSON con la forma {success, message, data}. Las rutas protegidas exigen la cabecera Authorization: Bearer token.

| Método | Endpoint | Acceso |
| --- | --- | --- |
| GET | /health | Público |
| POST | /auth/login | Público |
| POST | /auth/forgot-password | Público |
| POST | /auth/reset-password | Público |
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
| GET, PUT | /perfil | cliente |
| GET, PUT | /carrito | cliente |
| GET, PUT, DELETE | /perfil/foto | cliente |
| POST | /pagos/payphone/preparar | cliente |
| GET | /pagos/mios | cliente |
| GET | /privacidad/mis-datos | cliente |
| DELETE | /privacidad/mi-cuenta | cliente |
| GET | /pedidos/stats?desde&hasta | admin, empleado, cajero |
| GET | /pedidos | Todo el personal |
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

### 8.3 Interfaces de comunicación y servicios externos

| Servicio | Uso | Protocolo |
| --- | --- | --- |
| PostgreSQL en Supabase | Base de datos | TCP con SSL en producción |
| Brevo | Correo con el OTP | SMTP, puerto 587 |
| Payphone (ambiente de pruebas) | Pago con tarjeta: botón de pago por redirección (Prepare / Confirm) | HTTPS |
| Railway | Hosting de la API | HTTPS |
| Netlify | Hosting del frontend con SSR | HTTPS |

## 9. Otros requisitos

### 9.1 Leyes a considerar

- Ley Orgánica de Protección de Datos Personales (LOPDP) del Ecuador: el sistema guarda identificación, nombres, correo y teléfono de clientes y empleados.
- Si se pasa a cobro real con tarjeta, el proveedor de pagos deberá cumplir PCI DSS; el sistema no debe guardar datos de tarjeta.

### 9.2 Licenciamiento, instalación y estándares

- Backend con licencia ISC (package.json); todas las dependencias son de código abierto.
- Instalación: npm install, copiar .env.example a .env, ejecutar migraciones con sequelize-cli, npm run seed y npm run dev en el backend; npm install y npm start en el frontend.
- Formato de código con Prettier y EditorConfig en el frontend; análisis estático con SonarQube en el backend.

### 9.3 Documentación a entregar

- Este DERCAS.
- README de cada repositorio con instalación y variables de entorno.
- Documentación de la API (pendiente: no existe Swagger/OpenAPI).
- Reporte de cobertura de pruebas del frontend (carpeta coverage).

## 10. Matriz de trazabilidad

| Módulo | Requerimientos funcionales | Reglas | Criterios de aceptación | Pantalla |
| --- | --- | --- | --- | --- |
| M1 Seguridad y usuarios | RF-01 a RF-08 | RN-15, RN-16, RN-18 | CA-01 a CA-08 | /login, /forgot-password, /reset-password, /admin/usuarios |
| M2 Catálogo | RF-09 a RF-12 | RN-17 | CA-09, CA-10 | /catalog, /admin/products |
| M3 Pedidos | RF-13 a RF-20 | RN-01 a RN-08, RN-19 | CA-11 a CA-18 | /catalog, /admin/orders |
| M4 Pagos | RF-21 a RF-25 | RN-09 a RN-12, RN-14 | CA-19 a CA-22 | /tracking, /admin/orders |
| M5 Seguimiento | RF-26 a RF-28 | RN-01 | CA-23 | /tracking |
| M6 Reportes | RF-29 a RF-34 | RN-13 | CA-24 a CA-26 | /admin/dashboard, /admin/historial |

## 11. Aspectos pendientes y observaciones del código

La revisión del código encontró 20 puntos (los 11 a 18 en la revisión del 11-11-2026 y los 19 y 20 el 12-11-2026) que impiden cumplir algunos requerimientos o debilitan la seguridad. Los de severidad Alta deben resolverse antes de aceptar el sistema.

| N.º | Observación | Afecta | Severidad | Propuesta |
| --- | --- | --- | --- | --- |
| 1 | El cliente ve el botón Cancelar en Seguimiento, pero PUT /pedidos/:id no incluye el rol cliente y responde 403. | RF-19 | Alta | **Decidido (12-11-2026): el cliente no cancela un pedido una vez hecho.** La API ya lo impide; falta quitar el botón Cancelar de la web. |
| 2 | GET /pedidos solo admite personal; el cliente arma Mis pedidos desde el almacenamiento del navegador y pierde su lista al cambiar de equipo. | RF-26 | Alta | Crear GET /pedidos/mios filtrado por el cliente del token. **Resuelto (12-11-2026).** Falta que la web use la nueva ruta. |
| 3 | GET /pedidos/:id, /pagos/:id y /pagos/pedido/:pedidoId no verifican que el pedido sea del usuario: cualquier cuenta puede ver pedidos y pagos ajenos. | RNF-02 | Alta | Validar propiedad cuando el rol es cliente. **Resuelto (11-11-2026).** |
| 4 | POST /pedidos toma cliente_id del cuerpo: un cliente podría crear pedidos a nombre de otro. | RF-14 | Alta | Usar el id del token cuando el rol es cliente. **Resuelto (12-11-2026).** |
| 5 | Un cliente puede registrar un pago con estado aprobado directamente; la pasarela simulada además muestra éxito aunque la API rechace el pago. | RF-22, RN-13 | Alta | Forzar estado pendiente para clientes y mostrar el error real. **Backend resuelto (11-11-2026): el pago del cliente queda pendiente y solo de sus pedidos. Desde el 13-11-2026 el pago con tarjeta lo aprueba solo el backend tras confirmar con Payphone. Falta que la web muestre el error real.** |
| 6 | El secreto JWT tiene un valor por defecto escrito en el código. | RNF-07 | Alta | Exigir JWT_SECRET y detener el arranque si falta. **Resuelto (11-11-2026).** |
| 7 | CORS acepta cualquier origen (\*) si no se configura CORS_ORIGIN. | RNF-04 | Media | Fijar el dominio de Netlify en producción. **Resuelto (12-11-2026).** CORS_ORIGIN admite varios dominios; sin configurar, en producción no acepta orígenes web. |
| 8 | El OTP se guarda en texto plano y no hay límite de intentos ni de peticiones al login. | RF-05, RNF-02 | Media | Guardar el OTP con hash y limitar intentos. **Resuelto (11-11-2026): HMAC, 5 intentos y límite de peticiones en /auth.** |
| 9 | El backend no tiene pruebas automatizadas (el script test solo imprime un error). | RNF-19 | Media | Agregar pruebas de controladores con Jest o Vitest y Supertest. **En curso: 28 pruebas de seguridad.** |
| 10 | No existe documentación OpenAPI de la API. | 9.3 | Baja | Agregar Swagger. |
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

**Estado: planificado, no implementado.** Decisión del 16-11-2026: Sabor Politécnico pasará a ser una **plataforma** que usan **varios restaurantes** (negocios distintos), cada uno con una o más **sucursales**. Una cadena es el caso de un restaurante con varias sucursales. Los requerimientos de las secciones 3 a 6 siguen vigentes hasta que esta ampliación se implemente; entonces se integrarán en ellas.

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
- **Panel web:** panel de superadmin; selector de sucursal para el admin de restaurante; vistas limitadas a la sucursal para el resto del personal.

## 13. Aprobación del documento

| Rol | Nombre | Firma | Fecha |
| --- | --- | --- | --- |
| Elaborado por (desarrollador) | | | |
| Revisado por (docente de la asignatura) | | | |
| Aprobado por (responsable del restaurante) | | | |
