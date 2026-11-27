import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../utils/app_log.dart';

class DemoModeState extends Equatable {
  const DemoModeState({required this.enabled, this.forced = false});

  final bool enabled;

  /// True when Firebase isn't configured, so demo mode can't be switched off.
  final bool forced;

  @override
  List<Object?> get props => [enabled, forced];
}

/// Remembers whether the "Offline demo mode" switch is on.
class DemoModeCubit extends Cubit<DemoModeState> {
  DemoModeCubit({required bool firebaseConfigured})
    : super(
        DemoModeState(
          enabled: !firebaseConfigured,
          forced: !firebaseConfigured,
        ),
      );

  void setEnabled(bool enabled) {
    if (state.forced) {
      AppLog.warning('DemoMode', 'Locked on: Firebase is not configured');
      return;
    }
    AppLog.info('DemoMode', enabled ? 'Switched on' : 'Switched off');
    emit(DemoModeState(enabled: enabled));
  }
}
