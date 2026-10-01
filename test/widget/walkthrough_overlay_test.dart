import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openbible/models/walkthrough_step.dart';
import 'package:openbible/widgets/walkthrough_overlay.dart';

void main() {
  testWidgets('WalkthroughOverlay renders steps, navigates next/back, and completes', (tester) async {
    final key1 = GlobalKey();
    final key2 = GlobalKey();

    var isCompleted = false;
    var isSkipped = false;
    var isDismissed = false;

    final steps = [
      WalkthroughStep(
        targetKey: key1,
        title: 'First Feature',
        description: 'This is the description for feature 1.',
        icon: Icons.star_rounded,
      ),
      WalkthroughStep(
        targetKey: key2,
        title: 'Second Feature',
        description: 'This is the description for feature 2.',
        icon: Icons.favorite_rounded,
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true),
        home: Scaffold(
          body: Stack(
            children: [
              Positioned(
                top: 50,
                left: 50,
                child: ElevatedButton(
                  key: key1,
                  onPressed: () {},
                  child: const Text('Button 1'),
                ),
              ),
              Positioned(
                top: 200,
                left: 50,
                child: ElevatedButton(
                  key: key2,
                  onPressed: () {},
                  child: const Text('Button 2'),
                ),
              ),
              WalkthroughOverlay(
                steps: steps,
                onDismiss: () => isDismissed = true,
                onComplete: () => isCompleted = true,
                onSkip: () => isSkipped = true,
              ),
            ],
          ),
        ),
      ),
    );

    // Initial post frame and animations
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Verify step 1 content
    expect(find.text('Step 1 of 2'), findsOneWidget);
    expect(find.text('First Feature'), findsOneWidget);
    expect(find.text('This is the description for feature 1.'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_rounded), findsNothing);

    // Tap Next to navigate to step 2
    await tester.tap(find.text('Next'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 400));

    // Verify step 2 content
    expect(find.text('Step 2 of 2'), findsOneWidget);
    expect(find.text('Second Feature'), findsOneWidget);
    expect(find.text('This is the description for feature 2.'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);

    // Tap Back to navigate back to step 1
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Step 1 of 2'), findsOneWidget);
    expect(find.text('First Feature'), findsOneWidget);

    // Tap Next again
    await tester.tap(find.text('Next'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 400));

    // Tap Done on last step
    await tester.tap(find.text('Done'));
    await tester.pump();

    expect(isCompleted, isTrue);
    expect(isDismissed, isTrue);
    expect(isSkipped, isFalse);
  });

  testWidgets('WalkthroughOverlay triggers onSkip when Skip button is tapped', (tester) async {
    final key1 = GlobalKey();

    var isSkipped = false;
    var isDismissed = false;

    final steps = [
      WalkthroughStep(
        targetKey: key1,
        title: 'Feature to Skip',
        description: 'Description before skipping.',
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true),
        home: Scaffold(
          body: Stack(
            children: [
              Positioned(
                top: 50,
                left: 50,
                child: SizedBox(
                  key: key1,
                  width: 60,
                  height: 30,
                ),
              ),
              WalkthroughOverlay(
                steps: steps,
                onDismiss: () => isDismissed = true,
                onSkip: () => isSkipped = true,
              ),
            ],
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Skip'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pump();

    expect(isSkipped, isTrue);
    expect(isDismissed, isTrue);
  });

  testWidgets('WalkthroughOverlay renders without Scaffold or Material ancestor', (tester) async {
    final key1 = GlobalKey();

    final steps = [
      WalkthroughStep(
        targetKey: key1,
        title: 'Standalone Feature',
        description: 'Testing without Material ancestor.',
      ),
    ];

    await tester.pumpWidget(
      Theme(
        data: ThemeData(useMaterial3: true),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Stack(
            children: [
              Positioned(
                top: 50,
                left: 50,
                child: SizedBox(key: key1, width: 40, height: 40),
              ),
              WalkthroughOverlay(
                steps: steps,
                onDismiss: () {},
              ),
            ],
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Verify it renders cleanly without any "No Material widget found" error
    expect(find.text('Standalone Feature'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
  });

  testWidgets('WalkthroughOverlay dismisses immediately if initial step target has zero size or unmounted', (tester) async {
    final unmountedKey = GlobalKey();
    var isDismissed = false;

    final steps = [
      WalkthroughStep(
        targetKey: unmountedKey,
        title: 'Missing Feature',
        description: 'Target is not mounted.',
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true),
        home: Scaffold(
          body: WalkthroughOverlay(
            steps: steps,
            onDismiss: () => isDismissed = true,
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));

    expect(isDismissed, isTrue);
    expect(find.text('Missing Feature'), findsNothing);
  });
}
