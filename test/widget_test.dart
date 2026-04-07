import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:my_first_app/main.dart';
import 'package:my_first_app/providers/app_state.dart';
import 'package:my_first_app/screens/dashboard.dart';

void main() {
  testWidgets('Dashboard loads test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (context) => AppState(),
        child: const FarmerApp(),
      ),
    );

    // Verify that our dashboard is visible.
    expect(find.byType(DashboardScreen), findsOneWidget);
  });
}
