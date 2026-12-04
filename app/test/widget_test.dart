import 'package:boxwise/widgets/buttons.dart';
import 'package:boxwise/widgets/numbered_box_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('NumberedBoxMotif renders the box number', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: NumberedBoxMotif(number: 7, size: 64)),
      ),
    );
    expect(find.text('#7'), findsOneWidget);
  });

  testWidgets('PrimaryButton shows its label', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PrimaryButton(
            label: 'Continue',
            icon: Icons.arrow_forward,
            onPressed: () {},
          ),
        ),
      ),
    );
    expect(find.text('Continue'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_forward), findsOneWidget);
  });

  testWidgets('PrimaryButton shows a spinner and keeps width while loading',
      (tester) async {
    // Capture the button's width when idle.
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: PrimaryButton(
              label: 'Continue',
              onPressed: () {},
            ),
          ),
        ),
      ),
    );
    final idleWidth = tester.getSize(find.byType(PrimaryButton)).width;

    // Switch to loading: spinner shows and the button width does not jump.
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: PrimaryButton(
              label: 'Continue',
              isLoading: true,
              onPressed: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      tester.getSize(find.byType(PrimaryButton)).width,
      equals(idleWidth),
      reason: 'loading state must not change the button width (no layout jump)',
    );
  });
}
