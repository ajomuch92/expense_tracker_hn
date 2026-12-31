import 'package:flutter/material.dart';
import 'package:simple_connection_checker/simple_connection_checker.dart';

import '../../l10n/app_localizations.dart';
import '../../models/ai_conversation.dart';
import '../../services/ai_service.dart';
import '../../widgets/app_toast.dart';

/// Pick a provider, paste a key. Pops with the saved [AiConfig] (or an
/// empty one when the user removes it); pops with null on back.
class AiConfigScreen extends StatefulWidget {
  final AiConfig config;
  const AiConfigScreen({super.key, required this.config});

  @override
  State<AiConfigScreen> createState() => _AiConfigScreenState();
}

class _AiConfigScreenState extends State<AiConfigScreen> {
  late String _providerId = widget.config.providerId;
  late final _key = TextEditingController(text: widget.config.apiKey);
  late final _model = TextEditingController(text: widget.config.model);
  late final _url = TextEditingController(text: widget.config.baseUrl);
  bool _showKey = false;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.config.baseUrl.isEmpty) _applyPreset(_providerId);
  }

  @override
  void dispose() {
    _key.dispose();
    _model.dispose();
    _url.dispose();
    super.dispose();
  }

  void _applyPreset(String id) {
    final preset = kAiPresets.firstWhere((p) => p.id == id);
    _providerId = id;
    _model.text = preset.model;
    _url.text = preset.baseUrl;
  }

  Future<void> _save() async {
    final config = AiConfig(
      providerId: _providerId,
      apiKey: _key.text.trim(),
      model: _model.text.trim(),
      baseUrl: _url.text.trim(),
    );
    if (!config.isConfigured) {
      setState(() => _error = context.trRead('aiFillAll'));
      return;
    }
    final offline = context.trRead('noConnection');
    final failed = context.trRead('aiRequestFailed');
    final saved = context.trRead('aiSaved');
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (!await SimpleConnectionChecker.isConnectedToInternet()) throw AiException(offline);
      // A one-word round trip proves the key, model and URL before saving.
      await sendAiChat(config, 'This is a connection test. Reply with the single word OK.', const [
        AiMessage(true, 'ping'),
      ], tools: false);
      await config.save();
      if (!mounted) return;
      AppToast.success(context, saved);
      Navigator.pop(context, config);
    } catch (e) {
      if (mounted) setState(() => _error = e is AiException && !e.refused ? e.message : failed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _remove() async {
    await AiConfig.clear();
    if (mounted) Navigator.pop(context, const AiConfig());
  }

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6);
    final labelStyle = TextStyle(fontSize: 11, letterSpacing: 1.1, fontWeight: FontWeight.w600, color: muted);
    Widget label(String key) => Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8, top: 16),
          child: Text(context.tr(key), style: labelStyle),
        );

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('aiConfigTitle'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          label('aiProvider'),
          DropdownButtonFormField<String>(
            initialValue: _providerId,
            items: [
              for (final p in kAiPresets) DropdownMenuItem(value: p.id, child: Text(p.name)),
            ],
            onChanged: _busy ? null : (id) => setState(() => _applyPreset(id!)),
          ),
          label('aiApiKey'),
          TextField(
            controller: _key,
            obscureText: !_showKey,
            autocorrect: false,
            enableSuggestions: false,
            decoration: InputDecoration(
              hintText: context.tr('aiApiKeyHint'),
              suffixIcon: IconButton(
                tooltip: context.tr(_showKey ? 'aiHideKey' : 'aiShowKey'),
                icon: Icon(_showKey ? Icons.visibility_off_rounded : Icons.visibility_rounded),
                onPressed: () => setState(() => _showKey = !_showKey),
              ),
            ),
          ),
          label('aiModel'),
          TextField(controller: _model, autocorrect: false, enableSuggestions: false),
          label('aiBaseUrl'),
          TextField(
            controller: _url,
            keyboardType: TextInputType.url,
            autocorrect: false,
            enableSuggestions: false,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              helperText: _url.text.contains('ACCOUNT_ID') ? context.tr('aiAccountIdHint') : null,
              helperMaxLines: 2,
            ),
          ),
          const SizedBox(height: 20),
          Text(context.tr('aiPrivacyNote'), style: TextStyle(fontSize: 12, color: muted)),
          if (_error != null) ...[
            const SizedBox(height: 16),
            Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _busy ? null : _save,
            child: _busy
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : Text(context.tr('aiTestAndSave')),
          ),
          if (widget.config.apiKey.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: TextButton(
                onPressed: _busy ? null : _remove,
                style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
                child: Text(context.tr('aiRemove')),
              ),
            ),
        ],
      ),
    );
  }
}
