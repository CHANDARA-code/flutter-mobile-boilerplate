# 🚀 Flutter Architecture & Patterns Boilerplate Suite

A production-grade collection of **9 standalone Flutter boilerplate projects**, each implementing a specific architectural pattern or core enterprise design pattern for the same real-world domain (Post & Feed Management with async fetching, local caching, search, filtering, and CRUD operations).

---

## 📂 Projects Directory

| #      | Directory                                            | Architecture / Pattern   | Key Focus                                                  | When to Choose                                                                 |
| ------ | ---------------------------------------------------- | ------------------------ | ---------------------------------------------------------- | ------------------------------------------------------------------------------ |
| **01** | [`01_mvc_pattern/`](./01_mvc_pattern/)               | **MVC**                  | Model, View, Controller                                    | Simple utility tools, proof-of-concept apps, rapid prototypes                  |
| **02** | [`02_mvp_pattern/`](./02_mvp_pattern/)               | **MVP**                  | Model, View Interface, Presenter                           | Strict contract-driven development, 100% mocked presenter testing              |
| **03** | [`03_mvvm_pattern/`](./03_mvvm_pattern/)             | **MVVM**                 | Model, View, ViewModel (`ChangeNotifier`)                  | **Industry standard** for Flutter apps; high productivity & testability        |
| **04** | [`04_mvi_pattern/`](./04_mvi_pattern/)               | **MVI**                  | Intent $\rightarrow$ Reducer $\rightarrow$ Immutable State | Complex state machines, multi-step flows, deterministic state tracking         |
| **05** | [`05_redux_pattern/`](./05_redux_pattern/)           | **Redux**                | Actions, Store, Pure Reducers, Middleware                  | Global application state, undo/redo history, heavy event pipelines             |
| **06** | [`06_viper_pattern/`](./06_viper_pattern/)           | **VIPER**                | View, Interactor, Presenter, Entity, Router                | Large-scale iOS/Flutter teams requiring strict isolation of navigation & logic |
| **07** | [`07_clean_architecture/`](./07_clean_architecture/) | **Clean Architecture**   | Presentation, Domain (Pure Dart), Data                     | Enterprise applications, multi-platform targets, long lifecycle projects       |
| **08** | [`08_repository_pattern/`](./08_repository_pattern/) | **Repository Pattern**   | Remote API + Local DB + Memory Cache Sync                  | Offline-first apps, intelligent cache fallback, multi-source orchestration     |
| **09** | [`09_modular_pattern/`](./09_modular_pattern/)       | **Modular Architecture** | Feature Modules, Dynamic Routing, Decoupled DI             | Micro-app architectures, large enterprise apps with separate squads/teams      |

---

## 🧠 Architectural Decision Matrix

```
                                  How complex is your app?
                                             │
                  ┌──────────────────────────┴──────────────────────────┐
                  ▼                                                     ▼
           Simple / Prototype                                    Medium to Large
                  │                                                     │
        ┌─────────┴─────────┐                                 ┌─────────┴─────────┐
        ▼                   ▼                                 ▼                   ▼
    Small tool          CRUD UI                           Standard App     Complex Multi-module
       (MVC)              (MVP)                              (MVVM)          or Offline-first
                                                              │                   │
                                                   ┌──────────┴──────────┐        ├─► Offline sync (Repository)
                                                   ▼                     ▼        ├─► Multi-team / Large (Modular)
                                              Reactive State     Single Source    ├─► Strict Enterprise (Clean Arch)
                                                  (MVVM)            of Truth      └─► Complex State Machine (MVI/Redux)
                                                                  (MVI / Redux)
```

---

## 🛠️ How to Run Any Project

Each folder is a self-contained Flutter project. Navigate into any project folder and run:

```bash
cd 01_mvc_pattern       # or any other folder
flutter pub get
flutter run
```

All projects are dependency-free (using pure standard Flutter & Dart primitives) for instant compatibility across Flutter versions.
