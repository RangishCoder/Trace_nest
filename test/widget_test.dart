import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tracenest/presentation/screens/home/home_screen.dart';
import 'package:tracenest/presentation/providers/progress_provider.dart';
import 'package:tracenest/data/models/progress_model.dart';

class MockProgressNotifier extends ProgressNotifier {
  @override
  ProgressModel build() => ProgressModel();
}

void main() {
  testWidgets('TraceNest HomeScreen renders properly', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          progressProvider.overrideWith(() => MockProgressNotifier()),
        ],
        child: const MaterialApp(
          home: HomeScreen(),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('TraceNest'), findsOneWidget);

    // Advance time by 2 seconds to allow all delayed entry animations in flutter_animate to fire and complete
    await tester.pump(const Duration(seconds: 2));

    // Replace the tree with a SizedBox to trigger disposal of repeating background animation controller
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });
}
