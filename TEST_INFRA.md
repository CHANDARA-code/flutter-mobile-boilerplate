# E2E Test Infra: Flutter Automated Testing Suite

## Test Philosophy
- Production-grade, deterministic, non-flaky automated testing across 9 architectural paradigms.
- Methodology: 4-Tier Test Framework (Unit/Logic, Widget/UI, Architectural Contract/Isolation, Integration/Flow).

## Feature Inventory & Test Mapping
| # | Feature | Project Target | Tier 1 (Unit) | Tier 2 (Widget) | Tier 3 (Contract) | Tier 4 (Integration) |
|---|---------|----------------|:-------------:|:---------------:|:-----------------:|:--------------------:|
| 1 | MVC Pattern | `01_mvc_pattern` | Controller, Model | List, Search, Detail, Create | Separation of Concerns | Full MVC User Flow |
| 2 | MVP Pattern | `02_mvp_pattern` | Presenter with Mock Contract | Screen, List, Card, Error | Pure Dart ViewContract Mock | Full MVP User Flow |
| 3 | MVVM Pattern | `03_mvvm_pattern` | ViewModel, Repository | ListenableBuilder, Screen | Dependency Inversion | Full MVVM User Flow |
| 4 | MVI Pattern | `04_mvi_pattern` | Intent, Reducer, State | Screen, Search, Error | Unidirectional State Purity | Full MVI User Flow |
| 5 | Redux Pattern | `05_redux_pattern` | Reducer, Actions, Middleware | Screen, Loading, Modal | Pure Reducer (No Async) | Full Redux User Flow |
| 6 | VIPER Pattern | `06_viper_pattern` | Interactor, Presenter, Router | Screen, Event Delegation | Assembly & Boundary Isolation | Full VIPER User Flow |
| 7 | Clean Architecture | `07_clean_architecture` | UseCases, Repositories, DataSources | CleanPostScreen, Cards | Pure Dart Domain Isolation | End-to-End Clean Flow |
| 8 | Repository Pattern | `08_repository_pattern` | RAM L1, Disk L2, Network L3 | RepoDemoScreen, Switchers | Multi-Tier Cache Fallback | Online/Offline Switch Flow |
| 9 | Modular Pattern | `09_modular_pattern` | ModularContainer, Dynamic Router | Auth, Posts, Profile Screens | Module Decoupling (No Cycle) | Dynamic Cross-Module Routing |

## Real-World Application Scenarios (Tier 4)
| # | Scenario | Features Exercised | Expected Outcome |
|---|----------|--------------------|------------------|
| 1 | Feed Browsing & Search Querying | Post List, Search Filter | Filters posts in real-time matching query |
| 2 | Asynchronous Error Recovery | Error State Banner, Retry Action | Triggers fresh reload upon retry tap |
| 3 | Favorite Mutation Flow | Favorite Button, Optimistic/State update | Post favorite status updates deterministically |
| 4 | Multi-tier Offline Cache Fallback | L1 RAM, L2 Disk, L3 Network | Network off -> Disk fallback; Cache clear -> Network fetch |
| 5 | Dynamic Module Navigation | ModularRouter, Auth/Posts/Profile | Seamless route transitions (`/auth/login` -> `/posts/feed` -> `/profile`) |

## Coverage & Quality Thresholds
- Unit Tests: 100% domain and state machine transition coverage.
- Widget Tests: 100% UI states covered (Loading, Data, Empty, Error, Filtered, Modal).
- Architecture Tests: Programmatic contract and dependency isolation checks.
- Integration Tests: Complete user journeys executed deterministically.
