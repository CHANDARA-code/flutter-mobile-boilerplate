# 🧩 Modular Architecture Pattern (Flutter)

## 📌 Overview

**Modular Architecture** structures large Flutter applications as an aggregation of **independent, decoupled Feature Modules** (often called _Micro-Apps_).

Each Module is completely self-contained and defines:

1. **Dependency Injection Bindings**: Services, Repositories, and Controllers specific to that module.
2. **Module Route Table**: URL paths and builder widgets exposed by the module.
3. **Module Lifecycle**: Clean initialization and disposal when navigating between feature boundaries.

```
                         ┌────────────────────┐
                         │     AppModule      │ (Root Coordinator)
                         └─────────┬──────────┘
                                   │ Aggregates
          ┌────────────────────────┼────────────────────────┐
          ▼                        ▼                        ▼
  ┌───────────────┐        ┌───────────────┐        ┌───────────────┐
  │  AuthModule   │        │  PostsModule  │        │ ProfileModule │
  ├───────────────┤        ├───────────────┤        ├───────────────┤
  │ • AuthService │        │ • PostRepo    │        │ • ProfileRepo │
  │ • LoginScreen │        │ • PostsFeed   │        │ • Settings    │
  │ • /auth/login │        │ • /posts/feed │        │ • /profile    │
  └───────────────┘        └───────────────┘        └───────────────┘
```

---

## 📁 Directory Structure

```
09_modular_pattern/
├── lib/
│   ├── core/
│   │   └── modular_core.dart    # Module base class, DI container, & Dynamic Router
│   ├── modules/
│   │   ├── auth/
│   │   │   └── auth_module.dart     # Auth services, controller, & Login screen
│   │   ├── posts/
│   │   │   └── posts_module.dart    # Posts repository, controller, & Feed screen
│   │   └── profile/
│   │       └── profile_module.dart  # Profile state & settings screen
│   ├── app_module.dart              # Root module coordinating features
│   └── main.dart                    # App Bootstrap
└── pubspec.yaml
```

---

## ⚖️ Pros & Cons

- ✅ **Pros**: Extreme team scalability (Squad A owns `AuthModule`, Squad B owns `PostsModule`); independent compilation & feature isolation.
- ⚠️ **Cons**: Requires thoughtful design of shared core dependencies and cross-module navigation contracts.
