# SaborHub — app móvil

**Una plataforma de pedidos anticipados multi-restaurante para retiro y consumo en el local, que integra la operación del restaurante (mesas, cocina y caja).**

Este repo es la **app móvil** (Flutter) de los clientes y del personal del local (mesero, cocina y caja).

App de pedidos del restaurante universitario para **Android e iOS** (Flutter). Consume la API de [`SaborHub_backend`](https://github.com/LeonardoVelez23/SaborHub_backend).

El cliente se registra, ve el menú, arma su carrito, hace el pedido, lo sigue en vivo, lo paga con tarjeta (Payphone, ambiente de pruebas) y gestiona su perfil, sus pagos y sus datos personales.

## Ejecutar

```bash
flutter pub get
# Backend local (npm run dev en logrod_backend)
flutter run
# Backend publicado en Railway
flutter run --dart-define=API_BASE_URL=https://restaurantespambackend-production.up.railway.app/api/v1
```

Antes de dar una tarea por terminada: `flutter analyze` sin errores y `flutter test` en verde.

## Arquitectura

Clean Architecture **por features** (`auth`, `legal`, `menu`, `cart`, `orders`, `profile`) con **MVVM** en la presentación:

```
View → ViewModel (Cubit) → UseCase → Repository (contrato) → RepositoryImpl → DataSource
```

```
presentation  →  domain  ←  data
```

Detalles, convenciones y colores en [`AGENTS.md`](AGENTS.md); requerimientos en [`DERCAS.md`](../SaborHub/DERCAS.md) (en la carpeta raíz SaborHub).

## Principios SOLID

La arquitectura aplica SOLID. Cada principio, con ejemplos del código:

| Principio | Qué significa | Cómo se aplica en la app |
|---|---|---|
| **S** — Responsabilidad única | Cada clase tiene un solo motivo para cambiar. | Un caso de uso por acción (`GetMyPaymentsUseCase`, `StartCardPaymentUseCase`). Las vistas solo dibujan, los ViewModels manejan el estado, los DataSources hablan con la API y los Models convierten JSON. |
| **O** — Abierto/cerrado | Se extiende sin modificar lo que ya funciona. | Un feature nuevo se agrega como carpeta propia y se registra en `app/di/` y `app/router/`. "Mis pagos" se sumó sin cambiar Perfil más allá de un enlace. |
| **L** — Sustitución de Liskov | Una implementación puede reemplazar a otra sin romper a quien la usa. | Los ViewModels reciben contratos (`OrdersRepository`, casos de uso); en los tests se sustituyen por mocks (`mocktail`) y el comportamiento se mantiene. |
| **I** — Segregación de interfaces | Nadie depende de métodos que no usa. | Un contrato por feature (`MenuRepository`, `OrdersRepository`, `ProfileRepository`…) en lugar de un repositorio global. Un feature no importa archivos internos de otro; lo compartido va en `core/` o `shared/`. |
| **D** — Inversión de dependencias | Lo de alto nivel depende de abstracciones, no de detalles. | `domain` es Dart puro y define los contratos; `data` los implementa con Dio y `flutter_secure_storage`; `get_it` (`app/di/injection.dart`) los conecta. Ninguna vista ni ViewModel conoce Dio. |

### Reglas para mantenerlo

- No poner lógica de negocio en las vistas ni llamadas HTTP en los ViewModels.
- `domain` no importa `package:flutter`, `data` ni paquetes HTTP.
- Un caso de uso nuevo por cada acción de negocio nueva.
- Dependencias siempre por constructor y registradas en `app/di/`.
- Si un contrato empieza a mezclar responsabilidades, dividirlo.

### Mejoras pendientes

- Separar los pagos de `OrdersRepository` en un `PaymentsRepository` propio (I).
- Dividir `order_status_chip.dart`, que junta textos y colores de pedidos y pagos (S).

## Tests

```bash
flutter test
```

Replican la estructura de `lib/` en `test/`: modelos, datasources (con un adaptador HTTP falso), ViewModels con `bloc_test` y vistas con `flutter_test`.
