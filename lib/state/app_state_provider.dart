import 'package:flutter/material.dart';
import 'app_state.dart';

/// Provider widget that makes AppState available throughout the app
class AppStateProvider extends StatefulWidget {
  final Widget child;
  const AppStateProvider({super.key, required this.child});

  static AppState of(BuildContext context) {
    final _InheritedAppState? inherited =
        context.dependOnInheritedWidgetOfExactType<_InheritedAppState>();
    assert(inherited != null, 'No AppState found in context');
    return inherited!.state;
  }

  @override
  State<AppStateProvider> createState() => _AppStateProviderState();
}

class _AppStateProviderState extends State<AppStateProvider> {
  final AppState _state = AppState();

  @override
  void initState() {
    super.initState();
    // Initialize app state (load saved data)
    _state.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return _InheritedAppState(state: _state, child: widget.child);
  }
}

class _InheritedAppState extends InheritedNotifier<AppState> {
  final AppState state;
  _InheritedAppState({required this.state, required super.child})
      : super(notifier: state);

  @override
  bool updateShouldNotify(covariant _InheritedAppState oldWidget) => true;
}

