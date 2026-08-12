import 'package:file_picker/file_picker.dart' as fp;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/services/providers.dart';
import '../../widgets/confirm_dialog.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _backup(BuildContext context, WidgetRef ref) async {
    try {
      final path = await ref.read(databaseHelperProvider).backupDatabase();
      await Share.shareXFiles([XFile(path)],
          text: 'SKU Scanner database backup');
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Backup failed. Please try again.')),
      );
    }
  }

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Restore Backup?',
      message: 'This may replace your current local data.',
      confirmLabel: 'RESTORE',
      destructive: true,
    );
    if (!confirmed) return;

    try {
      final result =
          await fp.FilePicker.platform.pickFiles(type: fp.FileType.any);
      final path = result?.files.single.path;
      if (path == null) return;
      await ref.read(databaseHelperProvider).restoreDatabase(path);
      await ref.read(productsProvider.notifier).refresh();
      await ref.read(sessionsProvider.notifier).refresh();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Database restored successfully.')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Restore failed. Please try again.')),
      );
    }
  }

  Future<void> _deleteAll(BuildContext context, WidgetRef ref) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete All Data?',
      message:
          'All products and sessions will be permanently removed. This cannot be undone.',
      confirmLabel: 'DELETE ALL',
      destructive: true,
    );
    if (!confirmed) return;

    await ref.read(databaseHelperProvider).deleteAllData();
    await ref.read(productsProvider.notifier).refresh();
    await ref.read(sessionsProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: settingsAsync.when(
        data: (settings) => ListView(
          children: [
            const _SectionHeader('Scanner'),
            SwitchListTile(
              title: const Text('Vibration'),
              value: settings.vibrationEnabled,
              onChanged: (v) => ref
                  .read(settingsProvider.notifier)
                  .updateSettings(settings.copyWith(vibrationEnabled: v)),
            ),
            SwitchListTile(
              title: const Text('Scan Sound'),
              value: settings.scanSoundEnabled,
              onChanged: (v) => ref
                  .read(settingsProvider.notifier)
                  .updateSettings(settings.copyWith(scanSoundEnabled: v)),
            ),
            SwitchListTile(
              title: const Text('Flash Default'),
              value: settings.flashDefaultOn,
              onChanged: (v) => ref
                  .read(settingsProvider.notifier)
                  .updateSettings(settings.copyWith(flashDefaultOn: v)),
            ),
            const _SectionHeader('Export'),
            SwitchListTile(
              title: const Text('Include Session'),
              value: settings.includeSessionInExport,
              onChanged: (v) => ref
                  .read(settingsProvider.notifier)
                  .updateSettings(settings.copyWith(includeSessionInExport: v)),
            ),
            SwitchListTile(
              title: const Text('Include Date'),
              value: settings.includeDateInExport,
              onChanged: (v) => ref
                  .read(settingsProvider.notifier)
                  .updateSettings(settings.copyWith(includeDateInExport: v)),
            ),
            SwitchListTile(
              title: const Text('Include Time'),
              value: settings.includeTimeInExport,
              onChanged: (v) => ref
                  .read(settingsProvider.notifier)
                  .updateSettings(settings.copyWith(includeTimeInExport: v)),
            ),
            const _SectionHeader('Data'),
            ListTile(
              leading: const Icon(Icons.backup),
              title: const Text('Backup Database'),
              onTap: () => _backup(context, ref),
            ),
            ListTile(
              leading: const Icon(Icons.restore),
              title: const Text('Restore Database'),
              onTap: () => _restore(context, ref),
            ),
            ListTile(
              leading: const Icon(Icons.delete_forever, color: Colors.red),
              title: const Text('Delete All Data',
                  style: TextStyle(color: Colors.red)),
              onTap: () => _deleteAll(context, ref),
            ),
            const SizedBox(height: 24),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Could not load settings.')),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
            fontSize: 12, fontWeight: FontWeight.w700, color: Colors.grey),
      ),
    );
  }
}
