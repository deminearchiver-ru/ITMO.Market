import 'dart:async';

import 'package:app/data/data.dart';
import 'package:bloc/bloc.dart';

/// Exposes reactive [AppSettings] state and mutation commands backed by
/// [SettingsRepository].
class SettingsCubit extends Cubit<AppSettings> {
  new({required this._settingsRepository})
    : super(_settingsRepository.currentSettings) {
    _subscription = _settingsRepository.watchSettings().listen(emit);
  }

  final SettingsRepository _settingsRepository;
  late final StreamSubscription<AppSettings> _subscription;

  Future<void> setThemeMode(AppThemeMode themeMode) =>
      _settingsRepository.setThemeMode(themeMode);

  Future<void> setUseDynamicColor(bool useDynamicColor) =>
      _settingsRepository.setUseDynamicColor(useDynamicColor);

  Future<void> setUseCustomServerUrl(bool useCustomServerUrl) =>
      _settingsRepository.setUseCustomServerUrl(useCustomServerUrl);

  Future<void> setCustomServerUrl(String? customServerUrl) =>
      _settingsRepository.setCustomServerUrl(customServerUrl);

  Future<void> resetServerUrl() => _settingsRepository.resetServerUrl();

  Future<void> setFirstRun(bool isFirstRun) =>
      _settingsRepository.setFirstRun(isFirstRun);

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return await super.close();
  }
}
