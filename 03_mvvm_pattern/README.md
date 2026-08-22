# 03_mvvm_pattern

A production-grade Flutter MVVM (Model-View-ViewModel) architecture boilerplate with reactive state observables.

## Architecture Structure

- **Model (`lib/models/post_model.dart`)**: Pure Dart entity representing Post domain data and serialization.
- **Repository (`lib/repositories/post_repository.dart`)**: Abstract `PostRepository` contract and concrete `PostRepositoryImpl` implementing data fetching, mutations, and error handling.
- **ViewModel (`lib/view_models/post_view_model.dart`)**: State machine extending `ChangeNotifier` with dependency inversion on `PostRepository`, exposing observables and command methods.
- **View (`lib/views/post_screen.dart`)**: Declarative UI using `ListenableBuilder` to observe `PostViewModel` and rebuild reactively.

## Testing Suite (4 Tiers)

- **Tier 1 (Unit)**: `test/unit/post_model_test.dart`, `test/unit/post_repository_test.dart`, `test/unit/post_view_model_test.dart`
- **Tier 2 (Widget)**: `test/widget/post_screen_test.dart`
- **Tier 3 (Contract & Isolation)**: `test/contract/mvvm_contract_test.dart` (verifying ViewModel repository dependency inversion)
- **Tier 4 (Integration & Flow)**: `test/integration/mvvm_flow_test.dart`
