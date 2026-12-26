import 'package:flutter/material.dart';

import '../models/stepper_config.dart';

class StepperStage extends StatelessWidget {
  const StepperStage({
    super.key,
    required this.config,
    required this.currentIndex,
    required this.onSelect,
    required this.reducedMotion,
    this.compact = false,
  });

  final StepperConfig config;
  final int currentIndex;
  final ValueChanged<int> onSelect;
  final bool reducedMotion;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final bool disableAnim =
        reducedMotion || MediaQuery.of(context).disableAnimations;
    final Duration duration =
        disableAnim ? Duration.zero : Duration(milliseconds: config.durationMs);
    final Curve curve = config.curveOption.curve;
    final double scale = compact ? 0.78 : 1.0;

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: config.gap * scale,
      runSpacing: config.gap * scale,
      children: List.generate(config.count, (index) {
        final bool isActive = index == currentIndex;
        final double size =
            (isActive ? config.activeSize : config.inactiveSize) * scale;
        final double radius =
            isActive ? config.activeRadius : config.inactiveRadius;

        return Semantics(
          button: true,
          selected: isActive,
          label: 'Step ${index + 1} of ${config.count}',
          child: Tooltip(
            message: 'Jump to step ${index + 1}',
            child: InkWell(
              onTap: () => onSelect(index),
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: AnimatedRotation(
                  turns: isActive ? config.rotationDegrees / 360.0 : 0.0,
                  duration: duration,
                  curve: curve,
                  child: AnimatedContainer(
                    duration: duration,
                    curve: curve,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      border: isActive && config.showBorder
                          ? Border.all(color: config.borderColor, width: 2)
                          : Border.all(color: Colors.transparent, width: 2),
                      borderRadius: BorderRadius.circular(radius + 4),
                    ),
                    child: AnimatedContainer(
                      duration: duration,
                      curve: curve,
                      width: size,
                      height: size,
                      decoration: BoxDecoration(
                        color: isActive
                            ? config.activeColor
                            : config.inactiveColor,
                        borderRadius: BorderRadius.circular(radius),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
