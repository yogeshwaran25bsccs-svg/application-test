import 'package:material_ui/material_ui.dart';

import '../models/contribution.dart';
import '../providers/chit_provider.dart';
import '../services/chit_calculator.dart';
import 'unpaid_members_screen.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key, required this.provider});

  final ChitProvider provider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AnimatedBuilder(
      animation: provider,
      builder: (context, _) {
        final overdue = provider.contributions
            .where((c) => c.status == PaymentStatus.overdue)
            .toList();
        final pending = provider.contributions
            .where((c) => c.status == PaymentStatus.pending)
            .toList();
        final recentAuctions = provider.auctions.take(5).toList();

        final totalCount =
            overdue.length + pending.length + recentAuctions.length;

        return Scaffold(
          appBar: AppBar(title: const Text('Notifications')),
          body: totalCount == 0
              ? const Center(
                  child: Text('You are all caught up! No new notifications.'),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                  children: [
                    if (overdue.isNotEmpty) ...[
                      Text(
                        'Overdue Payment Alerts',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      ...overdue.map((c) => Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: scheme.errorContainer,
                                foregroundColor: scheme.onErrorContainer,
                                child: const Icon(Icons.warning_amber_rounded),
                              ),
                              title: Text(
                                '${c.memberName} is overdue',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                'Month ${c.monthNumber} • ${ChitCalculator.formatExactCurrency(c.amount)} pending',
                              ),
                              trailing: TextButton(
                                onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => UnpaidMembersScreen(
                                      provider: provider,
                                      initialFilter: PaymentStatus.overdue,
                                    ),
                                  ),
                                ),
                                child: const Text('View'),
                              ),
                            ),
                          )),
                      const SizedBox(height: 16),
                    ],
                    if (pending.isNotEmpty) ...[
                      Text(
                        'Upcoming Payment Reminders',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      ...pending.map((c) => Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor:
                                    const Color(0xFFEA580C).withValues(alpha: 0.14),
                                foregroundColor: const Color(0xFFEA580C),
                                child: const Icon(Icons.schedule_rounded),
                              ),
                              title: Text(
                                'Reminder: ${c.memberName}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                'Month ${c.monthNumber} • ${ChitCalculator.formatExactCurrency(c.amount)} due',
                              ),
                              trailing: TextButton(
                                onPressed: () =>
                                    provider.toggleContributionStatus(c.id),
                                child: const Text('Mark Paid'),
                              ),
                            ),
                          )),
                      const SizedBox(height: 16),
                    ],
                    if (recentAuctions.isNotEmpty) ...[
                      Text(
                        'Auction Updates',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      ...recentAuctions.map((a) => Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: scheme.primaryContainer,
                                foregroundColor: scheme.onPrimaryContainer,
                                child: const Icon(Icons.gavel_rounded),
                              ),
                              title: Text(
                                '${a.winnerName} won Month ${a.monthNumber}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                '${a.chitGroupName} • Payout ${ChitCalculator.formatCurrency(a.payoutAmount)}',
                              ),
                            ),
                          )),
                    ],
                  ],
                ),
        );
      },
    );
  }
}
