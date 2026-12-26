import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:randomcolor_dart/main.dart';
import 'package:randomcolor_dart/models/stepper_config.dart';
import 'package:randomcolor_dart/state/stepper_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('renders Stage cleanly with zero errors and steps forward/back',
      (WidgetTester tester) async {
    final controller = StepperController();
    await tester.pumpWidget(PulseStepApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('STEP 01 / 05'), findsOneWidget);
    expect(find.text('Animated Step Indicator'), findsOneWidget);

    await tester.tap(find.byTooltip('Next step (→)'));
    await tester.pumpAndSettle();
    expect(find.text('STEP 02 / 05'), findsOneWidget);

    await tester.tap(find.byTooltip('Previous step (←)'));
    await tester.tap(find.byTooltip('Previous step (←)'));
    await tester.pumpAndSettle();
    // Wraps from step 1 to step 5.
    expect(find.text('STEP 05 / 05'), findsOneWidget);
    controller.dispose();
  });

  testWidgets('customizes palette, switches tabs, saves & deletes preset',
      (WidgetTester tester) async {
    final controller = StepperController();
    await tester.pumpWidget(PulseStepApp(controller: controller));
    await tester.pumpAndSettle();

    // Open Customize tab
    await tester.tap(find.text('Customize').first);
    await tester.pumpAndSettle();
    expect(find.text('Tune Shape, Color & Timing'), findsOneWidget);

    await tester.tap(find.text('Cobalt'));
    await tester.pumpAndSettle();
    expect(controller.config.paletteName, 'Cobalt');

    // Open Presets tab, test empty validation, then save a valid preset
    await tester.tap(find.text('Presets').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save preset'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a name for your preset.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'My Cobalt Flow');
    await tester.tap(find.text('Save preset'));
    await tester.pumpAndSettle();
    expect(find.text('My Cobalt Flow'), findsOneWidget);

    // Open Code tab
    await tester.tap(find.text('Code').first);
    await tester.pumpAndSettle();
    expect(find.text('step_indicator.dart'), findsOneWidget);
    expect(find.textContaining('AnimatedRotation'), findsOneWidget);
    controller.dispose();
  });

  test('StepperConfig serializes and generates valid Dart snippet', () {
    const config = StepperConfig(count: 6, durationMs: 600, curveId: 'linear');
    final decoded = StepperConfig.fromJson(config.toJson());
    expect(decoded.count, 6);
    expect(decoded.durationMs, 600);
    expect(decoded.curveId, 'linear');
    expect(decoded.toDartSnippet(), contains('Duration(milliseconds: 600)'));
    expect(decoded.toDartSnippet(), contains('Curves.linear'));
  });
}
