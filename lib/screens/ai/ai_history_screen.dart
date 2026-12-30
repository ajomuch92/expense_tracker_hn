import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../db/db_helper.dart';
import '../../l10n/app_localizations.dart';
import '../../models/ai_conversation.dart';
import '../../providers/settings_provider.dart';
import '../../utils/formatters.dart';
import '../../widgets/app_toast.dart';

/// Saved conversations, newest first. Pops with the id of the one to open.
class AiHistoryScreen extends StatefulWidget {
  const AiHistoryScreen({super.key});

  @override
  State<AiHistoryScreen> createState() => _AiHistoryScreenState();
}

class _AiHistoryScreenState extends State<AiHistoryScreen> {
  late Future<List<AiConversation>> _items = DbHelper.instance.getConversations();

  Future<void> _delete(AiConversation c) async {
    final failed = context.trRead('unexpectedError');
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.tr('confirmDeleteChat')),
        content: Text(c.title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(dialogContext.tr('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: Theme.of(dialogContext).colorScheme.error),
            child: Text(dialogContext.tr('delete')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await DbHelper.instance.deleteConversation(c.id);
    } catch (_) {
      if (mounted) AppToast.error(context, failed);
      return;
    }
    if (mounted) setState(() => _items = DbHelper.instance.getConversations());
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<SettingsProvider>().languageCode;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('aiHistory'))),
      body: FutureBuilder(
        future: _items,
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text(context.tr('unexpectedError')));
          final items = snapshot.data;
          if (items == null) return const Center(child: CircularProgressIndicator());
          if (items.isEmpty) return Center(child: Text(context.tr('aiNoHistory')));
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final c = items[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  title: Text(
                    c.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(Formatters.shortDate(c.updatedAt, languageCode: lang)),
                  trailing: IconButton(
                    tooltip: context.tr('delete'),
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: () => _delete(c),
                  ),
                  onTap: () => Navigator.pop(context, c.id),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
