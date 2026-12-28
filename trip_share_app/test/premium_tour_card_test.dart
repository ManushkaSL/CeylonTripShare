import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trip_share_app/models/tour.dart';
import 'package:trip_share_app/theme/app_theme.dart';
import 'package:trip_share_app/widgets/premium_tour_card.dart';

void main() {
  Future<void> pumpCard(
    WidgetTester tester,
    Tour tour, {
    VoidCallback? onTap,
    VoidCallback? onShare,
  }) async {
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: PremiumTourCard(
              tour: tour,
              onTap: onTap ?? () {},
              onShare: onShare ?? () {},
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  }

  final scheduled = Tour(
    id: 'a',
    name: 'Yala Safari',
    imageUrl: '',
    startDate: DateTime(2027, 1, 16, 5, 30),
    lastJoiningTime: DateTime(2027, 1, 14, 18),
    totalSeats: 8,
    remainingSeats: 3,
    price: 12500,
    category: 'Safari',
    startLocation: 'Colombo',
    endLocation: 'Yala',
    endTime: '7:00 PM',
    operatorName: 'Wild Trails',
    whatsIncluded: const ['Lunch'],
    sourceIdleTourId: 'template',
  );

  testWidgets('scheduled tour shows its booking details', (tester) async {
    var opened = false;
    var shared = false;
    await pumpCard(
      tester,
      scheduled,
      onTap: () => opened = true,
      onShare: () => shared = true,
    );

    for (final text in [
      'Yala Safari',
      'By Wild Trails',
      'Colombo',
      'Departs 5:30 AM',
      'Yala',
      'Ends 7:00 PM',
      'Sat, 16 Jan',
      '3 of 8 left',
      'Book by Thu, 14 Jan, 6:00 PM',
      'Lunch',
      'Rs. 12,500',
      'per person',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }

    await tester.tap(find.byTooltip('Share tour'));
    expect((shared, opened), (true, false));
    await tester.tap(find.text('View tour'));
    expect(opened, isTrue);
  });

  testWidgets('idle tour asks for a date instead of showing one', (
    tester,
  ) async {
    await pumpCard(
      tester,
      scheduled.copyWith(sourceIdleTourId: '', remainingSeats: 8),
    );
    expect(find.text('Pick your date'), findsOneWidget);
    expect(find.text('Sat, 16 Jan'), findsNothing);
  });

  testWidgets('full tour says so', (tester) async {
    await pumpCard(tester, scheduled.copyWith(remainingSeats: 0));
    expect(find.text('Fully booked'), findsOneWidget);
    expect(find.text('None left'), findsOneWidget);
  });
}
