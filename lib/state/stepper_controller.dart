import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/stepper_config.dart';

class StepperController extends ChangeNotifier {
  static const String _prefsKey = 'pulsestep_custom_presets_v1';

  StepperConfig _config = const StepperConfig();
  int _currentIndex = 0;
  bool _isPlaying = false;
  bool _reducedMotion = false;
  ThemeMode _themeMode = ThemeMode.light;
  List<StepperPreset> _customPresets = [];
  Timer? _timer;
  bool _disposed = false;

  StepperConfig get config => _config;
  int get currentIndex => _currentIndex;
  bool get isPlaying => _isPlaying;
  bool get reducedMotion => _reducedMotion;
  ThemeMode get themeMode => _themeMode;
  List<StepperPreset> get customPresets => List.unmodifiable(_customPresets);

  Future<void> loadSavedPresets() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw != null && raw.isNotEmpty) {
        _customPresets = StepperPreset.decodeList(raw);
        _notify();
      }
    } catch (_) {
      // Storage unavailable (e.g., restricted test or private mode); continue in memory.
    }
  }

  Future<void> _persistPresets() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, StepperPreset.encodeList(_customPresets));
    } catch (_) {
      // Ignore storage write errors so the UI remains usable.
    }
  }

  void next() {
    _currentIndex = (_currentIndex + 1) % _config.count;
    _notify();
  }

  void previous() {
    _currentIndex = (_currentIndex - 1 + _config.count) % _config.count;
    _notify();
  }

  void jumpTo(int index) {
    if (index < 0 || index >= _config.count) return;
    _currentIndex = index;
    _notify();
  }

  void updateConfig(StepperConfig nextConfig) {
    _config = nextConfig;
    if (_currentIndex >= _config.count) {
      _currentIndex = _config.count - 1;
    }
    if (_isPlaying) {
      _restartTimer();
    }
    _notify();
  }

  void applyPalette(StepperPalette palette) {
    updateConfig(
      _config.copyWith(
        activeColorValue: palette.activeColor.toARGB32(),
        inactiveColorValue: palette.inactiveColor.toARGB32(),
        borderColorValue: palette.borderColor.toARGB32(),
        paletteName: palette.name,
      ),
    );
  }

  void randomizeColors() {
    updateConfig(_config.withRandomPalette());
  }

  void resetToDefault() {
    stopAutoPlay();
    _config = const StepperConfig();
    _currentIndex = 0;
    _notify();
  }

  void toggleAutoPlay() {
    if (_isPlaying) {
      stopAutoPlay();
    } else {
      startAutoPlay();
    }
  }

  void startAutoPlay() {
    _isPlaying = true;
    _restartTimer();
    _notify();
  }

  void stopAutoPlay() {
    _timer?.cancel();
    _timer = null;
    if (_isPlaying) {
      _isPlaying = false;
      _notify();
    }
  }

  void _restartTimer() {
    _timer?.cancel();
    final int intervalMs = (_config.durationMs + 750).clamp(900, 2200);
    _timer = Timer.periodic(Duration(milliseconds: intervalMs), (_) {
      next();
    });
  }

  void setReducedMotion(bool value) {
    _reducedMotion = value;
    if (value && _isPlaying) {
      stopAutoPlay();
      return;
    }
    _notify();
  }

  void toggleThemeMode() {
    _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    _notify();
  }

  void applyPreset(StepperPreset preset) {
    updateConfig(preset.config);
    _currentIndex = 0;
    _notify();
  }

  /// Returns an error message if invalid, or null on success.
  Future<String?> savePreset({required String name, String note = ''}) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return 'Enter a name for your preset.';
    }
    final duplicate = [...kBuiltInPresets, ..._customPresets]
        .any((p) => p.name.toLowerCase() == trimmed.toLowerCase());
    if (duplicate) {
      return 'A preset named "$trimmed" already exists.';
    }
    final preset = StepperPreset(
      id: 'custom-${DateTime.now().microsecondsSinceEpoch}',
      name: trimmed,
      note: note.trim().isEmpty
          ? '${_config.count} nodes · ${_config.paletteName} · ${_config.durationMs} ms'
          : note.trim(),
      config: _config,
      isCustom: true,
    );
    _customPresets = [preset, ..._customPresets];
    _notify();
    await _persistPresets();
    return null;
  }

  Future<void> deletePreset(String id) async {
    _customPresets = _customPresets.where((p) => p.id != id).toList();
    _notify();
    await _persistPresets();
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
