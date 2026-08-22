# 🏢 Enterprise Organization Flutter Boilerplate (Repository Pattern)

A battle-tested, production-ready enterprise Flutter boilerplate designed for high-scale teams. Features multi-tier repository caching, Provider state management, atomic Design System tokens, dynamic Light/Dark ThemeExtensions, multi-environment Flavors (Dev, UAT, Prod) with Envied, Dio network interceptors, Firebase Crashlytics scaffolding, and a complete 4-tier automated testing suite.

---

## 🏛️ Architecture & Highlights

```
┌────────────────────────────────────────────────────────────────────────┐
│                        PRESENTATION LAYER                              │
│   • Provider ViewModels (ChangeNotifierProvider, Selector, Consumer)   │
│   • Atomic Design System (Tokens, AppThemeExtension, AppButton, etc.)  │
│   • Responsive Layouts (Mobile, Tablet, Desktop)                       │
└───────────────────────────────────┬────────────────────────────────────┘
                                    │ Calls
                                    ▼
┌────────────────────────────────────────────────────────────────────────┐
│                         REPOSITORY LAYER                               │
│   • PostRepository (Contract Interface)                                │
│   • PostRepositoryImpl (Orchestrates multi-tier caching cascade)       │
└──────────────┬────────────────────┼────────────────────┬───────────────┘
               │                    │                    │
               ▼                    ▼                    ▼
        ┌─────────────┐      ┌─────────────┐      ┌─────────────┐
        │   L1 RAM    │      │   L2 Disk   │      │  L3 Cloud   │
        │ In-Memory   │      │ Persistence │      │  Dio Client │
        │  TTL Cache  │      │  (SQLite)   │      │(Interceptors│
        └─────────────┘      └─────────────┘      └─────────────┘
```

---

## 🎨 Atomic Design System

| Token / Component | Path | Description |
|---|---|---|
| **AppColors** | `lib/core/design_system/tokens/app_colors.dart` | Semantic status, Brand Primary, and Light/Dark surfaces. |
| **AppTypography** | `lib/core/design_system/tokens/app_typography.dart` | Standardized text scale and hierarchy. |
| **AppSpacing** | `lib/core/design_system/tokens/app_spacing.dart` | 4pt / 8pt grid system. |
| **AppRadius** | `lib/core/design_system/tokens/app_radius.dart` | Atomic border radius tokens. |
| **AppShadows** | `lib/core/design_system/tokens/app_shadows.dart` | Elevation shadows. |
| **AppThemeExtension** | `lib/core/design_system/theme/app_theme_extension.dart` | Type-safe ThemeExtension for dynamic Light/Dark mode. |
| **Atomic Components** | `lib/core/design_system/components/` | `AppButton`, `AppTextField`, `AppCard`, `AppBadge`, `AppLoader`, `AppErrorView`, `AppDialog`. |
| **ResponsiveLayout** | `lib/core/design_system/responsive/` | Adaptive layout engine for Mobile, Tablet, and Desktop. |

---

## 🌐 Networking & Multi-Tier Repository

* **Dio Client (`lib/core/network/dio_client.dart`)**:
  * `AuthInterceptor`: Auto-injects Bearer authorization token.
  * `LoggingInterceptor`: Detailed request/response logging for debug builds.
  * `ErrorInterceptor`: Converts HTTP error codes (401, 403, 422, 500) into strongly-typed `Failure` instances.
* **Multi-Tier Caching Engine**:
  1. **L1 RAM Cache**: Ultra-fast in-memory cache with configurable TTL.
  2. **L2 Local Disk**: Persistent cache for offline operation and fast startup.
  3. **L3 Remote Cloud API**: Live REST endpoint with automatic offline fallback and sync.

---

## 🌍 Multi-Environment Flavors & Envied

Run or build for specific environments with zero hardcoded credentials:

```bash
# Development Flavor
flutter run -t lib/main_dev.dart

# UAT / Staging Flavor
flutter run -t lib/main_uat.dart

# Production Flavor
flutter run -t lib/main_prod.dart
```

---

## 🧪 4-Tier Automated Testing Suite

```bash
# 1. Run All Unit & Widget Tests
flutter test

# 2. Run Golden Visual Snapshot Tests
flutter test test/golden/

# 3. Run Patrol Integration Tests
patrol test -t test/patrol/post_feed_patrol_test.dart
```
