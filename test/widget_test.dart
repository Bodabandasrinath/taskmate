import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:taskmate/main.dart';
import 'package:taskmate/presentation/providers/app_providers.dart';

void main() {
  testWidgets('TaskMateApp smoke test', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'is_first_time': true});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const TaskMateApp(),
      ),
    );

    // Initial splash frame
    expect(find.text('TaskMate'), findsOneWidget);

    // Advance time past the splash duration so timer completes
    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pumpAndSettle();

    // Verify navigation landed on Onboarding screen
    expect(find.text('Smart Task Management for Gig Workers'), findsOneWidget);
  });
}
