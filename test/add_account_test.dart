import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotify_proj/add_account.dart';
import 'package:spotify_proj/profile.dart';

void main() {
  setUp(() {
    PlanController.instance.reset();
    profileDetailsNotifier.value = const ProfileDetails(
      name: 'Nonoy',
      avatarColor: Color(0xFFB9A1D6),
    );
  });

  testWidgets('adding a member via Edit your plan', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AddAccountPage()));

    // Remove one member so the 6/6 Family plan has room for a new member.
    await tester.scrollUntilVisible(find.text('Edit your plan'), 200);
    await tester.tap(find.text('Edit your plan'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Remove Member A'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add member'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Alex');
    await tester.pump();
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.text('Member A'), findsNothing);
    expect(find.text('Alex'), findsOneWidget);
  });

  testWidgets('removing a member via member sheet', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AddAccountPage()));

    await tester.ensureVisible(find.text('Member B'));
    await tester.tap(find.text('Member B'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Remove from plan'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();

    expect(find.text('Member B'), findsNothing);
    expect(find.text('Removed Member B from your plan'), findsOneWidget);
  });

  testWidgets('adding another account shows it under Other accounts',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AddAccountPage()));

    await tester.scrollUntilVisible(find.text('Add a different account'), 200);
    await tester.tap(find.text('Add a different account'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Juswa');
    await tester.enterText(fields.at(1), 'juswa@example.com');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Juswa'), findsOneWidget);
  });

  testWidgets('full plan shows the full SnackBar', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AddAccountPage()));

    await tester.scrollUntilVisible(find.text('Edit your plan'), 200);
    await tester.tap(find.text('Edit your plan'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add member'));
    await tester.pumpAndSettle();

    expect(find.text('Your Family plan is full (6/6)'), findsOneWidget);
  });
}
