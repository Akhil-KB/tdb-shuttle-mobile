import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tdb_shuttle_mobile/time/ist.dart';

import 'support/test_app.dart';

void main() {
  testWidgets('form fields expose semantic labels', (tester) async {
    final api = testApi();
    await pumpApp(tester, api: api);

    final tomorrow = istCalendarDate(fixedNow).add(const Duration(days: 1));
    await tester.tap(find.byKey(Key('date-${formatIstDate(tomorrow)}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('trip-${api.tenSeatTrip().id}')));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Pilgrim name'), findsOneWidget);
    expect(find.bySemanticsLabel('Phone number'), findsOneWidget);
    expect(find.bySemanticsLabel('Number of seats'), findsOneWidget);
  });

  testWidgets('switching to Malayalam changes labels, buttons and dates',
      (tester) async {
    await pumpApp(tester, api: testApi());

    expect(find.text('Route'), findsOneWidget);
    expect(find.text('My bookings'), findsOneWidget);
    expect(find.text('Nilakkal – Pamba'), findsWidgets);
    expect(find.textContaining('AM IST'), findsWidgets);

    await tester.tap(find.byKey(const Key('language-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Malayalam'));
    await tester.pumpAndSettle();

    expect(find.text('റൂട്ട്'), findsOneWidget);
    expect(find.text('എന്റെ ബുക്കിങ്ങുകൾ'), findsOneWidget);
    expect(find.text('നിലയ്ക്കൽ – പമ്പ'), findsWidgets);
    expect(find.textContaining('ഡിസംബർ'), findsWidgets);
  });

  testWidgets('booking result is announced and focus can move to it',
      (tester) async {
    final api = testApi();
    await pumpApp(tester, api: api);

    final tomorrow = istCalendarDate(fixedNow).add(const Duration(days: 1));
    await tester.tap(find.byKey(Key('date-${formatIstDate(tomorrow)}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('trip-${api.tenSeatTrip().id}')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('name-field')), 'Meera Nair');
    await tester.enterText(find.byKey(const Key('phone-field')), '9876543210');
    await tester.enterText(find.byKey(const Key('seats-field')), '3');
    await tester.ensureVisible(find.byKey(const Key('book-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('book-button')));
    await tester.pumpAndSettle();

    final liveRegion = tester.widget<Semantics>(
      find.ancestor(
        of: find.byKey(const Key('booking-success')),
        matching: find.byWidgetPredicate(
          (widget) => widget is Semantics && widget.properties.liveRegion == true,
        ),
      ),
    );
    expect(liveRegion.properties.liveRegion, isTrue);
  });

  testWidgets('largest text scale does not overflow the booking flow',
      (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpApp(tester, api: testApi());
    expect(tester.takeException(), isNull);

    final tomorrow = istCalendarDate(fixedNow).add(const Duration(days: 1));
    await tester.ensureVisible(find.byKey(Key('date-${formatIstDate(tomorrow)}')));
    await tester.tap(find.byKey(Key('date-${formatIstDate(tomorrow)}')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
