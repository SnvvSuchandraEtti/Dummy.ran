import 'package:flutter/material.dart';

import '../models/stepper_config.dart';
import '../state/stepper_controller.dart';
import '../widgets/stepper_stage.dart';

class CustomizeScreen extends StatelessWidget {
  const CustomizeScreen({
    super.key,
    required this.controller,
  });

  final StepperController controller;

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
              Text(
                'CUSTOMIZE',
                style: theme.textTheme.labelSmall?.copyWith(
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w700,
                  color: colors.primary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Tune Shape, Color & Timing',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.6,
                ),
              ),
              const SizedBox(height: 20),

              // Compact live preview pinned at top of customizer
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(color: colors.outlineVariant),
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
                  child: Column(
                    children: [
                      StepperStage(
                        config: config,
                        currentIndex: controller.currentIndex,
                        onSelect: controller.jumpTo,
                        reducedMotion: controller.reducedMotion,
                        compact: true,
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        alignment: WrapAlignment.center,
                        children: [
                          IconButton.outlined(
                            tooltip: 'Previous step',
                            onPressed: controller.previous,
                            icon: const Icon(Icons.arrow_back_rounded, size: 18),
                          ),
                          IconButton.outlined(
                            tooltip: 'Next step',
                            onPressed: controller.next,
                            icon:
                                const Icon(Icons.arrow_forward_rounded, size: 18),
                          ),
                          OutlinedButton.icon(
                            onPressed: controller.randomizeColors,
                            icon: const Icon(Icons.shuffle_rounded, size: 16),
                            label: const Text('Randomize'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Palettes
              _SectionCard(
                title: 'Color Palette',
                subtitle: 'Choose a curated pair or generate a random contrast set.',
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final palette in kBuiltInPalettes)
                      _PaletteChip(
                        palette: palette,
                        selected: config.paletteName == palette.name,
                        onTap: () => controller.applyPalette(palette),
                      ),
                    ActionChip(
                      avatar: const Icon(Icons.shuffle_rounded, size: 16),
                      label: const Text('Random pair'),
                      onPressed: controller.randomizeColors,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Geometry controls
              _SectionCard(
                title: 'Geometry',
                subtitle: 'Control node count, sizing, spacing, corner morph, and tilt.',
                child: Column(
                  children: [
                    _SliderControl(
                      label: 'Step count',
                      valueLabel: '${config.count}',
                      value: config.count.toDouble(),
                      min: 3,
                      max: 9,
                      divisions: 6,
                      onChanged: (v) => controller
                          .updateConfig(config.copyWith(count: v.round())),
                    ),
                    _SliderControl(
                      label: 'Active size',
                      valueLabel: '${config.activeSize.round()} px',
                      value: config.activeSize,
                      min: 24,
                      max: 56,
                      divisions: 16,
                      onChanged: (v) => controller
                          .updateConfig(config.copyWith(activeSize: v)),
                    ),
                    _SliderControl(
                      label: 'Inactive size',
                      valueLabel: '${config.inactiveSize.round()} px',
                      value: config.inactiveSize,
                      min: 12,
                      max: 32,
                      divisions: 10,
                      onChanged: (v) => controller
                          .updateConfig(config.copyWith(inactiveSize: v)),
                    ),
                    _SliderControl(
                      label: 'Spacing',
                      valueLabel: '${config.gap.round()} px',
                      value: config.gap,
                      min: 4,
                      max: 24,
                      divisions: 10,
                      onChanged: (v) =>
                          controller.updateConfig(config.copyWith(gap: v)),
                    ),
                    _SliderControl(
                      label: 'Active tilt',
                      valueLabel: '${config.rotationDegrees.round()}°',
                      value: config.rotationDegrees,
                      min: 0,
                      max: 90,
                      divisions: 6,
                      onChanged: (v) => controller
                          .updateConfig(config.copyWith(rotationDegrees: v)),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Active shape',
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        SegmentedButton<double>(
                          segments: const [
                            ButtonSegment(value: 0, label: Text('Square')),
                            ButtonSegment(value: 10, label: Text('Soft')),
                            ButtonSegment(value: 90, label: Text('Circle')),
                          ],
                          selected: {
                            config.activeRadius <= 2
                                ? 0
                                : (config.activeRadius >= 40 ? 90 : 10),
                          },
                          onSelectionChanged: (sel) => controller.updateConfig(
                            config.copyWith(activeRadius: sel.first),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Show outer frame on active step'),
                      value: config.showBorder,
                      onChanged: (v) => controller
                          .updateConfig(config.copyWith(showBorder: v)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Motion & Accessibility
              _SectionCard(
                title: 'Motion & Accessibility',
                subtitle: 'Choose easing curves or disable animation for reduced motion.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SliderControl(
                      label: 'Duration',
                      valueLabel: '${config.durationMs} ms',
                      value: config.durationMs.toDouble(),
                      min: 150,
                      max: 1000,
                      divisions: 17,
                      onChanged: (v) => controller
                          .updateConfig(config.copyWith(durationMs: v.round())),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Easing curve',
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final c in kMotionCurves)
                          ChoiceChip(
                            label: Text(c.label),
                            selected: config.curveId == c.id,
                            onSelected: (_) => controller
                                .updateConfig(config.copyWith(curveId: c.id)),
                          ),
                      ],
                    ),
                    const Divider(height: 24),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Reduced motion'),
                      subtitle: const Text(
                        'Switches state changes to instant transitions and pauses auto-play.',
                      ),
                      value: controller.reducedMotion,
                      onChanged: controller.setReducedMotion,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

class _PaletteChip extends StatelessWidget {
  const _PaletteChip({
    required this.palette,
    required this.selected,
    required this.onTap,
  });

  final StepperPalette palette;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      selected: selected,
      onSelected: (_) => onTap(),
      avatar: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: palette.activeColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 2),
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: palette.inactiveColor,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
      label: Text(palette.name),
    );
  }
}

class _SliderControl extends StatelessWidget {
  const _SliderControl({
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  final String label;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            Text(
              valueLabel,
              style: theme.textTheme.labelLarge?.copyWith(
                fontFamily: 'monospace',
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions,
          label: valueLabel,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
