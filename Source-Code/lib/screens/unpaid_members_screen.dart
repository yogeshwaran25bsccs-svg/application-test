import 'package:material_ui/material_ui.dart';

import '../models/contribution.dart';
import '../providers/chit_provider.dart';
import '../services/chit_calculator.dart';
import 'member_profile_screen.dart';

class UnpaidMembersScreen extends StatefulWidget {
  const UnpaidMembersScreen({
    super.key,
    required this.provider,
    this.initialFilter,
  });

  final ChitProvider provider;
  final PaymentStatus? initialFilter;

  @override
  State<UnpaidMembersScreen> createState() => _UnpaidMembersScreenState();
}

class _UnpaidMembersScreenState extends State<UnpaidMembersScreen> {
  PaymentStatus? _filter;

  @override
  void initState() {
    super.initState();
    _filter = widget.initialFilter;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AnimatedBuilder(
      animation: widget.provider,
      builder: (context, _) {
        final unpaidAll = widget.provider.contributions
            .where((c) => c.status != PaymentStatus.paid)
            .toList();
        final filtered = _filter == null
            ? unpaidAll
            : unpaidAll.where((c) => c.status == _filter).toList();
        final totalUnpaid =
            filtered.fold(0.0, (sum, c) => sum + c.amount);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Unpaid Contributions'),
            actions: [
              if (filtered.isNotEmpty)
                TextButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Payment reminders sent to ${filtered.length} member(s).',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.notifications_active_outlined, size: 18),
                  label: const Text('Remind All'),
                ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              // Summary card
              Card(
                color: scheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: scheme.error,
                        foregroundColor: scheme.onError,
                        child: const Icon(Icons.priority_high_rounded),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ChitCalculator.formatExactCurrency(totalUnpaid),
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: scheme.onErrorContainer,
                              ),
                            ),
                            Text(
                              '${filtered.length} unpaid contribution(s)',
                              style: TextStyle(
                                color: scheme.onErrorContainer
                                    .withValues(alpha: 0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Filter chips
              Wrap(
                spacing: 8,
                children: [
                  FilterChip(
                    label: Text('All (${unpaidAll.length})'),
                    selected: _filter == null,
                    onSelected: (_) => setState(() => _filter = null),
                  ),
                  FilterChip(
                    label: const Text('Overdue'),
                    selected: _filter == PaymentStatus.overdue,
                    onSelected: (_) =>
                        setState(() => _filter = PaymentStatus.overdue),
                  ),
                  FilterChip(
                    label: const Text('Pending'),
                    selected: _filter == PaymentStatus.pending,
                    onSelected: (_) =>
                        setState(() => _filter = PaymentStatus.pending),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              if (filtered.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                      child: Text('All members have paid their contributions!'),
                    ),
                  ),
                )
              else
                ...filtered.map((c) {
                  final isOverdue = c.status == PaymentStatus.overdue;
                  final statusColor =
                      isOverdue ? scheme.error : const Color(0xFFEA580C);
                  final groupIdx = widget.provider.groups
                      .indexWhere((g) => g.id == c.chitGroupId);
                  final groupName = groupIdx != -1
                      ? widget.provider.groups[groupIdx].name
                      : 'Chit Group';

                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: statusColor.withValues(alpha: 0.14),
                        foregroundColor: statusColor,
                        child: Icon(
                          isOverdue
                              ? Icons.warning_amber_rounded
                              : Icons.schedule_rounded,
                        ),
                      ),
                      title: Text(
                        c.memberName,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        '$groupName • Month ${c.monthNumber} • ${isOverdue ? "Overdue" : "Pending"}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Send payment reminder',
                            icon: const Icon(Icons.notifications_active_outlined),
                            color: statusColor,
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Reminder sent to ${c.memberName} for ${ChitCalculator.formatExactCurrency(c.amount)} (Month ${c.monthNumber}).',
                                  ),
                                ),
                              );
                            },
                          ),
                          FilledButton.tonal(
                            onPressed: () =>
                                widget.provider.toggleContributionStatus(c.id),
                            child: Text(
                              'Pay ${ChitCalculator.formatCurrency(c.amount)}',
                            ),
                          ),
                        ],
                      ),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => MemberProfileScreen(
                            memberId: c.memberId,
                            provider: widget.provider,
                          ),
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
