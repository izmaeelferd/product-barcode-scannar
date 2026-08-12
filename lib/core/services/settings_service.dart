import 'package:shared_preferences/shared_preferences.dart';

class AppSettings {
  final bool vibrationEnabled;
  final bool scanSoundEnabled;
  final bool flashDefaultOn;
  final bool includeSessionInExport;
  final bool includeDateInExport;
  final bool includeTimeInExport;

  const AppSettings({
    this.vibrationEnabled = true,
    this.scanSoundEnabled = false,
    this.flashDefaultOn = false,
    this.includeSessionInExport = true,
    this.includeDateInExport = true,
    this.includeTimeInExport = true,
  });

  AppSettings copyWith({
    bool? vibrationEnabled,
    bool? scanSoundEnabled,
    bool? flashDefaultOn,
    bool? includeSessionInExport,
    bool? includeDateInExport,
    bool? includeTimeInExport,
  }) {
    return AppSettings(
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      scanSoundEnabled: scanSoundEnabled ?? this.scanSoundEnabled,
      flashDefaultOn: flashDefaultOn ?? this.flashDefaultOn,
      includeSessionInExport:
          includeSessionInExport ?? this.includeSessionInExport,
      includeDateInExport: includeDateInExport ?? this.includeDateInExport,
      includeTimeInExport: includeTimeInExport ?? this.includeTimeInExport,
    );
  }
}

class SettingsService {
  static const _kVibration = 'vibration_enabled';
  static const _kSound = 'scan_sound_enabled';
  static const _kFlash = 'flash_default_on';
  static const _kSession = 'include_session';
  static const _kDate = 'include_date';
  static const _kTime = 'include_time';

  Future<AppSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    return AppSettings(
      vibrationEnabled: prefs.getBool(_kVibration) ?? true,
      scanSoundEnabled: prefs.getBool(_kSound) ?? false,
      flashDefaultOn: prefs.getBool(_kFlash) ?? false,
      includeSessionInExport: prefs.getBool(_kSession) ?? true,
      includeDateInExport: prefs.getBool(_kDate) ?? true,
      includeTimeInExport: prefs.getBool(_kTime) ?? true,
    );
  }

  Future<void> save(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kVibration, settings.vibrationEnabled);
    await prefs.setBool(_kSound, settings.scanSoundEnabled);
    await prefs.setBool(_kFlash, settings.flashDefaultOn);
    await prefs.setBool(_kSession, settings.includeSessionInExport);
    await prefs.setBool(_kDate, settings.includeDateInExport);
    await prefs.setBool(_kTime, settings.includeTimeInExport);
  }
}
