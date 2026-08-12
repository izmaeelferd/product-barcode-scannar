import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/providers.dart';
import '../../core/utils/date_utils.dart';
import '../../widgets/confirm_dialog.dart';
import '../products/products_screen.dart';

class SessionsScreen extends ConsumerWidget {
  const SessionsScreen({super.key});

  Future<void> _createSession(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Session'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'e.g. August Stock'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCEL')),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('CREATE'),
          ),
        ],
      ),
    );
    if (name != null && name.trim().isNotEmpty) {
      await ref.read(sessionsProvider.notifier).createSession(name.trim());
      ref.read(currentSessionProvider.notifier).state = name.trim();
    }
  }

  Future<void> _renameSession(
      BuildContext context, WidgetRef ref, String oldName) async {
    final controller = TextEditingController(text: oldName);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename Session'),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCEL')),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('SAVE'),
          ),
        ],
      ),
    );
    if (name != null && name.trim().isNotEmpty && name.trim() != oldName) {
      await ref
          .read(sessionsProvider.notifier)
          .renameSession(oldName, name.trim());
    }
  }

  Future<void> _deleteSession(
      BuildContext context, WidgetRef ref, String name) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete Session?',
      message:
          'This will remove the session. Products already saved will keep their session name.',
      confirmLabel: 'DELETE',
      destructive: true,
    );
    if (confirmed) {
      await ref.read(sessionsProvider.notifier).deleteSession(name);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionsAsync = ref.watch(sessionsProvider);
    final currentSession = ref.watch(currentSessionProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sessions'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _createSession(context, ref),
          ),
        ],
      ),
      body: sessionsAsync.when(
        data: (sessions) {
          if (sessions.isEmpty) {
            return const Center(
                child: Text('No sessions yet. Tap + to create one.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: sessions.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final session = sessions[index];
              final isCurrent = session.name == currentSession;
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  title: Text(session.name,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(AppDateUtils.friendlyDate(session.createdAt)),
                  leading: isCurrent
                      ? const Icon(Icons.radio_button_checked,
                          color: Colors.blue)
                      : const Icon(Icons.radio_button_off, color: Colors.grey),
                  onTap: () => ref.read(currentSessionProvider.notifier).state =
                      session.name,
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'view') {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => const ProductsScreen()),
                        );
                      } else if (value == 'rename') {
                        _renameSession(context, ref, session.name);
                      } else if (value == 'delete') {
                        _deleteSession(context, ref, session.name);
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: 'view', child: Text('View Session')),
                      PopupMenuItem(
                          value: 'rename', child: Text('Rename Session')),
                      PopupMenuItem(
                          value: 'delete', child: Text('Delete Session')),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Could not load sessions.')),
      ),
    );
  }
}
