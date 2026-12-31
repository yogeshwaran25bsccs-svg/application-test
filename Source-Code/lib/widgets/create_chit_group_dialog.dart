import 'package:material_ui/material_ui.dart';

import '../models/chit_group.dart';
import '../providers/chit_provider.dart';

Future<void> showCreateChitGroupDialog(
  BuildContext context,
  ChitProvider provider, {
  ChitGroup? existing,
}) async {
  final isEdit = existing != null;
  final nameCtrl = TextEditingController(text: existing?.name ?? '');
  final amountCtrl = TextEditingController(
    text: existing != null ? existing.totalAmount.toStringAsFixed(0) : '100000',
  );
  final membersCtrl = TextEditingController(
    text: existing != null ? '${existing.memberCount}' : '20',
  );
  final durationCtrl = TextEditingController(
    text: existing != null ? '${existing.durationMonths}' : '20',
  );
  final commCtrl = TextEditingController(
    text: existing != null ? existing.commissionPercent.toStringAsFixed(0) : '5',
  );

  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(isEdit ? 'Edit Chit Track' : 'Create New Chit Track'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Chit Group Name',
                hintText: 'e.g. Monthly Savings 1L',
              ),
            ),
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Total Pool Amount (₹)',
              ),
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
              decoration: const InputDecoration(
                labelText: 'Foreman Commission (%)',
              ),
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
            if (isEdit) {
              await provider.updateGroup(
                groupId: existing.id,
                name: name,
                totalAmount: amount,
                memberCount: count,
                durationMonths: duration,
                commissionPercent: comm,
              );
            } else {
              await provider.addGroup(
                name: name,
                totalAmount: amount,
                memberCount: count,
                durationMonths: duration,
                commissionPercent: comm,
              );
            }
            if (ctx.mounted) Navigator.of(ctx).pop();
          },
          child: Text(isEdit ? 'Save Changes' : 'Create'),
        ),
      ],
    ),
  );
}
