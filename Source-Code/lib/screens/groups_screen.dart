import 'package:material_ui/material_ui.dart';

import '../models/chit_group.dart';
import '../providers/chit_provider.dart';
import '../services/chit_calculator.dart';
import 'group_detail_screen.dart';

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key, required this.provider});

  final ChitProvider provider;

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final filtered = widget.provider.groups
        .where((g) => g.name.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Chit Groups')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddGroupDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('New Group'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: SearchBar(
              hintText: 'Search chit groups...',
              leading: const Icon(Icons.search),
              elevation: const WidgetStatePropertyAll(0),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('No chit groups found.'))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final group = filtered[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => GroupDetailScreen(
                                groupId: group.id,
                                provider: widget.provider,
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
                                    Expanded(
                                      child: Text(
                                        group.name,
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(fontWeight: FontWeight.w700),
                                      ),
                                    ),
                                    Chip(
                                      label: Text(
                                        group.status == ChitStatus.completed
                                            ? 'Completed'
                                            : 'Active',
                                      ),
                                      visualDensity: VisualDensity.compact,
                                      backgroundColor:
                                          group.status == ChitStatus.completed
                                              ? scheme.surfaceContainerHighest
                                              : scheme.primaryContainer,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Pool: ${ChitCalculator.formatExactCurrency(group.totalAmount)}  •  ${group.memberCount} members',
                                  style: theme.textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Monthly: ${ChitCalculator.formatExactCurrency(group.monthlyContribution)}  •  Commission: ${group.commissionPercent.toStringAsFixed(0)}%',
                                  style: theme.textTheme.bodySmall,
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: LinearProgressIndicator(
                                        value: group.progress,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      'Month ${group.currentMonth}/${group.durationMonths}',
                                      style: theme.textTheme.labelMedium,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddGroupDialog(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final amountCtrl = TextEditingController(text: '100000');
    final membersCtrl = TextEditingController(text: '20');
    final durationCtrl = TextEditingController(text: '20');
    final commCtrl = TextEditingController(text: '5');

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create Chit Group'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Group Name'),
              ),
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Total Pool Amount (₹)'),
              ),
              TextField(
                controller: membersCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Member Count'),
              ),
              TextField(
                controller: durationCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Duration (Months)'),
              ),
              TextField(
                controller: commCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Foreman Commission (%)'),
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
              final name = nameCtrl.text.trim();
              final amount = double.tryParse(amountCtrl.text) ?? 0;
              final count = int.tryParse(membersCtrl.text) ?? 0;
              final duration = int.tryParse(durationCtrl.text) ?? 0;
              final comm = double.tryParse(commCtrl.text) ?? 5;
              if (name.isEmpty || amount <= 0 || count <= 0 || duration <= 0) {
                return;
              }
              await widget.provider.addGroup(
                name: name,
                totalAmount: amount,
                memberCount: count,
                durationMonths: duration,
                commissionPercent: comm,
              );
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}
