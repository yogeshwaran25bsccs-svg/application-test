import 'package:material_ui/material_ui.dart';

import '../models/contribution.dart';
import '../providers/chit_provider.dart';
import '../services/chit_calculator.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key, required this.provider});

  final ChitProvider provider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AnimatedBuilder(
      animation: provider,
      builder: (context, _) {
        final totalCollected = provider.collectedThisMonth;
        final totalPending = provider.pendingDues;
        final totalDue = totalCollected + totalPending;
        final collectionRate = totalDue > 0 ? totalCollected / totalDue : 0.0;
        final totalDisbursed =
            provider.auctions.fold(0.0, (sum, a) => sum + a.payoutAmount);

        // Group contributions by month number
        final monthTotals = <int, _MonthBucket>{};
        for (final c in provider.contributions) {
          final bucket =
              monthTotals.putIfAbsent(c.monthNumber, () => _MonthBucket());
          if (c.status == PaymentStatus.paid) {
            bucket.paid += c.amount;
          } else {
            bucket.pending += c.amount;
          }
          bucket.count += 1;
        }
        final sortedMonths = monthTotals.keys.toList()
          ..sort((a, b) => b.compareTo(a));

        return Scaffold(
          appBar: AppBar(title: const Text('Collection & Payment Reports')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              // Overall summary hero card
              Card(
                color: scheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Overall Collection Rate',
                        style: TextStyle(
                          fontSize: 12,
                          color: scheme.onPrimaryContainer
                              .withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${(collectionRate * 100).round()}%',
                        style: theme.textTheme.headlineLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: collectionRate,
                          minHeight: 8,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _ReportMiniStat(
                            label: 'Collected',
                            value: ChitCalculator.formatCurrency(totalCollected),
                            color: scheme.onPrimaryContainer,
                          ),
                          _ReportMiniStat(
                            label: 'Pending',
                            value: ChitCalculator.formatCurrency(totalPending),
                            color: scheme.onPrimaryContainer,
                          ),
                          _ReportMiniStat(
                            label: 'Disbursed',
                            value: ChitCalculator.formatCurrency(totalDisbursed),
                            color: scheme.onPrimaryContainer,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Monthly summary
              Text(
                'Monthly Breakdown',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              if (sortedMonths.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('No monthly contribution data yet.'),
                  ),
                )
              else
                ...sortedMonths.map((month) {
                  final b = monthTotals[month]!;
                  final total = b.paid + b.pending;
                  final ratio = total > 0 ? b.paid / total : 0.0;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Month $month',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                              Text(
                                '${b.count} entries • ${(ratio * 100).round()}% paid',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: LinearProgressIndicator(
                              value: ratio,
                              minHeight: 7,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Paid: ${ChitCalculator.formatExactCurrency(b.paid)}',
                                style: const TextStyle(
                                  color: Color(0xFF16A34A),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                'Pending: ${ChitCalculator.formatExactCurrency(b.pending)}',
                                style: const TextStyle(
                                  color: Color(0xFFEA580C),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 20),

              // Group-wise report
              Text(
                'Group-wise Report',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              ...provider.groups.map((g) {
                final items = provider.contributionsForGroup(g.id);
                final paid = items
                    .where((c) => c.status == PaymentStatus.paid)
                    .fold(0.0, (sum, c) => sum + c.amount);
                final pending = items
                    .where((c) => c.status != PaymentStatus.paid)
                    .fold(0.0, (sum, c) => sum + c.amount);
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text(
                      g.name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      'Paid ${ChitCalculator.formatCurrency(paid)} • Pending ${ChitCalculator.formatCurrency(pending)}',
                    ),
                    trailing: Text(
                      ChitCalculator.formatCurrency(g.totalAmount),
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

class _MonthBucket {
  double paid = 0;
  double pending = 0;
  int count = 0;
}

class _ReportMiniStat extends StatelessWidget {
  const _ReportMiniStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: TextStyle(color: color.withValues(alpha: 0.8), fontSize: 11),
        ),
      ],
    );
  }
}
