import 'package:material_ui/material_ui.dart';

import '../models/contribution.dart';
import '../providers/chit_provider.dart';
import '../services/chit_calculator.dart';
import '../widgets/create_chit_group_dialog.dart';

class GroupDetailScreen extends StatelessWidget {
  const GroupDetailScreen({
    super.key,
    required this.groupId,
    required this.provider,
  });

  final String groupId;
  final ChitProvider provider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AnimatedBuilder(
      animation: provider,
      builder: (context, _) {
        final idx = provider.groups.indexWhere((g) => g.id == groupId);
        if (idx == -1) {
          return Scaffold(
            appBar: AppBar(title: const Text('Chit Group')),
            body: const Center(child: Text('This chit group was deleted.')),
          );
        }
        final group = provider.groups[idx];
        final contributions = provider.contributionsForGroup(groupId);
        final auctions = provider.auctionsForGroup(groupId);

        return Scaffold(
          appBar: AppBar(
            title: Text(group.name),
            actions: [
              IconButton(
                tooltip: 'Edit chit track',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => showCreateChitGroupDialog(
                  context,
                  provider,
                  existing: group,
                ),
              ),
              IconButton(
                tooltip: 'Delete chit track',
                icon: Icon(Icons.delete_outline, color: scheme.error),
                onPressed: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Delete Chit Track?'),
                      content: Text(
                        'Are you sure you want to delete "${group.name}" and its associated payment and auction records?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(false),
                          child: const Text('Cancel'),
                        ),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: scheme.error,
                            foregroundColor: scheme.onError,
                          ),
                          onPressed: () => Navigator.of(ctx).pop(true),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  );
                  if (confirmed == true) {
                    await provider.deleteGroup(group.id);
                    if (context.mounted) Navigator.of(context).pop();
                  }
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Card(
                color: scheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Pool',
                        style: TextStyle(color: scheme.onPrimaryContainer),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        ChitCalculator.formatExactCurrency(group.totalAmount),
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: group.progress,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Month ${group.currentMonth} of ${group.durationMonths}  •  ${ChitCalculator.formatExactCurrency(group.monthlyContribution)}/month  •  ${group.commissionPercent.toStringAsFixed(0)}% commission',
                        style: TextStyle(
                          color: scheme.onPrimaryContainer,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Member Payments',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              if (contributions.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('No payment records yet for this group.'),
                  ),
                )
              else
                ...contributions.map((c) {
                  final paid = c.status == PaymentStatus.paid;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: Icon(
                        paid ? Icons.check_circle : Icons.radio_button_unchecked,
                        color: paid ? Colors.green.shade700 : Colors.orange.shade700,
                      ),
                      title: Text(c.memberName, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text('Month ${c.monthNumber} • ${ChitCalculator.formatExactCurrency(c.amount)}'),
                      trailing: TextButton(
                        onPressed: () => provider.toggleContributionStatus(c.id),
                        child: Text(paid ? 'Mark Pending' : 'Mark Paid'),
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 20),
              Text(
                'Auction History',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              if (auctions.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('No auctions recorded for this group yet.'),
                  ),
                )
              else
                ...auctions.map((a) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: scheme.secondaryContainer,
                          child: Text('M${a.monthNumber}'),
                        ),
                        title: Text(a.winnerName, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(
                          'Bid: ${ChitCalculator.formatExactCurrency(a.bidAmount)} • Dividend: ${ChitCalculator.formatExactCurrency(a.dividendPerMember)}/member',
                        ),
                        trailing: Text(
                          ChitCalculator.formatCurrency(a.payoutAmount),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    )),
            ],
          ),
        );
      },
    );
  }
}
