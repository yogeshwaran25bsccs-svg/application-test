import 'package:material_ui/material_ui.dart';

import '../models/contribution.dart';
import '../providers/chit_provider.dart';
import '../services/chit_calculator.dart';
import '../widgets/create_chit_group_dialog.dart';
import 'backup_screen.dart';
import 'group_detail_screen.dart';
import 'notifications_screen.dart';
import 'record_payment_screen.dart';
import 'reports_screen.dart';
import 'unpaid_members_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.provider,
    required this.onNavigate,
    required this.onToggleTheme,
  });

  final ChitProvider provider;
  final ValueChanged<int> onNavigate;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final pendingPayments = provider.contributions
        .where((c) => c.status != PaymentStatus.paid)
        .take(4)
        .toList();
    final paidCount = provider.contributions
        .where((c) => c.status == PaymentStatus.paid)
        .length;
    final pendingCount = provider.contributions
        .where((c) => c.status == PaymentStatus.pending)
        .length;
    final overdueCount = provider.overdueCount;
    final totalDueCycle = provider.collectedThisMonth + provider.pendingDues;
    final collectionRatio =
        totalDueCycle > 0 ? provider.collectedThisMonth / totalDueCycle : 0.0;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showCreateChitGroupDialog(context, provider),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Chit'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
          children: [
            // Modern header
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.account_balance_wallet_rounded,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Chit Track',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                      Text(
                        'Manage pools, members & auctions',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'Database & Backup',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => BackupScreen(provider: provider),
                    ),
                  ),
                  icon: const Icon(Icons.backup_outlined, size: 20),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: 'Reports',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ReportsScreen(provider: provider),
                    ),
                  ),
                  icon: const Icon(Icons.bar_chart_rounded, size: 20),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: 'Notifications',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => NotificationsScreen(provider: provider),
                    ),
                  ),
                  icon: Badge.count(
                    count: pendingCount + overdueCount,
                    isLabelVisible: (pendingCount + overdueCount) > 0,
                    child: const Icon(Icons.notifications_outlined, size: 20),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: 'Toggle theme',
                  onPressed: onToggleTheme,
                  icon: Icon(
                    isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                    size: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Gradient hero balance card
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [const Color(0xFF0F766E), const Color(0xFF115E59)]
                      : [const Color(0xFF0D9488), const Color(0xFF0F766E)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0D9488).withValues(alpha: 0.28),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Pool Value',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          '${(collectionRatio * 100).round()}% collected',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    ChitCalculator.formatExactCurrency(provider.totalPoolValue),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.8,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _GlassStatPill(
                          label: 'Groups',
                          value: '${provider.activeGroupCount}',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _GlassStatPill(
                          label: 'Members',
                          value: '${provider.members.length}',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _GlassStatPill(
                          label: 'Overdue',
                          value: '${provider.overdueCount}',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Metric tiles
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    icon: Icons.south_west_rounded,
                    tint: const Color(0xFF16A34A),
                    label: 'Collected',
                    value: ChitCalculator.formatCurrency(provider.collectedThisMonth),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricTile(
                    icon: Icons.schedule_rounded,
                    tint: const Color(0xFFEA580C),
                    label: 'Pending Dues',
                    value: ChitCalculator.formatCurrency(provider.pendingDues),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Paid / Pending / Overdue status breakdown
            Row(
              children: [
                Expanded(
                  child: _StatusBadgeTile(
                    label: 'Paid',
                    count: paidCount,
                    color: const Color(0xFF16A34A),
                    icon: Icons.check_circle_rounded,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => UnpaidMembersScreen(
                          provider: provider,
                          initialFilter: PaymentStatus.pending,
                        ),
                      ),
                    ),
                    child: _StatusBadgeTile(
                      label: 'Pending',
                      count: pendingCount,
                      color: const Color(0xFFEA580C),
                      icon: Icons.schedule_rounded,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => UnpaidMembersScreen(
                          provider: provider,
                          initialFilter: PaymentStatus.overdue,
                        ),
                      ),
                    ),
                    child: _StatusBadgeTile(
                      label: 'Overdue',
                      count: overdueCount,
                      color: scheme.error,
                      icon: Icons.warning_amber_rounded,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Quick Actions
            Text(
              'Quick Actions',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _QuickActionTile(
                    icon: Icons.groups_rounded,
                    label: 'Groups',
                    color: scheme.primary,
                    onTap: () => onNavigate(1),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickActionTile(
                    icon: Icons.people_rounded,
                    label: 'Members',
                    color: const Color(0xFF2563EB),
                    onTap: () => onNavigate(2),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickActionTile(
                    icon: Icons.gavel_rounded,
                    label: 'Auctions',
                    color: const Color(0xFFD97706),
                    onTap: () => onNavigate(3),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Active Groups
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Active Groups',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                TextButton(
                  onPressed: () => onNavigate(1),
                  child: const Text('View all'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ...provider.groups.take(3).map((group) {
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => GroupDetailScreen(
                        groupId: group.id,
                        provider: provider,
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: scheme.primaryContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(Icons.savings_rounded, color: scheme.onPrimaryContainer),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    group.name,
                                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${ChitCalculator.formatCurrency(group.monthlyContribution)}/mo • Month ${group.currentMonth}/${group.durationMonths}',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              ChitCalculator.formatCurrency(group.totalAmount),
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: scheme.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: group.progress,
                            minHeight: 7,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 18),

            // Pending Collections
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Pending Collections',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                TextButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => RecordPaymentScreen(provider: provider),
                    ),
                  ),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Record'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (pendingPayments.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(22),
                  child: Center(child: Text('All dues are settled for this month!')),
                ),
              )
            else
              ...pendingPayments.map((c) {
                final isOverdue = c.status == PaymentStatus.overdue;
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    leading: CircleAvatar(
                      backgroundColor: isOverdue
                          ? scheme.errorContainer
                          : scheme.secondaryContainer,
                      foregroundColor: isOverdue
                          ? scheme.onErrorContainer
                          : scheme.onSecondaryContainer,
                      child: Icon(
                        isOverdue ? Icons.priority_high_rounded : Icons.schedule_rounded,
                        size: 20,
                      ),
                    ),
                    title: Text(c.memberName, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(
                      'Month ${c.monthNumber} • ${isOverdue ? "Overdue" : "Pending"}',
                    ),
                    trailing: FilledButton.tonal(
                      onPressed: () => provider.toggleContributionStatus(c.id),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      ),
                      child: Text(ChitCalculator.formatCurrency(c.amount)),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

class _GlassStatPill extends StatelessWidget {
  const _GlassStatPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.tint,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color tint;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: tint.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: tint, size: 18),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 2),
            Text(label, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _StatusBadgeTile extends StatelessWidget {
  const _StatusBadgeTile({
    required this.label,
    required this.count,
    required this.color,
    required this.icon,
  });

  final String label;
  final int count;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 6),
          Text(
            '$count $label',
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
