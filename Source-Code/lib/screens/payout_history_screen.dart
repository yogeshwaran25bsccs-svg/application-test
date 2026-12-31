import 'package:material_ui/material_ui.dart';

import '../providers/chit_provider.dart';
import '../services/chit_calculator.dart';

class PayoutHistoryScreen extends StatefulWidget {
  const PayoutHistoryScreen({super.key, required this.provider});

  final ChitProvider provider;

  @override
  State<PayoutHistoryScreen> createState() => _PayoutHistoryScreenState();
}

class _PayoutHistoryScreenState extends State<PayoutHistoryScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AnimatedBuilder(
      animation: widget.provider,
      builder: (context, _) {
        final allPayouts = widget.provider.auctions;
        final filtered = allPayouts.where((a) {
          final q = _query.toLowerCase();
          return a.winnerName.toLowerCase().contains(q) ||
              a.chitGroupName.toLowerCase().contains(q);
        }).toList();

        final totalDisbursed =
            allPayouts.fold(0.0, (sum, a) => sum + a.payoutAmount);
        final avgDividend = allPayouts.isEmpty
            ? 0.0
            : allPayouts.fold(0.0, (sum, a) => sum + a.dividendPerMember) /
                allPayouts.length;

        return Scaffold(
          appBar: AppBar(title: const Text('Payout History')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              // Summary card
              Card(
                color: scheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Disbursed',
                        style: TextStyle(
                          fontSize: 12,
                          color: scheme.onPrimaryContainer
                              .withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        ChitCalculator.formatExactCurrency(totalDisbursed),
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Text(
                            '${allPayouts.length} Payouts',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: scheme.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(width: 20),
                          Text(
                            'Avg Dividend: ${ChitCalculator.formatCurrency(avgDividend)}',
                            style: TextStyle(
                              color: scheme.onPrimaryContainer
                                  .withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SearchBar(
                hintText: 'Search by winner or chit group...',
                leading: const Icon(Icons.search),
                elevation: const WidgetStatePropertyAll(0),
                onChanged: (value) => setState(() => _query = value),
              ),
              const SizedBox(height: 14),
              if (filtered.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: Text('No payout records found.')),
                  ),
                )
              else
                ...filtered.map((a) {
                  final dateText = '${a.date.day}/${a.date.month}/${a.date.year}';
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: scheme.secondaryContainer,
                                foregroundColor: scheme.onSecondaryContainer,
                                child: Text(
                                  'M${a.monthNumber}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      a.winnerName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                      ),
                                    ),
                                    Text(
                                      '${a.chitGroupName} • $dateText',
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                ChitCalculator.formatCurrency(a.payoutAmount),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: scheme.primary,
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _DetailColumn(
                                label: 'Bid',
                                value: ChitCalculator.formatCurrency(a.bidAmount),
                              ),
                              _DetailColumn(
                                label: 'Commission',
                                value: ChitCalculator.formatCurrency(a.foremanCommission),
                              ),
                              _DetailColumn(
                                label: 'Dividend / Member',
                                value: ChitCalculator.formatCurrency(a.dividendPerMember),
                              ),
                            ],
                          ),
                        ],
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

class _DetailColumn extends StatelessWidget {
  const _DetailColumn({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    );
  }
}
