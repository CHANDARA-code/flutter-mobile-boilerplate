import 'package:flutter_test/flutter_test.dart';
import 'package:redux_pattern/redux/actions.dart';
import 'package:redux_pattern/redux/app_state.dart';
import 'package:redux_pattern/redux/reducers.dart';
import 'package:redux_pattern/redux/store.dart';

void main() {
  group('Redux Store Unit Tests', () {
    test('Store initializes with initial state', () {
      final store = Store<AppState>(
        reducer: appReducer,
        initialState: AppState.initial(),
      );

      expect(store.state.isLoading, isFalse);
      expect(store.state.posts, isEmpty);
      expect(store.state.searchQuery, isEmpty);
      store.dispose();
    });

    test('Store dispatches action and updates state synchronously via reducer', () {
      final store = Store<AppState>(
        reducer: appReducer,
        initialState: AppState.initial(),
      );

      store.dispatch(const SearchPostsAction('testing store'));
      expect(store.state.searchQuery, equals('testing store'));

      store.dispose();
    });

    test('Store triggers registered listeners on state modification', () {
      final store = Store<AppState>(
        reducer: appReducer,
        initialState: AppState.initial(),
      );

      var listenerCallCount = 0;
      store.addListener(() {
        listenerCallCount++;
      });

      store.dispatch(const SearchPostsAction('first'));
      store.dispatch(const SearchPostsAction('second'));

      expect(listenerCallCount, equals(2));
      expect(store.state.searchQuery, equals('second'));

      store.dispose();
    });

    test('Store executes middleware in sequential chain', () {
      final executionOrder = <int>[];

      final middleware1 = (Store<AppState> s, dynamic a, NextDispatcher next) {
        executionOrder.add(1);
        next(a);
      };

      final middleware2 = (Store<AppState> s, dynamic a, NextDispatcher next) {
        executionOrder.add(2);
        next(a);
      };

      final store = Store<AppState>(
        reducer: appReducer,
        initialState: AppState.initial(),
        middleware: [middleware1, middleware2],
      );

      store.dispatch(const SearchPostsAction('chained'));

      expect(executionOrder, equals([1, 2]));
      expect(store.state.searchQuery, equals('chained'));

      store.dispose();
    });
  });
}
