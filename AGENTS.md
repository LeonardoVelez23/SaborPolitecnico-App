# AGENTS.md — Sabor Politécnico

Guía para asistentes de IA y desarrolladores que trabajan en este proyecto.

## Proyecto

- App móvil en **Flutter** (paquete Dart: `sabor_politecnico`).
- Plataformas objetivo: **solo Android e iOS**. No agregar web ni escritorio.
- Gestor de estado: **por definir** (recomendado: Riverpod). Actualizar esta sección al decidirlo.

## Repositorios del ecosistema

| Componente | Repositorio |
|---|---|
| App móvil (este proyecto) | https://github.com/LeonardoVelez23/SaborPolitecnico-App.git |
| Backend (API) | https://github.com/LeonardoVelez23/logrod_backend.git |
| Admin web / módulo de administración web | https://github.com/LeonardoVelez23/SaborpolitecnicoAdmin.git |

- La app móvil consume la API del backend. Los contratos de endpoints y modelos deben mantenerse alineados con `logrod_backend`.
- Ante dudas sobre la forma de los datos, revisar el backend antes de inventar campos en `data/models/`.

## Arquitectura

Clean Architecture organizada **por features**, con **MVVM** en la capa de presentación.

```
lib/
├── main.dart
├── app/            # Arranque: di/, router/, theme/
├── core/           # Común sin UI: constants/, errors/, network/, extensions/, utils/
├── shared/widgets/ # Widgets reutilizables entre features
└── features/<feature>/
    ├── data/
    │   ├── datasources/   # Acceso a API / almacenamiento local
    │   ├── models/        # DTOs (fromJson/toJson, toEntity)
    │   └── repositories/  # Implementaciones de los contratos de domain
    ├── domain/
    │   ├── entities/      # Objetos de negocio inmutables
    │   ├── repositories/  # Contratos abstractos
    │   └── usecases/      # Una acción de negocio por clase
    └── presentation/
        ├── viewmodels/    # Estado y lógica de UI
        ├── views/         # Pantallas
        └── widgets/       # Widgets propios del feature
```

Features actuales: `auth`, `menu`, `cart`, `orders`, `profile`.

### Regla de dependencias

```
presentation  →  domain  ←  data
```

- `domain` es **Dart puro**: no importa `package:flutter`, ni `data`, ni `presentation`, ni paquetes HTTP/BD.
- `presentation` solo habla con `domain` (use cases y entities), nunca con `data` directamente.
- `data` implementa los contratos de `domain` y convierte models ↔ entities.
- Un feature no importa archivos internos de otro feature. Lo compartido va en `core/` o `shared/`.
- Las dependencias se registran en `app/di/`.

### Flujo

```
View → ViewModel → UseCase → Repository (contrato) → RepositoryImpl → DataSource
```

- Las Views no contienen lógica de negocio; solo renderizan el estado del ViewModel y le delegan eventos.
- Los errores de `data` se convierten en `Failure` (definidos en `core/errors/`) antes de llegar a `presentation`.

## Convenciones de nombres

| Tipo | Archivo | Clase |
|---|---|---|
| Entity | `product.dart` | `Product` |
| Model | `product_model.dart` | `ProductModel` |
| Contrato repo | `menu_repository.dart` | `MenuRepository` |
| Implementación repo | `menu_repository_impl.dart` | `MenuRepositoryImpl` |
| DataSource | `menu_remote_datasource.dart` | `MenuRemoteDataSource` |
| UseCase | `get_products_usecase.dart` | `GetProductsUseCase` |
| ViewModel | `menu_viewmodel.dart` | `MenuViewModel` |
| View | `menu_view.dart` | `MenuView` |

- Archivos en `snake_case`, clases en `PascalCase`.
- Imports con `package:sabor_politecnico/...` (no rutas relativas entre capas).

## Crear un feature nuevo

1. Crear `lib/features/<nombre>/` con las subcarpetas `data/`, `domain/` y `presentation/` de arriba.
2. Empezar por `domain`: entities → contrato del repositorio → use cases.
3. Implementar `data`: models → datasources → repository impl.
4. Implementar `presentation`: viewmodel → view → widgets.
5. Registrar dependencias en `app/di/` y la ruta en `app/router/`.
6. Agregar tests en `test/features/<nombre>/` replicando la estructura de `lib/`.

## Comandos

```bash
flutter pub get          # Instalar dependencias
flutter run              # Ejecutar en el dispositivo/emulador conectado
flutter analyze          # Análisis estático (debe quedar sin errores)
dart format .            # Formatear código
flutter test             # Ejecutar tests
```

Antes de dar una tarea por terminada: `flutter analyze` sin errores y `flutter test` en verde.

## Notas de plataforma

- iOS solo puede compilarse y firmarse en macOS con Xcode (o CI con runners macOS).
- Configuraciones nativas (permisos, íconos, notificaciones) van en `android/` e `ios/`.

@DERCAS.md
@CLAUDE.md



