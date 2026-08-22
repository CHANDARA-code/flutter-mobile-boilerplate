import 'package:flutter/foundation.dart';

/// Function signature for pure state reducers in Redux.
typedef Reducer<State> = State Function(State state, dynamic action);

/// Function signature for dispatching actions to the next middleware in chain.
typedef NextDispatcher = void Function(dynamic action);

/// Function signature for Redux middleware handling async side-effects.
typedef Middleware<State> = void Function(
  Store<State> store,
  dynamic action,
  NextDispatcher next,
);

/// Redux Store managing state, reducer execution, and middleware pipeline.
class Store<State> extends ValueNotifier<State> {
  final Reducer<State> reducer;
  final List<Middleware<State>> middleware;

  Store({
    required this.reducer,
    required State initialState,
    this.middleware = const [],
  }) : super(initialState);

  /// Current state getter.
  State get state => value;

  /// Dispatches an action through the middleware chain and into the reducer.
  void dispatch(dynamic action) {
    _dispatchWithMiddleware(action, 0);
  }

  void _dispatchWithMiddleware(dynamic action, int middlewareIndex) {
    if (middlewareIndex >= middleware.length) {
      value = reducer(value, action);
      return;
    }

    final currentMiddleware = middleware[middlewareIndex];
    currentMiddleware(
      this,
      action,
      (nextAction) => _dispatchWithMiddleware(nextAction, middlewareIndex + 1),
    );
  }
}
