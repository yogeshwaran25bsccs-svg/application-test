import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/chit_provider.dart';

class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key, required this.provider});

  final ChitProvider provider;

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  DateTime? _lastBackup;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _refreshMeta();
  }

  Future<void> _refreshMeta() async {
    final t = await widget.provider.getLastBackupTime();
    if (mounted) setState(() => _lastBackup = t);
  }

  Future<void> _createAndCopyBackup() async {
    setState(() => _busy = true);
    try {
      final json = await widget.provider.createBackup();
      await Clipboard.setData(ClipboardData(text: json));
      await _refreshMeta();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Backup saved locally and copied to clipboard (JSON).'),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restoreFromSavedBackup() async {
    final saved = await widget.provider.getSavedBackupJson();
    if (!mounted) return;
    if (saved == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No local backup snapshot found yet.')),
      );
      return;
    }
    await widget.provider.restoreFromJson(saved);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Database restored from latest backup.')),
    );
  }

  Future<void> _showImportDialog() async {
    final ctrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restore from JSON'),
        content: TextField(
          controller: ctrl,
          maxLines: 6,
          decoration: const InputDecoration(
            hintText: 'Paste exported Chit Track JSON backup here...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final raw = ctrl.text.trim();
              if (raw.isEmpty) return;
              try {
                await widget.provider.restoreFromJson(raw);
                if (ctx.mounted) Navigator.of(ctx).pop();
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Backup restored successfully.'),
                  ),
                );
              } catch (_) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Invalid backup JSON format.'),
                  ),
                );
              }
            },
            child: const Text('Restore'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final lastBackupText = _lastBackup == null
        ? 'No backup created yet'
        : '${_lastBackup!.day}/${_lastBackup!.month}/${_lastBackup!.year} '
            '${_lastBackup!.hour.toString().padLeft(2, '0')}:'
            '${_lastBackup!.minute.toString().padLeft(2, '0')}';

    return Scaffold(
      appBar: AppBar(title: const Text('Database & Backup')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Card(
            color: scheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.storage_rounded,
                        color: scheme.onPrimaryContainer,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Local Database Active',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'All chit groups, members, contributions, and auctions are automatically saved offline.',
                    style: TextStyle(
                      color: scheme.onPrimaryContainer.withValues(alpha: 0.85),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Last backup: $lastBackupText',
                    style: TextStyle(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Record counts
          AnimatedBuilder(
            animation: widget.provider,
            builder: (context, _) => Row(
              children: [
                Expanded(
                  child: _CountTile(
                    label: 'Groups',
                    count: widget.provider.groups.length,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _CountTile(
                    label: 'Members',
                    count: widget.provider.members.length,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _CountTile(
                    label: 'Payments',
                    count: widget.provider.contributions.length,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _CountTile(
                    label: 'Auctions',
                    count: widget.provider.auctions.length,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          Text(
            'Backup Actions',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),

          Card(
            child: ListTile(
              leading: const Icon(Icons.backup_rounded),
              title: const Text(
                'Create & Export Backup',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text(
                'Saves a local snapshot and copies JSON to clipboard.',
              ),
              trailing: _busy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.chevron_right_rounded),
              onTap: _busy ? null : _createAndCopyBackup,
            ),
          ),
          const SizedBox(height: 8),

          Card(
            child: ListTile(
              leading: const Icon(Icons.restore_rounded),
              title: const Text(
                'Restore Latest Local Backup',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text('Rollback to your last saved snapshot.'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: _restoreFromSavedBackup,
            ),
          ),
          const SizedBox(height: 8),

          Card(
            child: ListTile(
              leading: const Icon(Icons.upload_file_rounded),
              title: const Text(
                'Import Backup JSON',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text('Paste a previously exported JSON backup.'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: _showImportDialog,
            ),
          ),
          const SizedBox(height: 8),

          Card(
            child: ListTile(
              leading: Icon(Icons.restart_alt_rounded, color: scheme.error),
              title: Text(
                'Reset Demo Data',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: scheme.error,
                ),
              ),
              subtitle: const Text('Restore default sample chit groups.'),
              onTap: () async {
                final messenger = ScaffoldMessenger.of(context);
                await widget.provider.resetToDemoData();
                if (!mounted) return;
                messenger.showSnackBar(
                  const SnackBar(content: Text('Demo data restored.')),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CountTile extends StatelessWidget {
  const _CountTile({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        child: Column(
          children: [
            Text(
              '$count',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
