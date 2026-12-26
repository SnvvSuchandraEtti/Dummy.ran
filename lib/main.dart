import 'package:device_preview/device_preview.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/code_screen.dart';
import 'screens/customize_screen.dart';
import 'screens/presets_screen.dart';
import 'screens/stage_screen.dart';
import 'state/stepper_controller.dart';

const bool _enableDevicePreview =
    bool.fromEnvironment('DEVICE_PREVIEW', defaultValue: false);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    DevicePreview(
      enabled: _enableDevicePreview,
      builder: (context) => const PulseStepApp(),
    ),
  );
}

class PulseStepApp extends StatefulWidget {
  const PulseStepApp({super.key, this.controller});

  final StepperController? controller;

  @override
  State<PulseStepApp> createState() => _PulseStepAppState();
}

class _PulseStepAppState extends State<PulseStepApp> {
  late final StepperController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? StepperController();
    _controller.loadSavedPresets();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  ThemeData _buildTheme(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    const Color seed = Color(0xFF1B7F5C);
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
      surface: isDark ? const Color(0xFF191C22) : const Color(0xFFFFFFFF),
    ).copyWith(
      surfaceContainerLow:
          isDark ? const Color(0xFF20242C) : const Color(0xFFF2EFE9),
      outlineVariant:
          isDark ? const Color(0xFF2D333F) : const Color(0xFFE2DDD3),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor:
          isDark ? const Color(0xFF111317) : const Color(0xFFF7F5F0),
      appBarTheme: AppBarTheme(
        backgroundColor:
            isDark ? const Color(0xFF111317) : const Color(0xFFF7F5F0),
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: seed.withValues(alpha: isDark ? 0.28 : 0.14),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor:
            isDark ? const Color(0xFF14171D) : const Color(0xFFF2EFE9),
        indicatorColor: seed.withValues(alpha: isDark ? 0.28 : 0.14),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'PulseStep — Animated Stepper Lab',
          locale: _enableDevicePreview ? DevicePreview.locale(context) : null,
          builder: _enableDevicePreview ? DevicePreview.appBuilder : null,
          theme: _buildTheme(Brightness.light),
          darkTheme: _buildTheme(Brightness.dark),
          themeMode: _controller.themeMode,
          home: PulseStepShell(controller: _controller),
        );
      },
    );
  }
}

class _NextStepIntent extends Intent {
  const _NextStepIntent();
}

class _PrevStepIntent extends Intent {
  const _PrevStepIntent();
}

class _TogglePlayIntent extends Intent {
  const _TogglePlayIntent();
}

class _RandomizeIntent extends Intent {
  const _RandomizeIntent();
}

class _JumpStepIntent extends Intent {
  const _JumpStepIntent(this.index);
  final int index;
}

class PulseStepShell extends StatefulWidget {
  const PulseStepShell({super.key, required this.controller});

  final StepperController controller;

  @override
  State<PulseStepShell> createState() => _PulseStepShellState();
}

class _PulseStepShellState extends State<PulseStepShell> {
  int _selectedIndex = 0;

  void _setTab(int index) {
    setState(() => _selectedIndex = index);
  }

  void _showAboutDialog() {
    showAboutDialog(
      context: context,
      applicationName: 'PulseStep',
      applicationVersion: '1.0.0',
      applicationIcon: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: const Color(0xFF1B7F5C),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.linear_scale_rounded, color: Colors.white),
      ),
      children: const [
        Text(
          'An interactive Flutter learning lab upgraded from the original MySmooth animated stepper experiment (randomcolor_dart). '
          'Customize geometry, motion curves, contrast palettes, save local presets, and copy ready-to-use Dart code.',
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final bool isWide = MediaQuery.sizeOf(context).width >= 840;
    final bool isDark = widget.controller.themeMode == ThemeMode.dark;

    const destinations = [
      (
        icon: Icons.play_circle_outline_rounded,
        selectedIcon: Icons.play_circle_rounded,
        label: 'Stage',
      ),
      (
        icon: Icons.tune_outlined,
        selectedIcon: Icons.tune_rounded,
        label: 'Customize',
      ),
      (
        icon: Icons.bookmarks_outlined,
        selectedIcon: Icons.bookmarks_rounded,
        label: 'Presets',
      ),
      (
        icon: Icons.code_outlined,
        selectedIcon: Icons.code_rounded,
        label: 'Code',
      ),
    ];

    final List<Widget> screens = [
      StageScreen(
        controller: widget.controller,
        onOpenCustomize: () => _setTab(1),
        onOpenCode: () => _setTab(3),
      ),
      CustomizeScreen(controller: widget.controller),
      PresetsScreen(
        controller: widget.controller,
        onLoaded: () => _setTab(0),
      ),
      CodeScreen(controller: widget.controller),
    ];

    final Widget scaffold = Scaffold(
      appBar: AppBar(
        titleSpacing: isWide ? 24 : 16,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: widget.controller.config.activeColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Transform.rotate(
                angle: 0.4,
                child: const Icon(
                  Icons.crop_square_rounded,
                  size: 16,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'PulseStep',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: colors.outlineVariant),
        ),
        actions: [
          IconButton(
            tooltip: isDark ? 'Switch to light theme' : 'Switch to dark theme',
            onPressed: widget.controller.toggleThemeMode,
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
          ),
          IconButton(
            tooltip: 'About PulseStep',
            onPressed: _showAboutDialog,
            icon: const Icon(Icons.info_outline_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: isWide
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: _setTab,
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    for (final d in destinations)
                      NavigationRailDestination(
                        icon: Icon(d.icon),
                        selectedIcon: Icon(d.selectedIcon),
                        label: Text(d.label),
                      ),
                  ],
                ),
                VerticalDivider(width: 1, color: colors.outlineVariant),
                Expanded(child: screens[_selectedIndex]),
              ],
            )
          : screens[_selectedIndex],
      bottomNavigationBar: isWide
          ? null
          : NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: _setTab,
              destinations: [
                for (final d in destinations)
                  NavigationDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selectedIcon),
                    label: d.label,
                  ),
              ],
            ),
    );

    // Disable global shortcut interception when user is typing in a TextField on Presets tab.
    final bool shortcutsEnabled = _selectedIndex != 2;

    if (!shortcutsEnabled) {
      return scaffold;
    }

    return Shortcuts(
      shortcuts: <ShortcutActivator, Intent>{
        const SingleActivator(LogicalKeyboardKey.arrowRight):
            const _NextStepIntent(),
        const SingleActivator(LogicalKeyboardKey.arrowLeft):
            const _PrevStepIntent(),
        const SingleActivator(LogicalKeyboardKey.space):
            const _TogglePlayIntent(),
        const SingleActivator(LogicalKeyboardKey.keyR):
            const _RandomizeIntent(),
        for (int i = 0; i < 9; i++)
          SingleActivator(LogicalKeyboardKey(LogicalKeyboardKey.digit1.keyId + i)):
              _JumpStepIntent(i),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          _NextStepIntent: CallbackAction<_NextStepIntent>(
            onInvoke: (_) => widget.controller.next(),
          ),
          _PrevStepIntent: CallbackAction<_PrevStepIntent>(
            onInvoke: (_) => widget.controller.previous(),
          ),
          _TogglePlayIntent: CallbackAction<_TogglePlayIntent>(
            onInvoke: (_) {
              if (!widget.controller.reducedMotion) {
                widget.controller.toggleAutoPlay();
              }
              return null;
            },
          ),
          _RandomizeIntent: CallbackAction<_RandomizeIntent>(
            onInvoke: (_) => widget.controller.randomizeColors(),
          ),
          _JumpStepIntent: CallbackAction<_JumpStepIntent>(
            onInvoke: (intent) => widget.controller.jumpTo(intent.index),
          ),
        },
        child: Focus(
          autofocus: true,
          child: scaffold,
        ),
      ),
    );
  }
}
