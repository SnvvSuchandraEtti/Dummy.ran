import 'package:flutter/material.dart';

import '../models/stepper_config.dart';
import '../state/stepper_controller.dart';
import '../widgets/stepper_stage.dart';

class PresetsScreen extends StatefulWidget {
  const PresetsScreen({
    super.key,
    required this.controller,
    required this.onLoaded,
  });

  final StepperController controller;
  final VoidCallback onLoaded;

  @override
  State<PresetsScreen> createState() => _PresetsScreenState();
}

class _PresetsScreenState extends State<PresetsScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  String? _errorText;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    setState(() {
      _errorText = null;
      _saving = true;
    });
    final error = await widget.controller.savePreset(
      name: _nameController.text,
      note: _noteController.text,
    );
    if (!mounted) return;
    setState(() {
      _saving = false;
      _errorText = error;
    });
    if (error == null) {
      final savedName = _nameController.text.trim();
      _nameController.clear();
      _noteController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved preset "$savedName"')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final bool isWide = MediaQuery.sizeOf(context).width >= 900;
    final custom = widget.controller.customPresets;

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
                'PRESETS',
                style: theme.textTheme.labelSmall?.copyWith(
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w700,
                  color: colors.primary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Save & Load Configurations',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.6,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Custom presets are saved locally in your browser/device storage.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),

              // Save current configuration form
              Card(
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
                        'Save current configuration',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 12),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final bool row = constraints.maxWidth >= 600;
                          final nameField = TextField(
                            controller: _nameController,
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              labelText: 'Preset name',
                              hintText: 'e.g. Onboarding Dots',
                              errorText: _errorText,
                              border: const OutlineInputBorder(),
                            ),
                            onChanged: (_) {
                              if (_errorText != null) {
                                setState(() => _errorText = null);
                              }
                            },
                          );
                          final noteField = TextField(
                            controller: _noteController,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _handleSave(),
                            decoration: const InputDecoration(
                              labelText: 'Short note (optional)',
                              hintText: 'Where you would use it',
                              border: OutlineInputBorder(),
                            ),
                          );
                          if (row) {
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: nameField),
                                const SizedBox(width: 12),
                                Expanded(child: noteField),
                              ],
                            );
                          }
                          return Column(
                            children: [
                              nameField,
                              const SizedBox(height: 12),
                              noteField,
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      Align(
                        alignment: Alignment.centerRight,
                        child: FilledButton.icon(
                          onPressed: _saving ? null : _handleSave,
                          icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                          label: Text(_saving ? 'Saving...' : 'Save preset'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Saved custom presets
              Text(
                'Your saved presets (${custom.length})',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              if (custom.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: colors.outlineVariant),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.bookmarks_outlined,
                        size: 32,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'No custom presets saved yet',
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tune the stepper on the Customize tab and save it above to reuse anytime.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                )
              else
                _PresetGrid(
                  presets: custom,
                  onLoad: (p) {
                    widget.controller.applyPreset(p);
                    widget.onLoaded();
                  },
                  onDelete: (p) async {
                    await widget.controller.deletePreset(p.id);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Removed "${p.name}"')),
                    );
                  },
                ),

              const SizedBox(height: 24),

              // Built-in presets
              Text(
                'Built-in presets',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              _PresetGrid(
                presets: kBuiltInPresets,
                onLoad: (p) {
                  widget.controller.applyPreset(p);
                  widget.onLoaded();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PresetGrid extends StatelessWidget {
  const _PresetGrid({
    required this.presets,
    required this.onLoad,
    this.onDelete,
  });

  final List<StepperPreset> presets;
  final ValueChanged<StepperPreset> onLoad;
  final ValueChanged<StepperPreset>? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final int cols = constraints.maxWidth >= 680 ? 2 : 1;
        final double width =
            cols == 2 ? (constraints.maxWidth - 14) / 2 : constraints.maxWidth;
        return Wrap(
          spacing: 14,
          runSpacing: 14,
          children: presets.map((preset) {
            return SizedBox(
              width: width,
              child: Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: colors.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 14),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: StepperStage(
                            config: preset.config,
                            currentIndex: 0,
                            onSelect: (_) => onLoad(preset),
                            reducedMotion: true,
                            compact: true,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              preset.name,
                              style: theme.textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          if (onDelete != null)
                            IconButton(
                              tooltip: 'Delete ${preset.name}',
                              onPressed: () => onDelete!(preset),
                              icon: const Icon(Icons.delete_outline_rounded,
                                  size: 20),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        preset.note,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: colors.onSurfaceVariant),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${preset.config.count} nodes · ${preset.config.durationMs} ms',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontFamily: 'monospace',
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          FilledButton.tonal(
                            onPressed: () => onLoad(preset),
                            child: const Text('Load'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
