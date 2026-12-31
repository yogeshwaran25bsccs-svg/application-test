import 'package:material_ui/material_ui.dart';

import '../models/chit_group.dart';
import '../models/member.dart';
import '../providers/chit_provider.dart';
import '../services/chit_calculator.dart';
import 'payout_history_screen.dart';

class AuctionsScreen extends StatelessWidget {
  const AuctionsScreen({super.key, required this.provider});

  final ChitProvider provider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final auctions = provider.auctions;
    final winnerIds = auctions.map((a) => a.winnerMemberId).toSet();
    final pendingMembers =
        provider.members.where((m) => !winnerIds.contains(m.id)).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Auctions & Payout Turns'),
        actions: [
          IconButton(
            tooltip: 'Payout History',
            icon: const Icon(Icons.history_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => PayoutHistoryScreen(provider: provider),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showRecordAuctionDialog(context),
        icon: const Icon(Icons.gavel),
        label: const Text('Record Auction'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          // Payout turn summary
          Row(
            children: [
              Expanded(
                child: Card(
                  color: scheme.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${winnerIds.length}',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                        Text(
                          'Payouts Completed',
                          style: TextStyle(
                            fontSize: 12,
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${pendingMembers.length}',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Waiting for Turn',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          Text(
            'Upcoming Payout Turns',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          if (pendingMembers.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Every member has received their payout turn.'),
              ),
            )
          else
            Card(
              child: Column(
                children: pendingMembers.asMap().entries.map((entry) {
                  final turn = entry.key + 1;
                  final m = entry.value;
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: scheme.secondaryContainer,
                      foregroundColor: scheme.onSecondaryContainer,
                      child: Text(
                        '#$turn',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(m.phone),
                    trailing: const Chip(
                      label: Text('Eligible'),
                      visualDensity: VisualDensity.compact,
                    ),
                  );
                }).toList(),
              ),
            ),
          const SizedBox(height: 20),

          Text(
            'Completed Auctions',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          if (auctions.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text('No auctions recorded yet.'),
              ),
            )
          else
            ...auctions.map((a) => Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              a.chitGroupName,
                              style: theme.textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            Chip(
                              label: Text('Month ${a.monthNumber}'),
                              visualDensity: VisualDensity.compact,
                              backgroundColor: scheme.secondaryContainer,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text('Winner: ${a.winnerName}'),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _MiniStat(
                              label: 'Bid Amount',
                              value: ChitCalculator.formatCurrency(a.bidAmount),
                            ),
                            _MiniStat(
                              label: 'Dividend / Member',
                              value: ChitCalculator.formatCurrency(a.dividendPerMember),
                            ),
                            _MiniStat(
                              label: 'Payout',
                              value: ChitCalculator.formatCurrency(a.payoutAmount),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )),
        ],
      ),
    );
  }

  Future<void> _showRecordAuctionDialog(BuildContext context) async {
    if (provider.groups.isEmpty || provider.members.isEmpty) return;
    ChitGroup selectedGroup = provider.groups.first;
    Member selectedMember = provider.members.first;
    final bidCtrl = TextEditingController(text: '10000');

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          final bid = double.tryParse(bidCtrl.text) ?? 0;
          final comm = ChitCalculator.calculateCommission(
            totalAmount: selectedGroup.totalAmount,
            commissionPercent: selectedGroup.commissionPercent,
          );
          final div = ChitCalculator.calculateDividendPerMember(
            bidAmount: bid,
            commission: comm,
            memberCount: selectedGroup.memberCount,
          );
          final payout = ChitCalculator.calculateWinnerPayout(
            totalAmount: selectedGroup.totalAmount,
            bidAmount: bid,
          );

          return AlertDialog(
            title: const Text('Record Auction'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<ChitGroup>(
                    initialValue: selectedGroup,
                    decoration: const InputDecoration(labelText: 'Chit Group'),
                    items: provider.groups
                        .map((g) => DropdownMenuItem(value: g, child: Text(g.name)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => selectedGroup = v);
                    },
                  ),
                  DropdownButtonFormField<Member>(
                    initialValue: selectedMember,
                    decoration: const InputDecoration(labelText: 'Winner'),
                    items: provider.members
                        .map((m) => DropdownMenuItem(value: m, child: Text(m.name)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => selectedMember = v);
                    },
                  ),
                  TextField(
                    controller: bidCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Bid Amount (₹)'),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Commission: ${ChitCalculator.formatExactCurrency(comm)}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  Text(
                    'Dividend/Member: ${ChitCalculator.formatExactCurrency(div)}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  Text(
                    'Winner Payout: ${ChitCalculator.formatExactCurrency(payout)}',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () async {
                  if (bid <= 0) return;
                  await provider.recordAuction(
                    group: selectedGroup,
                    winner: selectedMember,
                    bidAmount: bid,
                  );
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                child: const Text('Save Auction'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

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
