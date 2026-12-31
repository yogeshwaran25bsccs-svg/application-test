import 'package:material_ui/material_ui.dart';

import '../models/contribution.dart';
import '../providers/chit_provider.dart';
import '../services/chit_calculator.dart';

class MemberProfileScreen extends StatelessWidget {
  const MemberProfileScreen({
    super.key,
    required this.memberId,
    required this.provider,
  });

  final String memberId;
  final ChitProvider provider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AnimatedBuilder(
      animation: provider,
      builder: (context, _) {
        final idx = provider.members.indexWhere((m) => m.id == memberId);
        if (idx == -1) {
          return Scaffold(
            appBar: AppBar(title: const Text('Member Profile')),
            body: const Center(child: Text('Member not found.')),
          );
        }

        final member = provider.members[idx];
        final payments = provider.contributions
            .where((c) => c.memberId == member.id)
            .toList();
        final wonAuctions = provider.auctions
            .where((a) => a.winnerMemberId == member.id)
            .toList();

        final totalPaid = payments
            .where((c) => c.status == PaymentStatus.paid)
            .fold(0.0, (sum, c) => sum + c.amount);
        final totalPending = payments
            .where((c) => c.status != PaymentStatus.paid)
            .fold(0.0, (sum, c) => sum + c.amount);

        final joinedText =
            '${member.joinedDate.day}/${member.joinedDate.month}/${member.joinedDate.year}';

        return Scaffold(
          appBar: AppBar(title: const Text('Member Profile')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              // Profile header card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 36,
                        backgroundColor: scheme.primaryContainer,
                        foregroundColor: scheme.onPrimaryContainer,
                        child: Text(
                          member.initials,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        member.name,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(member.phone, style: theme.textTheme.bodyMedium),
                      if (member.email.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          member.email,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Chip(
                        avatar: const Icon(Icons.calendar_today_outlined, size: 16),
                        label: Text('Joined $joinedText'),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Summary row
              Row(
                children: [
                  Expanded(
                    child: _ProfileStatCard(
                      label: 'Paid',
                      value: ChitCalculator.formatCurrency(totalPaid),
                      color: const Color(0xFF16A34A),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ProfileStatCard(
                      label: 'Pending',
                      value: ChitCalculator.formatCurrency(totalPending),
                      color: const Color(0xFFEA580C),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ProfileStatCard(
                      label: 'Auctions Won',
                      value: '${wonAuctions.length}',
                      color: scheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Monthly contribution details
              Text(
                'Monthly Contribution Details',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              if (payments.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('No monthly contribution records yet for this member.'),
                  ),
                )
              else
                ...payments.map((c) {
                  final isPaid = c.status == PaymentStatus.paid;
                  final isOverdue = c.status == PaymentStatus.overdue;
                  final groupIdx = provider.groups
                      .indexWhere((g) => g.id == c.chitGroupId);
                  final groupName = groupIdx != -1
                      ? provider.groups[groupIdx].name
                      : 'Chit Group';
                  final dueText =
                      '${c.dueDate.day}/${c.dueDate.month}/${c.dueDate.year}';
                  final paidText = c.paidDate != null
                      ? '${c.paidDate!.day}/${c.paidDate!.month}/${c.paidDate!.year}'
                      : null;
                  final statusColor = isPaid
                      ? const Color(0xFF16A34A)
                      : (isOverdue
                          ? scheme.error
                          : const Color(0xFFEA580C));

                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                isPaid
                                    ? Icons.check_circle_rounded
                                    : (isOverdue
                                        ? Icons.warning_amber_rounded
                                        : Icons.schedule_rounded),
                                color: statusColor,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Month ${c.monthNumber} • $groupName',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      paidText != null
                                          ? 'Due: $dueText • Paid: $paidText'
                                          : 'Due: $dueText',
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                ChitCalculator.formatExactCurrency(c.amount),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text(
                                  c.status.name.toUpperCase(),
                                  style: TextStyle(
                                    color: statusColor,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () =>
                                    provider.toggleContributionStatus(c.id),
                                child: Text(
                                  isPaid ? 'Mark Pending' : 'Mark Paid',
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

              // Auctions won
              Text(
                'Auctions Won',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              if (wonAuctions.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('No auctions won yet.'),
                  ),
                )
              else
                ...wonAuctions.map((a) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: scheme.secondaryContainer,
                          child: Text('M${a.monthNumber}'),
                        ),
                        title: Text(
                          a.chitGroupName,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          'Bid: ${ChitCalculator.formatExactCurrency(a.bidAmount)}',
                        ),
                        trailing: Text(
                          ChitCalculator.formatCurrency(a.payoutAmount),
                          style: const TextStyle(fontWeight: FontWeight.w800),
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

class _ProfileStatCard extends StatelessWidget {
  const _ProfileStatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
