import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';

class StepperPalette {
  const StepperPalette({
    required this.id,
    required this.name,
    required this.activeColor,
    required this.inactiveColor,
    required this.borderColor,
  });

  final String id;
  final String name;
  final Color activeColor;
  final Color inactiveColor;
  final Color borderColor;
}

class MotionCurveOption {
  const MotionCurveOption({
    required this.id,
    required this.label,
    required this.dartName,
    required this.curve,
  });

  final String id;
  final String label;
  final String dartName;
  final Curve curve;
}

const List<StepperPalette> kBuiltInPalettes = [
  StepperPalette(
    id: 'signal',
    name: 'Signal',
    activeColor: Color(0xFF1B7F5C),
    inactiveColor: Color(0xFFC84B31),
    borderColor: Color(0xFF1B7F5C),
  ),
  StepperPalette(
    id: 'amber',
    name: 'Amber Ink',
    activeColor: Color(0xFFB45309),
    inactiveColor: Color(0xFF64748B),
    borderColor: Color(0xFFB45309),
  ),
  StepperPalette(
    id: 'cobalt',
    name: 'Cobalt',
    activeColor: Color(0xFF1D4ED8),
    inactiveColor: Color(0xFF94A3B8),
    borderColor: Color(0xFF1D4ED8),
  ),
  StepperPalette(
    id: 'plum',
    name: 'Plum Slate',
    activeColor: Color(0xFF86198F),
    inactiveColor: Color(0xFF64748B),
    borderColor: Color(0xFF86198F),
  ),
];

const List<MotionCurveOption> kMotionCurves = [
  MotionCurveOption(
    id: 'easeInOut',
    label: 'Smooth',
    dartName: 'Curves.easeInOut',
    curve: Curves.easeInOut,
  ),
  MotionCurveOption(
    id: 'easeOutBack',
    label: 'Overshoot',
    dartName: 'Curves.easeOutBack',
    curve: Curves.easeOutBack,
  ),
  MotionCurveOption(
    id: 'easeOutCubic',
    label: 'Decel',
    dartName: 'Curves.easeOutCubic',
    curve: Curves.easeOutCubic,
  ),
  MotionCurveOption(
    id: 'linear',
    label: 'Linear',
    dartName: 'Curves.linear',
    curve: Curves.linear,
  ),
];

MotionCurveOption curveOptionById(String id) {
  return kMotionCurves.firstWhere(
    (c) => c.id == id,
    orElse: () => kMotionCurves.first,
  );
}

String colorToHex(Color color) {
  final int rgb = color.toARGB32() & 0x00FFFFFF;
  return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
}

String colorToDartLiteral(Color color) {
  final String hex = color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase();
  return 'Color(0x$hex)';
}

class StepperConfig {
  const StepperConfig({
    this.count = 5,
    this.activeSize = 36,
    this.inactiveSize = 20,
    this.gap = 12,
    this.rotationDegrees = 30,
    this.activeRadius = 10,
    this.inactiveRadius = 90,
    this.durationMs = 450,
    this.curveId = 'easeOutBack',
    this.showBorder = true,
    this.activeColorValue = 0xFF1B7F5C,
    this.inactiveColorValue = 0xFFC84B31,
    this.borderColorValue = 0xFF1B7F5C,
    this.paletteName = 'Signal',
  });

  final int count;
  final double activeSize;
  final double inactiveSize;
  final double gap;
  final double rotationDegrees;
  final double activeRadius;
  final double inactiveRadius;
  final int durationMs;
  final String curveId;
  final bool showBorder;
  final int activeColorValue;
  final int inactiveColorValue;
  final int borderColorValue;
  final String paletteName;

  Color get activeColor => Color(activeColorValue);
  Color get inactiveColor => Color(inactiveColorValue);
  Color get borderColor => Color(borderColorValue);
  MotionCurveOption get curveOption => curveOptionById(curveId);

  StepperConfig copyWith({
    int? count,
    double? activeSize,
    double? inactiveSize,
    double? gap,
    double? rotationDegrees,
    double? activeRadius,
    double? inactiveRadius,
    int? durationMs,
    String? curveId,
    bool? showBorder,
    int? activeColorValue,
    int? inactiveColorValue,
    int? borderColorValue,
    String? paletteName,
  }) {
    return StepperConfig(
      count: count ?? this.count,
      activeSize: activeSize ?? this.activeSize,
      inactiveSize: inactiveSize ?? this.inactiveSize,
      gap: gap ?? this.gap,
      rotationDegrees: rotationDegrees ?? this.rotationDegrees,
      activeRadius: activeRadius ?? this.activeRadius,
      inactiveRadius: inactiveRadius ?? this.inactiveRadius,
      durationMs: durationMs ?? this.durationMs,
      curveId: curveId ?? this.curveId,
      showBorder: showBorder ?? this.showBorder,
      activeColorValue: activeColorValue ?? this.activeColorValue,
      inactiveColorValue: inactiveColorValue ?? this.inactiveColorValue,
      borderColorValue: borderColorValue ?? this.borderColorValue,
      paletteName: paletteName ?? this.paletteName,
    );
  }

  StepperConfig withRandomPalette([Random? random]) {
    final rng = random ?? Random();
    final double activeHue = rng.nextDouble() * 360.0;
    final double inactiveHue = (activeHue + 135 + rng.nextDouble() * 90) % 360.0;
    final Color active = HSLColor.fromAHSL(1, activeHue, 0.62, 0.36).toColor();
    final Color inactive = HSLColor.fromAHSL(1, inactiveHue, 0.56, 0.48).toColor();
    return copyWith(
      activeColorValue: active.toARGB32(),
      inactiveColorValue: inactive.toARGB32(),
      borderColorValue: active.toARGB32(),
      paletteName: 'Random ${colorToHex(active)}',
    );
  }

  Map<String, dynamic> toJson() => {
        'count': count,
        'activeSize': activeSize,
        'inactiveSize': inactiveSize,
        'gap': gap,
        'rotationDegrees': rotationDegrees,
        'activeRadius': activeRadius,
        'inactiveRadius': inactiveRadius,
        'durationMs': durationMs,
        'curveId': curveId,
        'showBorder': showBorder,
        'activeColorValue': activeColorValue,
        'inactiveColorValue': inactiveColorValue,
        'borderColorValue': borderColorValue,
        'paletteName': paletteName,
      };

  factory StepperConfig.fromJson(Map<String, dynamic> json) {
    return StepperConfig(
      count: (json['count'] as num?)?.toInt().clamp(3, 9) ?? 5,
      activeSize: (json['activeSize'] as num?)?.toDouble().clamp(24, 56) ?? 36,
      inactiveSize: (json['inactiveSize'] as num?)?.toDouble().clamp(12, 32) ?? 20,
      gap: (json['gap'] as num?)?.toDouble().clamp(4, 24) ?? 12,
      rotationDegrees: (json['rotationDegrees'] as num?)?.toDouble().clamp(0, 90) ?? 30,
      activeRadius: (json['activeRadius'] as num?)?.toDouble().clamp(0, 90) ?? 10,
      inactiveRadius: (json['inactiveRadius'] as num?)?.toDouble().clamp(0, 90) ?? 90,
      durationMs: (json['durationMs'] as num?)?.toInt().clamp(150, 1000) ?? 450,
      curveId: json['curveId'] as String? ?? 'easeOutBack',
      showBorder: json['showBorder'] as bool? ?? true,
      activeColorValue: (json['activeColorValue'] as num?)?.toInt() ?? 0xFF1B7F5C,
      inactiveColorValue: (json['inactiveColorValue'] as num?)?.toInt() ?? 0xFFC84B31,
      borderColorValue: (json['borderColorValue'] as num?)?.toInt() ?? 0xFF1B7F5C,
      paletteName: json['paletteName'] as String? ?? 'Signal',
    );
  }

  String toDartSnippet() {
    final String angleExpr = rotationDegrees == 0
        ? '0'
        : '${(rotationDegrees / 180).toStringAsFixed(3)} * pi';
    final String borderLine = showBorder
        ? 'border: isActive ? Border.all(color: const ${colorToDartLiteral(borderColor)}, width: 2) : null,'
        : 'border: null,';

    return '''
// Generated by PulseStep (Flutter AnimatedContainer Stepper)
import 'dart:math' show pi;
import 'package:flutter/material.dart';

Widget buildStepIndicator({
  required int index,
  required int currentIndex,
  required VoidCallback onTap,
}) {
  final bool isActive = index == currentIndex;
  const Duration duration = Duration(milliseconds: $durationMs);

  return GestureDetector(
    onTap: onTap,
    child: AnimatedRotation(
      turns: isActive ? ${(rotationDegrees / 360).toStringAsFixed(3)} : 0, // $angleExpr rad
      duration: duration,
      curve: ${curveOption.dartName},
      child: AnimatedContainer(
        duration: duration,
        curve: ${curveOption.dartName},
        padding: const EdgeInsets.all(3),
        margin: const EdgeInsets.symmetric(horizontal: ${(gap / 2).toStringAsFixed(1)}),
        decoration: BoxDecoration(
          $borderLine
          borderRadius: BorderRadius.circular(${(activeRadius + 3).toStringAsFixed(0)}),
        ),
        child: AnimatedContainer(
          duration: duration,
          curve: ${curveOption.dartName},
          width: isActive ? ${activeSize.toStringAsFixed(0)} : ${inactiveSize.toStringAsFixed(0)},
          height: isActive ? ${activeSize.toStringAsFixed(0)} : ${inactiveSize.toStringAsFixed(0)},
          decoration: BoxDecoration(
            color: isActive
                ? const ${colorToDartLiteral(activeColor)}
                : const ${colorToDartLiteral(inactiveColor)},
            borderRadius: BorderRadius.circular(
              isActive ? ${activeRadius.toStringAsFixed(0)} : ${inactiveRadius.toStringAsFixed(0)},
            ),
          ),
        ),
      ),
    ),
  );
}
''';
  }
}

class StepperPreset {
  const StepperPreset({
    required this.id,
    required this.name,
    required this.note,
    required this.config,
    this.isCustom = false,
  });

  final String id;
  final String name;
  final String note;
  final StepperConfig config;
  final bool isCustom;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'note': note,
        'config': config.toJson(),
      };

  factory StepperPreset.fromJson(Map<String, dynamic> json) {
    return StepperPreset(
      id: json['id'] as String? ?? UniqueKey().toString(),
      name: json['name'] as String? ?? 'Untitled Preset',
      note: json['note'] as String? ?? 'Saved configuration',
      config: StepperConfig.fromJson(
        (json['config'] as Map<String, dynamic>?) ?? const {},
      ),
      isCustom: true,
    );
  }

  static List<StepperPreset> decodeList(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! List) return const [];
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(StepperPreset.fromJson)
        .toList();
  }

  static String encodeList(List<StepperPreset> presets) {
    return jsonEncode(presets.map((p) => p.toJson()).toList());
  }
}

const List<StepperPreset> kBuiltInPresets = [
  StepperPreset(
    id: 'builtin-original',
    name: 'Original Tilt',
    note: 'Honors the first MySmooth experiment: 5 nodes, 30 deg turn, green/coral contrast.',
    config: StepperConfig(),
  ),
  StepperPreset(
    id: 'builtin-diamond',
    name: 'Diamond Pulse',
    note: 'Sharp 45 deg rotated amber tile with crisp slate companion dots.',
    config: StepperConfig(
      count: 6,
      activeSize: 38,
      inactiveSize: 16,
      gap: 14,
      rotationDegrees: 45,
      activeRadius: 6,
      inactiveRadius: 90,
      durationMs: 400,
      curveId: 'easeOutCubic',
      activeColorValue: 0xFFB45309,
      inactiveColorValue: 0xFF64748B,
      borderColorValue: 0xFFB45309,
      paletteName: 'Amber Ink',
    ),
  ),
  StepperPreset(
    id: 'builtin-minimal',
    name: 'Minimal Dots',
    note: 'No rotation or border — clean pill-to-dot progression for onboarding.',
    config: StepperConfig(
      count: 4,
      activeSize: 32,
      inactiveSize: 14,
      gap: 16,
      rotationDegrees: 0,
      activeRadius: 90,
      inactiveRadius: 90,
      durationMs: 280,
      curveId: 'easeInOut',
      showBorder: false,
      activeColorValue: 0xFF1D4ED8,
      inactiveColorValue: 0xFF94A3B8,
      borderColorValue: 0xFF1D4ED8,
      paletteName: 'Cobalt',
    ),
  ),
  StepperPreset(
    id: 'builtin-breathe',
    name: 'Slow Morph',
    note: '7 plum squares with a slow 800 ms linear transition.',
    config: StepperConfig(
      count: 7,
      activeSize: 40,
      inactiveSize: 18,
      gap: 10,
      rotationDegrees: 15,
      activeRadius: 4,
      inactiveRadius: 6,
      durationMs: 800,
      curveId: 'linear',
      showBorder: true,
      activeColorValue: 0xFF86198F,
      inactiveColorValue: 0xFF64748B,
      borderColorValue: 0xFF86198F,
      paletteName: 'Plum Slate',
    ),
  ),
];
