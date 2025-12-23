import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/models/sidn_model.dart';

final themeProvider = Provider<bool>((ref) {
  return ref.watch(settingsProvider).darkMode;
});

// Settings Model
class Settings {
  final bool darkMode;
  final bool notifications;
  final bool autoSave;
  final bool soundEffects;
  final double speechRate;
  final double speechVolume;
  final String language;
  final String theme;

  Settings({
    required this.darkMode,
    required this.notifications,
    required this.autoSave,
    required this.soundEffects,
    required this.speechRate,
    required this.speechVolume,
    required this.language,
    required this.theme,
  });

  Settings copyWith({
    bool? darkMode,
    bool? notifications,
    bool? autoSave,
    bool? soundEffects,
    double? speechRate,
    double? speechVolume,
    String? language,
    String? theme,
  }) {
    return Settings(
      darkMode: darkMode ?? this.darkMode,
      notifications: notifications ?? this.notifications,
      autoSave: autoSave ?? this.autoSave,
      soundEffects: soundEffects ?? this.soundEffects,
      speechRate: speechRate ?? this.speechRate,
      speechVolume: speechVolume ?? this.speechVolume,
      language: language ?? this.language,
      theme: theme ?? this.theme,
    );
  }
}

// Settings Provider
final settingsProvider = StateNotifierProvider<SettingsNotifier, Settings>(
      (ref) => SettingsNotifier(),
);

class SettingsNotifier extends StateNotifier<Settings> {
  SettingsNotifier()
      : super(Settings(
    darkMode: false,
    notifications: true,
    autoSave: true,
    soundEffects: true,
    speechRate: 0.4,
    speechVolume: 1.0,
    language: 'id-ID',
    theme: 'system',
  )) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    state = state.copyWith(
      darkMode: prefs.getBool('darkMode') ?? false,
      notifications: prefs.getBool('notifications') ?? true,
      autoSave: prefs.getBool('autoSave') ?? true,
      soundEffects: prefs.getBool('soundEffects') ?? true,
      speechRate: prefs.getDouble('speechRate') ?? 0.4,
      speechVolume: prefs.getDouble('speechVolume') ?? 1.0,
      language: prefs.getString('language') ?? 'id-ID',
      theme: prefs.getString('theme') ?? 'system',
    );
  }

  Future<void> updateSettings(Settings newSettings) async {
    state = newSettings;
    final prefs = await SharedPreferences.getInstance();

    // Optimized with Future.wait for parallel execution
    await Future.wait([
      prefs.setBool('darkMode', newSettings.darkMode),
      prefs.setBool('notifications', newSettings.notifications),
      prefs.setBool('autoSave', newSettings.autoSave),
      prefs.setBool('soundEffects', newSettings.soundEffects),
      prefs.setDouble('speechRate', newSettings.speechRate),
      prefs.setDouble('speechVolume', newSettings.speechVolume),
      prefs.setString('language', newSettings.language),
      prefs.setString('theme', newSettings.theme),
    ]);
  }

  Future<void> toggleDarkMode() async {
    final newSettings = state.copyWith(darkMode: !state.darkMode);
    await updateSettings(newSettings);
  }

  Future<void> resetToDefaults() async {
    state = Settings(
      darkMode: false,
      notifications: true,
      autoSave: true,
      soundEffects: true,
      speechRate: 0.4,
      speechVolume: 1.0,
      language: 'id-ID',
      theme: 'system',
    );

    final prefs = await SharedPreferences.getInstance();
    // CRITICAL FIX: Do not use prefs.clear() as it would delete History data too.
    await Future.wait([
      prefs.remove('darkMode'),
      prefs.remove('notifications'),
      prefs.remove('autoSave'),
      prefs.remove('soundEffects'),
      prefs.remove('speechRate'),
      prefs.remove('speechVolume'),
      prefs.remove('language'),
      prefs.remove('theme'),
    ]);
  }
}

// History Provider
final historyProvider = StateNotifierProvider<HistoryNotifier, List<SignModel>>(
      (ref) => HistoryNotifier(),
);

class HistoryNotifier extends StateNotifier<List<SignModel>> {
  HistoryNotifier() : super([]) {
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final historyJson = prefs.getString('history');

    if (historyJson != null) {
      try {
        final List<dynamic> jsonList = json.decode(historyJson);
        state = jsonList.map((json) => SignModel.fromJson(json)).toList();
      } catch (e) {
        state = [];
      }
    }
  }

  Future<void> addHistory(SignModel item) async {
    state = [item, ...state];
    await _saveHistory();
  }

  Future<void> removeHistory(String id) async {
    state = state.where((item) => item.id != id).toList();
    await _saveHistory();
  }

  Future<void> clearHistory() async {
    state = [];
    await _saveHistory();
  }

  Future<void> _saveHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final historyJson = json.encode(
      state.map((item) => item.toJson()).toList(),
    );
    await prefs.setString('history', historyJson);
  }
}