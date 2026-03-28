import 'package:flutter_test/flutter_test.dart';
import 'package:repo_swipe/main.dart';

void main() {
  testWidgets('Smoke test RepoSwipeApp', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const RepoSwipeApp());

    // Verify that the title RepoSwipe is present.
    expect(find.text('RepoSwipe'), findsOneWidget);
  });
}
