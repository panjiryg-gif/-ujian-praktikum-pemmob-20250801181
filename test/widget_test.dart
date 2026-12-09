import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:campus_events_app/main.dart';
import 'package:campus_events_app/providers/app_state.dart';

void main() {
  testWidgets('CampusEventsApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(nim: '20250801181'),
        child: const CampusEventsApp(),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(CampusEventsApp), findsOneWidget);
  });
}
