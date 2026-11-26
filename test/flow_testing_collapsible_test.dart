import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:huliot_sims/providers/simulator_provider.dart';
import 'package:huliot_sims/simulators/flow_testing_lab/screens/flow_testing_lab_screen.dart';

void main() {
  group('Flow Testing Lab - Collapsible Panels & Full View', () {
    testWidgets('Desktop view: Collapsing Left & Right panels, Floating Buttons, and Full View toggle', (tester) async {
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final prov = SimulatorProvider();


      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<SimulatorProvider>.value(
            value: prov,
            child: const FlowTestingLabScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Verify Top Lab Bar contains 'Full View' button
      expect(find.text('Full View'), findsOneWidget);
      expect(find.text('Back to Hub'), findsOneWidget);

      // Verify Left Panel (USER CONTROLS) & Right Panel (TEST CONTROL PANEL) are initially open
      expect(find.text('USER CONTROLS & LIVE STRESS'), findsOneWidget);
      expect(find.text('TEST CONTROL PANEL'), findsOneWidget);

      // 2. Click Left Panel Header 'Hide' button to slide it in
      final hideButtons = find.text('Hide');
      expect(hideButtons, findsNWidgets(2)); // Left and Right panel header hide buttons
      await tester.tap(hideButtons.first);
      await tester.pumpAndSettle();

      // Left panel is collapsed, floating 'Controls' button appears
      expect(find.text('Controls'), findsOneWidget);

      // 3. Click the floating 'Controls' button to slide it back out
      await tester.tap(find.text('Controls'));
      await tester.pumpAndSettle();
      expect(find.text('USER CONTROLS & LIVE STRESS'), findsOneWidget);

      // 4. Click 'Full View' button on Top Bar
      await tester.tap(find.text('Full View'));
      await tester.pumpAndSettle();

      // Both panels are now hidden; 'Exit Full View' is shown
      expect(find.text('Exit Full View'), findsOneWidget);
      expect(find.text('FULL 3D VIEW ACTIVE'), findsOneWidget);
      expect(find.text('Controls'), findsOneWidget);
      expect(find.text('Tests'), findsOneWidget);

      // 5. Click 'Exit Full View' button on Top Bar to restore both panels
      await tester.tap(find.text('Exit Full View'));
      await tester.pumpAndSettle();

      expect(find.text('Full View'), findsOneWidget);
      expect(find.text('USER CONTROLS & LIVE STRESS'), findsOneWidget);
      expect(find.text('TEST CONTROL PANEL'), findsOneWidget);

      prov.dispose();
    });

    testWidgets('Mobile view: Tab switching, Full Screen 3D toggle & restore', (tester) async {
      tester.view.physicalSize = const Size(600, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final prov = SimulatorProvider();


      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<SimulatorProvider>.value(
            value: prov,
            child: const FlowTestingLabScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify mobile tabs are rendered
      expect(find.text('User Controls'), findsOneWidget);
      expect(find.text('3D Test Bench'), findsOneWidget);
      expect(find.text('Test Panel'), findsOneWidget);

      // Click 'Full View' button on top bar
      await tester.tap(find.text('Full View'));
      await tester.pumpAndSettle();

      // Mobile Full 3D view is active
      expect(find.text('Exit Full View (Show Tabs)'), findsOneWidget);

      // Click 'Exit Full View (Show Tabs)' to restore tabs
      await tester.tap(find.text('Exit Full View (Show Tabs)'));
      await tester.pumpAndSettle();

      expect(find.text('User Controls'), findsOneWidget);
      expect(find.text('3D Test Bench'), findsOneWidget);
      expect(find.text('Test Panel'), findsOneWidget);

      prov.dispose();
    });
  });
}
