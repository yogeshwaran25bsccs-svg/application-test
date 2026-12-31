abstract final class ChitCalculator {
  static double calculateCommission({
    required double totalAmount,
    required double commissionPercent,
  }) {
    return totalAmount * (commissionPercent / 100);
  }

  static double calculateDividendPerMember({
    required double bidAmount,
    required double commission,
    required int memberCount,
  }) {
    if (memberCount <= 0) return 0;
    final distributable = bidAmount - commission;
    return distributable > 0 ? distributable / memberCount : 0;
  }

  static double calculateWinnerPayout({
    required double totalAmount,
    required double bidAmount,
  }) {
    final payout = totalAmount - bidAmount;
    return payout > 0 ? payout : 0;
  }

  static String formatCurrency(double amount) {
    final abs = amount.abs();
    final formatted = abs >= 100000
        ? '${(abs / 100000).toStringAsFixed(abs % 100000 == 0 ? 0 : 2)}L'
        : abs.toStringAsFixed(0).replaceAllMapped(
              RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
              (match) => '${match[1]},',
            );
    return amount < 0 ? '-₹$formatted' : '₹$formatted';
  }

  static String formatExactCurrency(double amount) {
    final rounded = amount.round();
    final str = rounded.abs().toString().replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (match) => '${match[1]},',
        );
    return rounded < 0 ? '-₹$str' : '₹$str';
  }
}
