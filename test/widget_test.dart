import 'package:flutter_test/flutter_test.dart';
import 'package:tdb_shuttle_mobile/main.dart';

void main() {
  testWidgets('app boots to the placeholder home screen', (tester) async {
    await tester.pumpWidget(const TdbShuttleApp());
    expect(find.text('TDB Shuttle'), findsOneWidget);
  });
}
