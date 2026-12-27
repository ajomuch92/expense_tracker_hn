import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:simple_connection_checker/simple_connection_checker.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/expense_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/ai_service.dart';
import '../../widgets/app_toast.dart';
import 'ai_config_screen.dart';

class AiChatScreen extends StatefulWidget {
  final AiConfig config;
  const AiChatScreen({super.key, required this.config});

  /// Entry point: configure first if needed, and only open the chat online.
  static Future<void> open(BuildContext context) async {
    final offline = context.trRead('noConnection');
    final navigator = Navigator.of(context);
    var config = await AiConfig.load();
    if (!config.isConfigured) {
      final saved = await navigator.push<AiConfig>(
        MaterialPageRoute(builder: (_) => AiConfigScreen(config: config)),
      );
      if (saved == null || !saved.isConfigured) return;
      config = saved;
    } else if (!await SimpleConnectionChecker.isConnectedToInternet()) {
      if (context.mounted) AppToast.warning(context, offline);
      return;
    }
    navigator.push(MaterialPageRoute(builder: (_) => AiChatScreen(config: config)));
  }

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  late AiConfig _config = widget.config;
  late final String _system;
  final _messages = <AiMessage>[];
  final _input = TextEditingController();
  bool _waiting = false;

  @override
  void initState() {
    super.initState();
    final expenses = context.read<ExpenseProvider>();
    final settings = context.read<SettingsProvider>();
    _system = buildSystemPrompt(
      spendingContext: buildSpendingContext(
        expenses: expenses.expenses,
        categories: expenses.categories,
        currencyCode: settings.currencyCode,
      ),
      currencyCode: settings.currencyCode,
      languageCode: settings.languageCode,
    );
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _input.text).trim();
    if (text.isEmpty || _waiting) return;
    final offline = context.trRead('noConnection');
    final failed = context.trRead('aiRequestFailed');
    final refused = context.trRead('aiRefused');
    setState(() {
      _messages.add(AiMessage(true, text));
      _input.clear();
      _waiting = true;
    });
    try {
      if (!await SimpleConnectionChecker.isConnectedToInternet()) throw AiException(offline);
      final reply = await sendAiChat(_config, _system, _messages);
      if (mounted) setState(() => _messages.add(AiMessage(false, reply)));
    } catch (e) {
      if (!mounted) return;
      // Undo the turn so the question can be edited and resent.
      setState(() {
        _messages.removeLast();
        _input.text = text;
      });
      AppToast.error(context, e is! AiException ? failed : (e.refused ? refused : e.message));
    } finally {
      if (mounted) setState(() => _waiting = false);
    }
  }

  Future<void> _openConfig() async {
    final saved = await Navigator.push<AiConfig>(
      context,
      MaterialPageRoute(builder: (_) => AiConfigScreen(config: _config)),
    );
    if (saved == null || !mounted) return;
    if (saved.isConfigured) {
      setState(() => _config = saved);
    } else {
      Navigator.pop(context); // configuration removed
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('aiAssistant')),
        actions: [
          IconButton(
            tooltip: context.tr('aiConfigTitle'),
            icon: const Icon(Icons.tune_rounded),
            onPressed: _waiting ? null : _openConfig,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _messages.isEmpty && !_waiting
                  ? _EmptyState(onPick: _send)
                  : ListView.builder(
                      reverse: true,
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      itemCount: _messages.length + (_waiting ? 1 : 0),
                      itemBuilder: (context, i) {
                        if (_waiting && i == 0) return const _Typing();
                        final m = _messages[_messages.length - 1 - (i - (_waiting ? 1 : 0))];
                        return _Bubble(message: m);
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 8, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      minLines: 1,
                      maxLines: 4,
                      maxLength: kAiMaxInputChars,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(hintText: context.tr('aiInputHint'), counterText: ''),
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton.filled(
                    tooltip: context.tr('aiSend'),
                    onPressed: _waiting ? null : _send,
                    style: IconButton.styleFrom(
                      backgroundColor: theme.colorScheme.onSurface,
                      foregroundColor: theme.colorScheme.surface,
                    ),
                    icon: const Icon(Icons.arrow_upward_rounded),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final void Function(String) onPick;
  const _EmptyState({required this.onPick});

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 32, 16, 16),
      children: [
        Text(context.tr('aiEmptyTitle'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Text(context.tr('aiEmptyBody'), style: TextStyle(color: muted)),
        const SizedBox(height: 20),
        for (final key in const ['aiSuggestion1', 'aiSuggestion2', 'aiSuggestion3'])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                title: Text(context.tr(key), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                trailing: const Icon(Icons.north_east_rounded, size: 18),
                onTap: () => onPick(context.trRead(key)),
              ),
            ),
          ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  final AiMessage message;
  const _Bubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mine = message.fromUser;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.82),
        decoration: BoxDecoration(
          color: mine ? theme.colorScheme.onSurface : theme.cardColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: SelectableText(
          message.text,
          style: TextStyle(
            fontSize: 14,
            height: 1.4,
            color: mine ? theme.colorScheme.surface : theme.colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

class _Typing extends StatelessWidget {
  const _Typing();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(16)),
        child: Semantics(
          label: context.tr('aiThinking'),
          child: const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
        ),
      ),
    );
  }
}
