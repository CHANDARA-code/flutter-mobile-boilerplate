# 02_mvp_pattern

A production-grade Flutter MVP (Model-View-Presenter) architecture boilerplate with strict contract isolation.

## Architecture Structure

- **Contract (`lib/contracts/post_view_contract.dart`)**: Pure Dart abstract interface defining all passive view callbacks.
- **Model (`lib/models/post_model.dart`)**: Pure Dart entity representing Post domain data and serialization.
- **Presenter (`lib/presenters/post_presenter.dart`)**: Pure Dart presenter containing zero Flutter UI / widgets dependencies, driving presentation and business logic through `PostViewContract`.
- **View (`lib/views/post_screen.dart`)**: Passive Flutter UI screen implementing `PostViewContract` and forwarding user interactions to `PostPresenter`.

## Testing Suite (4 Tiers)

- **Tier 1 (Unit)**: `test/unit/post_model_test.dart`, `test/unit/post_presenter_test.dart` (using `MockPostViewContract`)
- **Tier 2 (Widget)**: `test/widget/post_screen_test.dart`
- **Tier 3 (Contract & Isolation)**: `test/contract/mvp_contract_test.dart` (verifying zero Flutter UI framework imports in Presenter)
- **Tier 4 (Integration & Flow)**: `test/integration/mvp_flow_test.dart`
