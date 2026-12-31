import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:simple_connection_checker/simple_connection_checker.dart';

import '../../db/db_helper.dart';
import '../../l10n/app_localizations.dart';
import '../../models/ai_conversation.dart';
import '../../models/category.dart';
import '../../models/expense.dart';
import '../../providers/expense_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/ai_service.dart';
import '../../utils/date_filter.dart';
import '../../utils/formatters.dart';
import '../../widgets/app_toast.dart';
import 'ai_config_screen.dart';
import 'ai_history_screen.dart';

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
  String _id = DbHelper.newId();
  DateRange _range = _defaultRange();
  var _messages = <AiMessage>[];
  Uint8List? _photo;
  final _input = TextEditingController();
  bool _waiting = false;

  /// The reply so far, while it is still arriving.
  String _partial = '';

  /// This month and the five before it.
  static DateRange _defaultRange() {
    final now = DateTime.now();
    return DateRange(DateTime(now.year, now.month - 5), DateTime(now.year, now.month, now.day));
  }

  /// Rebuilt every turn: the range, or the data itself, may have changed.
  String _buildSystem() {
    final data = context.read<ExpenseProvider>();
    final settings = context.read<SettingsProvider>();
    return buildSystemPrompt(
      spendingContext: buildSpendingContext(
        expenses: data.expenses,
        categories: data.categories,
        currencyCode: settings.currencyCode,
        range: _range,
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
    final photo = _photo;
    final typed = (preset ?? _input.text).trim();
    if ((typed.isEmpty && photo == null) || _waiting) return;
    final text = typed.isEmpty ? context.trRead('aiPhotoPrompt') : typed;
    final offline = context.trRead('noConnection');
    final failed = context.trRead('aiRequestFailed');
    final refused = context.trRead('aiRefused');
    final system = _buildSystem();
    setState(() {
      _messages.add(AiMessage(true, text, image: photo));
      _input.clear();
      _photo = null;
      _partial = '';
      _waiting = true;
    });
    try {
      if (!await SimpleConnectionChecker.isConnectedToInternet()) throw AiException(offline);
      _messages.add(await sendAiChat(
        _config,
        system,
        _messages,
        onText: (text) {
          if (mounted) setState(() => _partial = text);
        },
      ));
    } catch (e) {
      if (!mounted) return;
      // Undo the turn so the question can be edited and resent.
      setState(() {
        _messages.removeLast();
        _input.text = typed;
        _photo = photo;
        _waiting = false;
      });
      AppToast.error(context, e is! AiException ? failed : (e.refused ? refused : e.message));
      return;
    }
    if (mounted) setState(() => _waiting = false);
    await _save(); // even if the user already left the screen
  }

  Future<void> _save() async {
    try {
      await DbHelper.instance.saveConversation(AiConversation(
        id: _id,
        title: _messages.first.text.replaceAll(RegExp(r'\s+'), ' ').characters.take(80).toString(),
        range: _range,
        messages: _messages,
        updatedAt: DateTime.now(),
      ));
    } catch (_) {
      if (mounted) AppToast.error(context, context.trRead('unexpectedError'));
    }
  }

  void _newChat() => setState(() {
        _id = DbHelper.newId();
        _messages = [];
        _photo = null;
      });

  Future<void> _openHistory() async {
    final failed = context.trRead('unexpectedError');
    final picked = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const AiHistoryScreen()),
    );
    try {
      final saved = await DbHelper.instance.getConversation(picked ?? _id);
      if (!mounted) return;
      if (saved == null) {
        // The open conversation was deleted from the list.
        if (_messages.isNotEmpty) _newChat();
        return;
      }
      if (picked == null || picked == _id) return;
      final now = DateTime.now();
      // A range that ran up to "today" keeps doing so.
      final openEnded = !saved.range.end.isBefore(DateUtils.dateOnly(saved.updatedAt));
      setState(() {
        _id = saved.id;
        _messages = saved.messages;
        _photo = null;
        _range = openEnded ? DateRange(saved.range.start, DateUtils.dateOnly(now)) : saved.range;
      });
    } catch (_) {
      if (mounted) AppToast.error(context, failed);
    }
  }

  Future<void> _pickRange() async {
    final result = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2015),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(start: _range.start, end: _range.end),
    );
    if (result == null || !mounted) return;
    setState(() => _range = DateRange(result.start, result.end));
    if (_messages.isNotEmpty) await _save();
  }

  Future<void> _pickPhoto() async {
    final failed = context.trRead('aiPhotoFailed');
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_rounded),
              title: Text(sheetContext.tr('aiTakePhoto')),
              onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded),
              title: Text(sheetContext.tr('aiPickPhoto')),
              onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    try {
      // Small enough to upload on mobile data, large enough to read a receipt.
      final file = await ImagePicker().pickImage(source: source, maxWidth: 1568, maxHeight: 1568, imageQuality: 80);
      final bytes = await file?.readAsBytes();
      if (bytes != null && mounted) setState(() => _photo = bytes);
    } catch (_) {
      if (mounted) AppToast.error(context, failed);
    }
  }

  Future<void> _confirm(AiAction a) async {
    if (a.status != AiActionStatus.pending) return;
    final provider = context.read<ExpenseProvider>();
    final existing = findCategoryByName(provider.categories, a.category);
    if (a.name == AiAction.createCategory && existing != null) {
      AppToast.warning(context, context.trRead('aiCategoryExists', [a.category]));
      return;
    }
    if (a.name != AiAction.createCategory && existing == null) {
      AppToast.warning(context, context.trRead('aiCategoryMissing', [a.category]));
      return;
    }
    final failed = context.trRead('unexpectedError');
    setState(() => a.status = AiActionStatus.applied); // first, so a double tap can't save twice
    try {
      final now = DateTime.now();
      switch (a.name) {
        case AiAction.setBudget:
          await provider.updateCategory(existing!.copyWith(monthlyBudget: a.amount));
        case AiAction.createCategory:
          await provider.addCategory(Category(
            id: a.id,
            name: a.category,
            icon: Category.encodeIcon(kDefaultCategoryIcon),
            colorHex: colorToHex(colorForName(a.category)),
            monthlyBudget: a.amount,
            createdAt: now,
          ));
        case AiAction.addExpense:
          // The action's id is the row's id, so it can never be inserted twice.
          await provider.addExpense(Expense(
            id: a.id,
            categoryId: existing!.id,
            amount: a.amount!,
            date: DateUtils.isSameDay(a.date, now) ? now : a.date!,
            notes: a.note.isEmpty ? null : a.note,
            createdAt: now,
          ));
      }
    } catch (_) {
      a.status = AiActionStatus.pending;
      if (!mounted) return;
      setState(() {});
      AppToast.error(context, failed);
      return;
    }
    await _save();
  }

  Future<void> _discard(AiAction a) async {
    setState(() => a.status = AiActionStatus.discarded);
    await _save();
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
    final lang = context.watch<SettingsProvider>().languageCode;
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.7);
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('aiAssistant')),
        actions: [
          IconButton(
            tooltip: context.tr('aiNewChat'),
            icon: const Icon(Icons.add_comment_outlined),
            onPressed: _waiting || _messages.isEmpty ? null : _newChat,
          ),
          IconButton(
            tooltip: context.tr('aiHistory'),
            icon: const Icon(Icons.history_rounded),
            onPressed: _waiting ? null : _openHistory,
          ),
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
            Tooltip(
              message: context.tr('aiChangeRange'),
              child: InkWell(
                onTap: _waiting ? null : _pickRange,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      Icon(Icons.date_range_rounded, size: 18, color: muted),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          context.tr('aiSharedRange', [
                            Formatters.shortDate(_range.start, languageCode: lang),
                            Formatters.shortDate(_range.end, languageCode: lang),
                          ]),
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: muted),
                        ),
                      ),
                      Icon(Icons.expand_more_rounded, size: 20, color: muted),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: _messages.isEmpty && !_waiting
                  ? _EmptyState(onPick: _send)
                  : ListView.builder(
                      reverse: true,
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      itemCount: _messages.length + (_waiting ? 1 : 0),
                      itemBuilder: (context, i) {
                        if (_waiting && i == 0) {
                          return _partial.isEmpty ? const _Typing() : _Bubble(message: AiMessage(false, _partial));
                        }
                        final m = _messages[_messages.length - 1 - (i - (_waiting ? 1 : 0))];
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (m.text.isNotEmpty || m.hasImage) _Bubble(message: m),
                            for (final a in m.actions)
                              _ActionCard(
                                action: a,
                                onConfirm: _waiting ? null : () => _confirm(a),
                                onDiscard: _waiting ? null : () => _discard(a),
                              ),
                          ],
                        );
                      },
                    ),
            ),
            if (_photo != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.memory(
                        _photo!,
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                        semanticLabel: context.tr('aiPhoto'),
                      ),
                    ),
                    IconButton(
                      tooltip: context.tr('aiRemovePhoto'),
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => setState(() => _photo = null),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 8, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  IconButton(
                    tooltip: context.tr('aiAttachPhoto'),
                    onPressed: _waiting ? null : _pickPhoto,
                    icon: const Icon(Icons.add_a_photo_outlined),
                  ),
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
    final color = mine ? theme.colorScheme.surface : theme.colorScheme.onSurface;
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message.image != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(message.image!, height: 160, semanticLabel: context.tr('aiPhoto')),
                ),
              )
            else if (message.hasImage)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.image_outlined, size: 16, color: color),
                  const SizedBox(width: 6),
                  Text(context.tr('aiPhoto'), style: TextStyle(fontSize: 12, color: color)),
                ],
              ),
            if (message.text.isNotEmpty)
              SelectableText(message.text, style: TextStyle(fontSize: 14, height: 1.4, color: color)),
          ],
        ),
      ),
    );
  }
}

/// A change proposed by the assistant, waiting for the user's decision.
class _ActionCard extends StatelessWidget {
  final AiAction action;
  final VoidCallback? onConfirm;
  final VoidCallback? onDiscard;
  const _ActionCard({required this.action, required this.onConfirm, required this.onDiscard});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final muted = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7);
    final caption = TextStyle(fontSize: 12, color: muted);
    final a = action;
    final (IconData icon, String title) = switch (a.name) {
      AiAction.setBudget => (Icons.savings_outlined, 'aiActionBudget'),
      AiAction.createCategory => (Icons.category_outlined, 'aiActionCategory'),
      _ => (Icons.receipt_long_rounded, 'aiActionExpense'),
    };
    final invalid = a.status == AiActionStatus.invalid;
    final details = [
      if (a.name == AiAction.addExpense && a.date != null)
        Formatters.shortDate(a.date!, languageCode: settings.languageCode),
      if (a.note.isNotEmpty) a.note,
    ].join(' · ');

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: muted),
                const SizedBox(width: 8),
                Text(context.tr(title), style: caption),
              ],
            ),
            if (!invalid) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(a.category, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  ),
                  if (a.amount != null)
                    Text(
                      Formatters.money(a.amount!, settings.currency),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                ],
              ),
              if (details.isNotEmpty) Text(details, style: caption),
            ],
            const SizedBox(height: 12),
            if (a.status == AiActionStatus.pending)
              Row(
                children: [
                  Expanded(child: OutlinedButton(onPressed: onDiscard, child: Text(context.tr('aiDiscard')))),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onConfirm,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                      child: Text(context.tr('aiConfirm')),
                    ),
                  ),
                ],
              )
            else
              Text(
                context.tr(switch (a.status) {
                  AiActionStatus.applied => 'aiApplied',
                  AiActionStatus.discarded => 'aiDiscarded',
                  _ => 'aiInvalid',
                }),
                style: caption.copyWith(fontWeight: FontWeight.w700),
              ),
          ],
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
