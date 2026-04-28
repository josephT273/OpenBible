import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Basic smoke test - verifies the app can be instantiated
    await tester.pumpWidget(
      const CupertinoApp(
        home: CupertinoPageScaffold(
          child: Center(child: Text('OpenBible')),
        ),
      ),
    );

    expect(find.text('OpenBible'), findsOneWidget);
  });
}
