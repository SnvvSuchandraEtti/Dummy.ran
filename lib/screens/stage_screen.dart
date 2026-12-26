import 'package:flutter/material.dart';

import '../models/stepper_config.dart';
import '../state/stepper_controller.dart';
import '../widgets/stepper_stage.dart';

class StageScreen extends StatelessWidget {
  const StageScreen({
    super.key,
    required this.controller,
    required this.onOpenCustomize,
    required this.onOpenCode,
  });

  final StepperController controller;
  final VoidCallback onOpenCustomize;
  final VoidCallback onOpenCode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final config = controller.config;
    final bool isWide = MediaQuery.sizeOf(context).width >= 900;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 40 : 16,
        vertical: isWide ? 28 : 16,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Editorial header strip
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: 16,
                runSpacing: 8,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'INTERACTIVE STAGE',
                        style: theme.textTheme.labelSmall?.copyWith(
                          letterSpacing: 1.4,
                          fontWeight: FontWeight.w700,
                          color: colors.primary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Animated Step Indicator',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.6,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tap any shape, use the arrows, or press ← / → to move between states.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  _StepCounterBadge(
                    current: controller.currentIndex + 1,
                    total: config.count,
                    accentColor: config.activeColor,
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Main canvas card
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: colors.outlineVariant),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isWide ? 36 : 16,
                    vertical: isWide ? 56 : 36,
                  ),
                  child: Column(
                    children: [
                      // Subtle dot-grid top meta bar
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _MetaTag(
                            icon: Icons.palette_outlined,
                            label: config.paletteName,
                            dotColor: config.activeColor,
                          ),
                          _MetaTag(
                            icon: controller.reducedMotion
                                ? Icons.accessibility_new
                                : Icons.speed,
                            label: controller.reducedMotion
                                ? 'Reduced motion'
                                : '${config.durationMs} ms · ${config.curveOption.label}',
                          ),
                        ],
                      ),
                      SizedBox(height: isWide ? 48 : 32),

                      // Interactive stage
                      ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 84),
                        child: Center(
                          child: StepperStage(
                            config: config,
                            currentIndex: controller.currentIndex,
                            onSelect: controller.jumpTo,
                            reducedMotion: controller.reducedMotion,
                          ),
                        ),
                      ),
                      SizedBox(height: isWide ? 48 : 32),

                      // Primary playback controls
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          IconButton.outlined(
                            tooltip: 'Previous step (←)',
                            onPressed: controller.previous,
                            icon: const Icon(Icons.arrow_back_rounded),
                            iconSize: 22,
                          ),
                          FilledButton.icon(
                            onPressed: controller.reducedMotion
                                ? null
                                : controller.toggleAutoPlay,
                            icon: Icon(
                              controller.isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                            ),
                            label: Text(
                              controller.isPlaying ? 'Pause' : 'Auto-play',
                            ),
                          ),
                          IconButton.outlined(
                            tooltip: 'Next step (→)',
                            onPressed: controller.next,
                            icon: const Icon(Icons.arrow_forward_rounded),
                            iconSize: 22,
                          ),
                          OutlinedButton.icon(
                            onPressed: controller.randomizeColors,
                            icon: const Icon(Icons.shuffle_rounded, size: 18),
                            label: const Text('Random color'),
                          ),
                          TextButton.icon(
                            onPressed: controller.resetToDefault,
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            label: const Text('Reset'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Live state readout tiles
              LayoutBuilder(
                builder: (context, constraints) {
                  final bool rowMode = constraints.maxWidth >= 640;
                  final tiles = [
                    _SpecTile(
                      label: 'Active / Inactive',
                      value:
                          '${colorToHex(config.activeColor)} / ${colorToHex(config.inactiveColor)}',
                      leading: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _ColorDot(color: config.activeColor),
                          const SizedBox(width: 4),
                          _ColorDot(color: config.inactiveColor),
                        ],
                      ),
                    ),
                    _SpecTile(
                      label: 'Geometry',
                      value:
                          '${config.activeSize.round()}px → ${config.inactiveSize.round()}px · ${config.rotationDegrees.round()}° tilt',
                      leading: Icon(Icons.crop_rotate_rounded,
                          size: 18, color: colors.onSurfaceVariant),
                    ),
                    _SpecTile(
                      label: 'Timing',
                      value:
                          '${config.durationMs} ms · ${config.curveOption.dartName}',
                      leading: Icon(Icons.timelapse_rounded,
                          size: 18, color: colors.onSurfaceVariant),
                    ),
                  ];

                  if (rowMode) {
                    return Row(
                      children: [
                        for (int i = 0; i < tiles.length; i++) ...[
                          Expanded(child: tiles[i]),
                          if (i != tiles.length - 1) const SizedBox(width: 12),
                        ],
                      ],
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (int i = 0; i < tiles.length; i++) ...[
                        tiles[i],
                        if (i != tiles.length - 1) const SizedBox(height: 10),
                      ],
                    ],
                  );
                },
              ),
              const SizedBox(height: 18),

              // Quick navigation & keyboard hints
              Card(
                elevation: 0,
                color: colors.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: colors.outlineVariant),
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      const Wrap(
                        spacing: 10,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _KeyHint(keys: '← / →', label: 'Step'),
                          _KeyHint(keys: 'Space', label: 'Play / Pause'),
                          _KeyHint(keys: 'R', label: 'Shuffle color'),
                          _KeyHint(keys: '1–9', label: 'Jump'),
                        ],
                      ),
                      Wrap(
                        spacing: 8,
                        children: [
                          TextButton(
                            onPressed: onOpenCustomize,
                            child: const Text('Customize'),
                          ),
                          FilledButton.tonalIcon(
                            onPressed: onOpenCode,
                            icon: const Icon(Icons.code_rounded, size: 18),
                            label: const Text('Get Dart code'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepCounterBadge extends StatelessWidget {
  const _StepCounterBadge({
    required this.current,
    required this.total,
    required this.accentColor,
  });

  final int current;
  final int total;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final String c = current.toString().padLeft(2, '0');
    final String t = total.toString().padLeft(2, '0');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: accentColor.withValues(alpha: 0.45)),
        color: accentColor.withValues(alpha: 0.08),
      ),
      child: Text(
        'STEP $c / $t',
        style: TextStyle(
          fontFamily: 'monospace',
          fontWeight: FontWeight.w700,
          fontSize: 13,
          color: accentColor,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

class _MetaTag extends StatelessWidget {
  const _MetaTag({
    required this.icon,
    required this.label,
    this.dotColor,
  });

  final IconData icon;
  final String label;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (dotColor != null) ...[
          _ColorDot(color: dotColor!),
          const SizedBox(width: 6),
        ] else ...[
          Icon(icon, size: 15, color: colors.onSurfaceVariant),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
      ],
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.black.withValues(alpha: 0.12)),
      ),
    );
  }
}

class _SpecTile extends StatelessWidget {
  const _SpecTile({
    required this.label,
    required this.value,
    required this.leading,
  });

  final String label;
  final String value;
  final Widget leading;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              leading,
              const SizedBox(width: 8),
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontFamily: 'monospace',
                ),
          ),
        ],
      ),
    );
  }
}

class _KeyHint extends StatelessWidget {
  const _KeyHint({required this.keys, required this.label});

  final String keys;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Text(
            keys,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}
