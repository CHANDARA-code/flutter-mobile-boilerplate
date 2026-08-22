# 01_mvc_pattern

A production-grade Flutter MVC (Model-View-Controller) architecture boilerplate.

## Architecture Structure

- **Model (`lib/models/post_model.dart`)**: Pure Dart entity encapsulating Post data, JSON serialization, and immutability.
- **Controller (`lib/controllers/post_controller.dart`)**: Business logic and state management extending `ChangeNotifier`, handling asynchronous fetching, search filtering, loading states, error recovery, favorite toggling, and post creation.
- **View (`lib/views/post_list_view.dart`, `lib/views/post_detail_view.dart`)**: Declarative Flutter UI widgets listening to controller notifications.

## Testing Suite (4 Tiers)

- **Tier 1 (Unit)**: `test/unit/post_model_test.dart`, `test/unit/post_controller_test.dart`
- **Tier 2 (Widget)**: `test/widget/post_list_view_test.dart`, `test/widget/post_detail_view_test.dart`
- **Tier 3 (Contract & Isolation)**: `test/contract/mvc_contract_test.dart`
- **Tier 4 (Integration & Flow)**: `test/integration/mvc_flow_test.dart`
