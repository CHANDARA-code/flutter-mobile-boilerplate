# Project: Enterprise Flutter Repository Pattern Boilerplate

## Architecture
Clean Architecture with enterprise multi-tier Repository Pattern and decoupled Provider state management:
- **Core Layer (`lib/core/`)**:
  - `design_system/`: Design tokens (colors, typography, spacing, radii, shadows), `AppThemeExtension`, reusable atomic components (`AppButton`, `AppTextField`, `AppCard`, `AppBadge`, `AppLoader`, `AppErrorStateView`, `AppDialog`), responsive layout utilities (`ResponsiveLayout`).
  - `network/`: Dio client, Interceptor pipeline (`LoggingInterceptor`, `AuthTokenInterceptor`, `ErrorInterceptor`, `OfflineRetryInterceptor`), offline queue.
  - `error/`: Failure hierarchy (`DomainFailure`, `ServerFailure`, `NetworkFailure`, `UnauthorizedFailure`, `CacheFailure`, `ValidationFailure`).
  - `flavors/`: `FlavorConfig`, `AppFlavor` (`dev`, `uat`, `prod`), flavor banner/ribbon widgets.
  - `env/`: `Envied` type-safe obfuscated environment configurations (`EnvDev`, `EnvUat`, `EnvProd`).
  - `observability/`: `IObservabilityService`, `ICrashlyticsService`, `IAnalyticsService` with testable hermetic implementations.
- **Features Layer (`lib/features/`)**:
  - `posts/`:
    - `data/`: `PostModel`, `CommentModel`, `PostRemoteDataSource`, `PostLocalDataSource`, `PostMemoryCache`, `PostRepositoryImpl`, `CommentRepositoryImpl`.
    - `domain/`: `PostEntity`, `CommentEntity`, `PostRepository`, `CommentRepository`, `DataSourceOrigin` (`ramCacheL1`, `localDbL2`, `remoteApiL3`).
    - `presentation/`: `PostFeedViewModel`, `PostDetailViewModel`, `ThemeViewModel`, `FlavorViewModel`, `PostFeedScreen`, `PostDetailScreen`, CRUD Dialogs, Search Filter, Origin Badges.
- **Flavors / Entrypoints (`lib/flavors/` & `lib/main_*.dart`)**:
  - `main_dev.dart`, `main_uat.dart`, `main_prod.dart`, `main.dart` (default fallback).

## Code Layout
```
sharping/08_repository_pattern/
├── analysis_options.yaml
├── pubspec.yaml
├── lib/
│   ├── main.dart
│   ├── main_dev.dart
│   ├── main_uat.dart
│   ├── main_prod.dart
│   ├── core/
│   │   ├── design_system/
│   │   │   ├── tokens/
│   │   │   │   ├── app_colors.dart
│   │   │   │   ├── app_typography.dart
│   │   │   │   ├── app_spacing.dart
│   │   │   │   ├── app_radii.dart
│   │   │   │   └── app_shadows.dart
│   │   │   ├── theme/
│   │   │   │   ├── app_theme.dart
│   │   │   │   └── app_theme_extension.dart
│   │   │   ├── components/
│   │   │   │   ├── app_button.dart
│   │   │   │   ├── app_text_field.dart
│   │   │   │   ├── app_card.dart
│   │   │   │   ├── app_badge.dart
│   │   │   │   ├── app_loader.dart
│   │   │   │   ├── app_error_state_view.dart
│   │   │   │   └── app_dialog.dart
│   │   │   └── responsive/
│   │   │       ├── responsive_layout.dart
│   │   │       └── screen_type.dart
│   │   ├── network/
│   │   │   ├── dio_client.dart
│   │   │   ├── interceptors/
│   │   │   │   ├── logging_interceptor.dart
│   │   │   │   ├── auth_token_interceptor.dart
│   │   │   │   ├── error_interceptor.dart
│   │   │   │   └── offline_retry_interceptor.dart
│   │   │   └── offline_queue.dart
│   │   ├── error/
│   │   │   ├── failures.dart
│   │   │   └── exceptions.dart
│   │   ├── flavors/
│   │   │   ├── flavor_config.dart
│   │   │   └── flavor_banner.dart
│   │   ├── env/
│   │   │   ├── app_env.dart
│   │   │   ├── env_dev.dart
│   │   │   ├── env_uat.dart
│   │   │   └── env_prod.dart
│   │   └── observability/
│   │       ├── observability_service.dart
│   │       ├── crashlytics_service.dart
│   │       └── analytics_service.dart
│   └── features/
│       └── posts/
│           ├── domain/
│           │   ├── entities/
│           │   │   ├── post.dart
│           │   │   ├── comment.dart
│           │   │   └── data_source_origin.dart
│           │   └── repositories/
│           │       ├── post_repository.dart
│           │       └── comment_repository.dart
│           ├── data/
│           │   ├── models/
│           │   │   ├── post_model.dart
│           │   │   └── comment_model.dart
│           │   ├── datasources/
│           │   │   ├── post_memory_cache.dart
│           │   │   ├── post_local_datasource.dart
│           │   │   ├── post_remote_datasource.dart
│           │   │   ├── comment_local_datasource.dart
│           │   │   └── comment_remote_datasource.dart
│           │   └── repositories/
│           │       ├── post_repository_impl.dart
│           │       └── comment_repository_impl.dart
│           └── presentation/
│               ├── viewmodels/
│               │   ├── post_feed_viewmodel.dart
│               │   ├── post_detail_viewmodel.dart
│               │   ├── theme_viewmodel.dart
│               │   └── view_state.dart
│               ├── views/
│               │   ├── post_feed_screen.dart
│               │   ├── post_detail_screen.dart
│               │   └── widgets/
│               │       ├── post_card_widget.dart
│               │       ├── comment_card_widget.dart
│               │       ├── origin_badge_widget.dart
│               │       ├── search_bar_widget.dart
│               │       ├── network_simulator_switch.dart
│               │       ├── cache_toolbar_widget.dart
│               │       └── post_crud_dialog.dart
├── test/
│   ├── helpers/
│   │   ├── test_factories.dart
│   │   ├── mock_services.dart
│   │   └── pump_app.dart
│   ├── unit/
│   │   ├── core/
│   │   │   ├── failures_test.dart
│   │   │   ├── interceptors_test.dart
│   │   │   ├── flavor_config_test.dart
│   │   │   └── observability_service_test.dart
│   │   ├── features/
│   │   │   ├── post_memory_cache_test.dart
│   │   │   ├── post_local_datasource_test.dart
│   │   │   ├── post_remote_datasource_test.dart
│   │   │   ├── post_repository_impl_test.dart
│   │   │   ├── comment_repository_impl_test.dart
│   │   │   ├── post_feed_viewmodel_test.dart
│   │   │   └── theme_viewmodel_test.dart
│   │   └── boundaries/
│   │       ├── network_fault_boundary_test.dart
│   │       ├── cache_ttl_boundary_test.dart
│   │       └── search_debounce_boundary_test.dart
│   ├── widget/
│   │   ├── components/
│   │   │   ├── app_button_test.dart
│   │   │   ├── app_text_field_test.dart
│   │   │   ├── app_card_test.dart
│   │   │   ├── app_badge_test.dart
│   │   │   ├── app_loader_test.dart
│   │   │   ├── app_error_state_view_test.dart
│   │   │   └── app_dialog_test.dart
│   │   └── screens/
│   │       ├── post_feed_screen_test.dart
│   │       └── post_detail_screen_test.dart
│   ├── golden/
│   │   ├── atomic_components_golden_test.dart
│   │   └── screen_states_golden_test.dart
│   └── e2e/
│       └── patrol_e2e_flows_test.dart
└── integration_test/
    └── app_e2e_patrol_test.dart
```

## Feature Inventory
| # | Feature | Description | Milestone | Source |
|---|---|---|---|---|
| 1 | Dependencies & Scaffolding | Configure `pubspec.yaml` with dio, provider, envied, mocktail, test harnesses & setup `analysis_options.yaml` with zero warnings | M1 | ORIGINAL_REQUEST §R4, Acceptance Criteria |
| 2 | Multi-Environment Flavors | Configure dev, uat, and prod flavors with dedicated entrypoints (`main_dev.dart`, `main_uat.dart`, `main_prod.dart`) and flavor banners | M1 | ORIGINAL_REQUEST §R4 |
| 3 | Envied Obfuscated Config | Type-safe compile-time obfuscated environment variable bindings for API URLs, auth keys, and feature flags | M1 | ORIGINAL_REQUEST §R4 |
| 4 | Firebase Observability Abstraction | Decoupled `IObservabilityService`, `ICrashlyticsService`, `IAnalyticsService` interface and testable mock/logger scaffold | M1 | ORIGINAL_REQUEST §R4 |
| 5 | Typed Domain Failures | Complete hierarchy of `DomainFailure`, `ServerFailure`, `NetworkFailure`, `UnauthorizedFailure`, `CacheFailure`, `ValidationFailure` | M2 | ORIGINAL_REQUEST §R1 |
| 6 | Dio Client & Interceptor Chain | Logging interceptor, Token/Auth injector interceptor, Global Error interceptor mapping HTTP codes to typed Domain Failures | M2 | ORIGINAL_REQUEST §R1 |
| 7 | Offline Retry Queue & Fallback | Network disconnect detection, offline mutation queue, and fallback retrieval strategy | M2 | ORIGINAL_REQUEST §R1 |
| 8 | L1 Memory Cache with TTL | In-memory cache with configurable TTL expiration, invalidation triggers, and eviction policies | M3 | ORIGINAL_REQUEST §R1 |
| 9 | L2 Local Persistent Storage DB | Local storage datasource for Posts and Comments with JSON/DB persistence and offline fallback | M3 | ORIGINAL_REQUEST §R1 |
| 10 | L3 Remote Cloud REST API Data Source | Remote API datasource consuming simulated/REST endpoints via Dio with fault tolerance | M3 | ORIGINAL_REQUEST §R1 |
| 11 | Multi-Tier Repository Implementation | `PostRepositoryImpl` and `CommentRepositoryImpl` cascading L1 -> L2 -> L3 with live data origin tracking (`DataSourceOrigin`) | M3 | ORIGINAL_REQUEST §R1 |
| 12 | Atomic Design Tokens | Color palettes (Light & Dark), Typography hierarchy, 4pt/8pt Spacing scales, Border Radii, and Elevation Shadows | M4 | ORIGINAL_REQUEST §R3 |
| 13 | AppThemeExtension | Dynamic theme extension for Light/Dark mode toggling and brand token access via `Theme.of(context).extension<AppThemeExtension>()` | M4 | ORIGINAL_REQUEST §R3 |
| 14 | Reusable Core Atomic Components | `AppButton` (Primary, Secondary, Outline, Ghost), `AppTextField`, `AppCard`, `AppBadge`, `AppLoader`, `AppErrorStateView`, `AppDialog` | M4 | ORIGINAL_REQUEST §R3 |
| 15 | Responsive Layout Architecture | Breakpoint adapters (`ResponsiveLayout`, `ScreenType`) for Mobile (<600dp), Tablet (600-1024dp), and Desktop (>1024dp) | M4 | ORIGINAL_REQUEST §R3 |
| 16 | Provider ViewModels & State Management | `PostFeedViewModel`, `PostDetailViewModel`, `ThemeViewModel`, `FlavorViewModel` extending `ChangeNotifier` with `ViewState` | M5 | ORIGINAL_REQUEST §R2 |
| 17 | Granular Rebuild Optimizations | Decoupled UI widgets consuming ViewModel states via `Selector` and `Consumer` | M5 | ORIGINAL_REQUEST §R2 |
| 18 | Interactive Demo Application | Complete Post & Comment management app with search, CRUD dialogs, live origin badges, network simulator switch, and cache toolbar | M5 | ORIGINAL_REQUEST §R2, Acceptance Criteria |
| 19 | E2E Testing Suite (Tiers 1-4) | Unit tests (mocktail), Boundary cases, Widget & Golden snapshot tests (Light/Dark), and Patrol E2E integration tests | E2E Track | ORIGINAL_REQUEST §R5 |
| 20 | Final Milestone & Adversarial Hardening | 100% E2E test verification and Tier 5 adversarial stress testing with Forensic Integrity Audit | M6 | ORIGINAL_REQUEST Acceptance Criteria |

## Milestones
| # | Name | Scope | Dependencies | Status |
|---|---|---|---|---|
| M1 | Scaffolding, Flavors, Envied & Observability | `pubspec.yaml`, `analysis_options.yaml`, `core/flavors/`, `core/env/`, `core/observability/`, multi-flavor entrypoints | none | PLANNED |
| M2 | Failures, Dio Client & Interceptors | `core/error/`, `core/network/` (Dio client, logging, auth, error interceptors, offline retry queue) | M1 | PLANNED |
| M3 | Multi-Tier Repositories & Data Sources | `features/posts/domain/`, `features/posts/data/` (L1 memory cache, L2 local DB, L3 remote API, Post & Comment repositories) | M2 | PLANNED |
| M4 | Design Tokens, ThemeExtension & Atomic UI | `core/design_system/` (tokens, theme extension, atomic components, responsive layouts) | M1 | PLANNED |
| M5 | Provider ViewModels & Interactive Demo App | `features/posts/presentation/` (ViewModels, Views, Widgets, CRUD, Origin Badges, Network Simulator) | M3, M4 | PLANNED |
| E2E | E2E Testing Track (Tiers 1-4) | `test/` test infrastructure, Unit tests, Boundary tests, Widget & Golden tests, Patrol E2E tests, `TEST_READY.md` | M1 | PLANNED |
| M6 | Final Verification & Adversarial Hardening | 100% E2E test suite pass rate, Tier 5 whitebox adversarial stress tests, Forensic Integrity Audit | M5, E2E | PLANNED |

## Interface Contracts

### 1. Failures Contract (`core/error/failures.dart`)
```dart
abstract class DomainFailure implements Exception {
  final String message;
  final int? statusCode;
  final dynamic cause;
  const DomainFailure(this.message, {this.statusCode, this.cause});
}

class ServerFailure extends DomainFailure {
  const ServerFailure(String message, {int? statusCode, dynamic cause})
      : super(message, statusCode: statusCode, cause: cause);
}

class NetworkFailure extends DomainFailure {
  const NetworkFailure([String message = 'No internet connection', dynamic cause])
      : super(message, cause: cause);
}

class UnauthorizedFailure extends DomainFailure {
  const UnauthorizedFailure([String message = 'Unauthorized access', int? statusCode = 401])
      : super(message, statusCode: statusCode);
}

class CacheFailure extends DomainFailure {
  const CacheFailure(String message, {dynamic cause}) : super(message, cause: cause);
}

class ValidationFailure extends DomainFailure {
  const ValidationFailure(String message) : super(message);
}
```

### 2. Multi-Tier Repository Contract (`features/posts/domain/`)
```dart
enum DataSourceOrigin { ramCacheL1, localDbL2, remoteApiL3 }

class PostEntity {
  final int id;
  final String title;
  final String body;
  final int userId;
  final DateTime createdAt;
  final DataSourceOrigin origin;
  const PostEntity({
    required this.id,
    required this.title,
    required this.body,
    required this.userId,
    required this.createdAt,
    this.origin = DataSourceOrigin.remoteApiL3,
  });
}

abstract class PostRepository {
  Future<List<PostEntity>> getPosts({bool forceRefresh = false});
  Future<PostEntity> getPostById(int id);
  Future<PostEntity> createPost({required String title, required String body, required int userId});
  Future<PostEntity> updatePost({required int id, required String title, required String body});
  Future<void> deletePost(int id);
  Future<void> clearCache({bool l1Only = false});
}
```

### 3. AppThemeExtension Contract (`core/design_system/theme/app_theme_extension.dart`)
```dart
class AppThemeExtension extends ThemeExtension<AppThemeExtension> {
  final Color primary;
  final Color secondary;
  final Color background;
  final Color surface;
  final Color textPrimary;
  final Color textSecondary;
  final Color error;
  final Color success;
  final Color warning;
  final Color l1CacheBadge;
  final Color l2DbBadge;
  final Color l3ApiBadge;

  const AppThemeExtension({
    required this.primary,
    required this.secondary,
    required this.background,
    required this.surface,
    required this.textPrimary,
    required this.textSecondary,
    required this.error,
    required this.success,
    required this.warning,
    required this.l1CacheBadge,
    required this.l2DbBadge,
    required this.l3ApiBadge,
  });

  @override
  AppThemeExtension copyWith({...});

  @override
  AppThemeExtension lerp(ThemeExtension<AppThemeExtension>? other, double t);
}
```
