import 'package:material_ui/material_ui.dart';

import '../models/chit_group.dart';
import '../models/contribution.dart';
import '../models/member.dart';
import '../providers/chit_provider.dart';

class RecordPaymentScreen extends StatefulWidget {
  const RecordPaymentScreen({
    super.key,
    required this.provider,
    this.initialGroup,
    this.initialMember,
  });

  final ChitProvider provider;
  final ChitGroup? initialGroup;
  final Member? initialMember;

  @override
  State<RecordPaymentScreen> createState() => _RecordPaymentScreenState();
}

class _RecordPaymentScreenState extends State<RecordPaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  ChitGroup? _selectedGroup;
  Member? _selectedMember;
  late final TextEditingController _monthCtrl;
  late final TextEditingController _amountCtrl;
  PaymentStatus _status = PaymentStatus.paid;

  @override
  void initState() {
    super.initState();
    _selectedGroup = widget.initialGroup ??
        (widget.provider.groups.isNotEmpty ? widget.provider.groups.first : null);
    _selectedMember = widget.initialMember ??
        (widget.provider.members.isNotEmpty
            ? widget.provider.members.first
            : null);
    _monthCtrl = TextEditingController(
      text: '${_selectedGroup?.currentMonth ?? 1}',
    );
    _amountCtrl = TextEditingController(
      text: _selectedGroup != null
          ? _selectedGroup!.monthlyContribution.toStringAsFixed(0)
          : '',
    );
  }

  @override
  void dispose() {
    _monthCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedGroup == null || _selectedMember == null) return;

    final month = int.tryParse(_monthCtrl.text) ?? _selectedGroup!.currentMonth;
    final amount =
        double.tryParse(_amountCtrl.text) ?? _selectedGroup!.monthlyContribution;

    await widget.provider.recordPayment(
      group: _selectedGroup!,
      member: _selectedMember!,
      monthNumber: month,
      amount: amount,
      status: _status,
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Payment recorded for ${_selectedMember!.name} (Month $month).',
        ),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hasData =
        widget.provider.groups.isNotEmpty && widget.provider.members.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Record Payment')),
      body: !hasData
          ? const Center(
              child: Text('Add at least one chit group and member first.'),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      color: scheme.primaryContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: scheme.primary,
                              foregroundColor: scheme.onPrimary,
                              child: const Icon(Icons.payments_rounded),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Log Member Contribution',
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: scheme.onPrimaryContainer,
                                    ),
                                  ),
                                  Text(
                                    'Record a paid, pending, or overdue installment.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: scheme.onPrimaryContainer
                                          .withValues(alpha: 0.85),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            DropdownButtonFormField<ChitGroup>(
                              initialValue: _selectedGroup,
                              decoration: const InputDecoration(
                                labelText: 'Chit Group',
                                prefixIcon: Icon(Icons.groups_outlined),
                                border: OutlineInputBorder(),
                              ),
                              items: widget.provider.groups
                                  .map(
                                    (g) => DropdownMenuItem(
                                      value: g,
                                      child: Text(g.name),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                if (value == null) return;
                                setState(() {
                                  _selectedGroup = value;
                                  _monthCtrl.text = '${value.currentMonth}';
                                  _amountCtrl.text =
                                      value.monthlyContribution.toStringAsFixed(0);
                                });
                              },
                            ),
                            const SizedBox(height: 14),
                            DropdownButtonFormField<Member>(
                              initialValue: _selectedMember,
                              decoration: const InputDecoration(
                                labelText: 'Member',
                                prefixIcon: Icon(Icons.person_outline_rounded),
                                border: OutlineInputBorder(),
                              ),
                              items: widget.provider.members
                                  .map(
                                    (m) => DropdownMenuItem(
                                      value: m,
                                      child: Text(m.name),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) =>
                                  setState(() => _selectedMember = value),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _monthCtrl,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      labelText: 'Month #',
                                      border: OutlineInputBorder(),
                                    ),
                                    validator: (value) {
                                      final m = int.tryParse(value ?? '');
                                      if (m == null || m <= 0) {
                                        return 'Invalid month';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  flex: 2,
                                  child: TextFormField(
                                    controller: _amountCtrl,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      labelText: 'Amount (₹)',
                                      prefixIcon: Icon(Icons.currency_rupee),
                                      border: OutlineInputBorder(),
                                    ),
                                    validator: (value) {
                                      final a = double.tryParse(value ?? '');
                                      if (a == null || a <= 0) {
                                        return 'Enter valid amount';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Payment Status',
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            SegmentedButton<PaymentStatus>(
                              segments: const [
                                ButtonSegment(
                                  value: PaymentStatus.paid,
                                  label: Text('Paid'),
                                ),
                                ButtonSegment(
                                  value: PaymentStatus.pending,
                                  label: Text('Pending'),
                                ),
                                ButtonSegment(
                                  value: PaymentStatus.overdue,
                                  label: Text('Overdue'),
                                ),
                              ],
                              selected: {_status},
                              onSelectionChanged: (selected) =>
                                  setState(() => _status = selected.first),
                            ),
                            const SizedBox(height: 22),
                            FilledButton.icon(
                              onPressed: _submit,
                              icon: const Icon(Icons.check_rounded),
                              label: const Text('Save Payment'),
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
