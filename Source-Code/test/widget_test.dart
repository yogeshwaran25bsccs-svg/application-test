import 'package:chit_track/app.dart';
import 'package:chit_track/providers/chit_provider.dart';
import 'package:chit_track/services/chit_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ChitCalculator computes commission, dividend, and payout correctly', () {
    final commission = ChitCalculator.calculateCommission(
      totalAmount: 100000,
      commissionPercent: 5,
    );
    expect(commission, 5000);

    final dividend = ChitCalculator.calculateDividendPerMember(
      bidAmount: 15000,
      commission: commission,
      memberCount: 20,
    );
    expect(dividend, 500);

    final payout = ChitCalculator.calculateWinnerPayout(
      totalAmount: 100000,
      bidAmount: 15000,
    );
    expect(payout, 85000);
  });

  testWidgets('ChitTrackApp renders dashboard and switches tabs', (tester) async {
    final provider = ChitProvider()..loadSeedImmediately();
    await tester.pumpWidget(
      ChitTrackApp(provider: provider, showSplash: false, requireAuth: false),
    );
    await tester.pumpAndSettle();

    expect(find.text('Chit Track'), findsOneWidget);
    expect(find.text('Total Pool Value'), findsOneWidget);

    await tester.tap(find.text('Groups').last);
    await tester.pumpAndSettle();
    expect(find.text('Chit Groups'), findsOneWidget);

    await tester.tap(find.text('Members').last);
    await tester.pumpAndSettle();
    expect(find.text('Members'), findsWidgets);

    await tester.tap(find.text('Auctions').last);
    await tester.pumpAndSettle();
    expect(find.text('Auctions & Payout Turns'), findsOneWidget);
  });
}
