import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Centralised bootstrap that wires production overrides into a single
/// [ProviderContainer]. This indirection keeps `main.dart` tiny while making
/// it trivial to swap real implementations for fakes during tests.
class AppBootstrap {
  Future<ProviderContainer> compose() async {
    return ProviderContainer(overrides: _coreOverrides);
  }

  List<Override> get _coreOverrides => const [];
}
