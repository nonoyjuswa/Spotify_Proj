import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotify_proj/add_account.dart';
import 'package:spotify_proj/premium.dart';
import 'package:spotify_proj/profile.dart';

void main() {
  setUp(() {
    PlanController.instance.reset();
    profileDetailsNotifier.value = const ProfileDetails(
      name: 'Nonoy',
      avatarColor: Color(0xFFB9A1D6),
    );
  });

  testWidgets('header shows the profile name', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: PremiumPage()));

    expect(find.text('Ready for you, Nonoy'), findsOneWidget);
  });

  testWidgets('tapping a download icon flips its tooltip', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: PremiumPage()));

    final downloadButton = find.byTooltip('Download Chillax Ka Muna!');
    await tester.ensureVisible(downloadButton);
    await tester.tap(downloadButton);
    await tester.pumpAndSettle();

    expect(find.byTooltip('Remove download'), findsOneWidget);
  });

  testWidgets('Manage opens AddAccountPage', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: PremiumPage()));

    final manageButton = find.byTooltip('Manage plan');
    await tester.ensureVisible(manageButton);
    await tester.tap(manageButton);
    await tester.pumpAndSettle();

    expect(find.text('Plan members'), findsOneWidget);
  });

  testWidgets('Show more opens Premium benefits', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: PremiumPage()));

    final showMore = find.text('Show more');
    await tester.ensureVisible(showMore);
    await tester.tap(showMore);
    await tester.pumpAndSettle();

    expect(find.text('Premium benefits'), findsOneWidget);
  });
}
