import 'dart:async';

import 'package:attendance_flutter/core/dependency_injection/dependency_injection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final splashViewModelProvider = NotifierProvider<SplashViewModel, bool>(
  SplashViewModel.new,
);

class SplashViewModel extends Notifier<bool> {
  @override
  bool build() {
    // Finish reading the session first so the sign-in page never flashes.
    final session = _restoreSession();
    final timer = Timer(const Duration(milliseconds: 2400), () async {
      // Unresponsive secure storage must not trap anyone on the splash.
      await session.timeout(const Duration(seconds: 3), onTimeout: () {});
      if (ref.mounted) state = true;
    });
    ref.onDispose(timer.cancel);
    return false;
  }

  Future<void> _restoreSession() async {
    try {
      await ref.read(authViewModelProvider.notifier).restoreSession();
    } catch (_) {
      // Fall back to the sign-in page rather than blocking startup.
    }
  }
}
