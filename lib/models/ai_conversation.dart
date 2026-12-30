import 'dart:convert';
import 'dart:typed_data';

import '../utils/date_filter.dart';

/// [invalid] = the model sent unusable arguments; it can never be applied.
enum AiActionStatus { pending, applied, discarded, invalid }

/// A change the assistant proposes. Nothing touches the user's data until
/// they confirm it in the chat.
class AiAction {
  static const setBudget = 'set_category_budget';
  static const createCategory = 'create_category';
  static const addExpense = 'add_expense';

  final String id;
  final String name;
  final Map<String, dynamic> args;
  AiActionStatus status;

  AiAction({required this.id, required this.name, required this.args, this.status = AiActionStatus.pending});

  /// Builds an action from raw model output, checking every argument.
  factory AiAction.fromModel(String id, String name, Object? args, {DateTime? now}) {
    final map = args is Map ? args.cast<String, dynamic>() : <String, dynamic>{};
    final action = AiAction(id: id, name: name, args: map);
    if (!action._isValid(now ?? DateTime.now())) action.status = AiActionStatus.invalid;
    return action;
  }

  String get category => _text(name == createCategory ? 'name' : 'category');
  double? get amount => _number(name == addExpense ? 'amount' : 'monthly_budget');
  String get note => _text('note');

  /// Strict YYYY-MM-DD: DateTime.parse alone would turn 02-31 into March 3.
  DateTime? get date {
    final raw = _text('date');
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(raw)) return null;
    final d = DateTime.parse(raw);
    return d.toIso8601String().startsWith(raw) ? d : null;
  }

  String _text(String key) => args[key] is String ? (args[key] as String).trim() : '';

  double? _number(String key) {
    final v = args[key];
    return v is num ? v.toDouble() : (v is String ? double.tryParse(v) : null);
  }

  bool _isValid(DateTime now) {
    bool okAmount(double? v) => v != null && v.isFinite && v >= 0.01 && v < 1e9;
    if (category.isEmpty || category.length > 60) return false;
    return switch (name) {
      setBudget => okAmount(amount),
      createCategory => args['monthly_budget'] == null || okAmount(amount),
      addExpense => okAmount(amount) && date != null && !date!.isAfter(now),
      _ => false,
    };
  }

  Map<String, dynamic> toMap() => {'id': id, 'name': name, 'args': args, 'status': status.name};

  factory AiAction.fromMap(Map<String, dynamic> m) => AiAction(
        id: m['id'] as String,
        name: m['name'] as String,
        args: (m['args'] as Map).cast<String, dynamic>(),
        status: AiActionStatus.values.byName(m['status'] as String),
      );
}

class AiMessage {
  final bool fromUser;
  final String text;

  /// Photo bytes live only in memory: saved conversations keep [hasImage].
  final Uint8List? image;
  final bool hasImage;
  final List<AiAction> actions;

  const AiMessage(this.fromUser, this.text, {this.image, bool hasImage = false, this.actions = const []})
      : hasImage = hasImage || image != null;

  Map<String, dynamic> toMap() => {
        'user': fromUser,
        'text': text,
        if (hasImage) 'image': true,
        if (actions.isNotEmpty) 'actions': [for (final a in actions) a.toMap()],
      };

  factory AiMessage.fromMap(Map<String, dynamic> m) => AiMessage(
        m['user'] as bool,
        m['text'] as String,
        hasImage: m['image'] == true,
        actions: [
          for (final a in (m['actions'] as List? ?? const [])) AiAction.fromMap((a as Map).cast<String, dynamic>()),
        ],
      );
}

class AiConversation {
  final String id;
  final String title;

  /// Dates whose expenses are shared with the model.
  final DateRange range;
  final List<AiMessage> messages;
  final DateTime updatedAt;

  const AiConversation({
    required this.id,
    required this.title,
    required this.range,
    required this.updatedAt,
    this.messages = const [],
  });

  // ponytail: one JSON blob per conversation. Android caps a row read at
  // ~2 MB (thousands of text messages); split into a table if that is reached.
  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'range_start': range.start.toIso8601String(),
        'range_end': range.end.toIso8601String(),
        'messages': jsonEncode([for (final m in messages) m.toMap()]),
        'updated_at': updatedAt.toIso8601String(),
      };

  /// `messages` may be missing: the history list doesn't load it.
  factory AiConversation.fromMap(Map<String, dynamic> map) => AiConversation(
        id: map['id'] as String,
        title: map['title'] as String,
        range: DateRange(
          DateTime.parse(map['range_start'] as String),
          DateTime.parse(map['range_end'] as String),
        ),
        messages: [
          for (final m in jsonDecode(map['messages'] as String? ?? '[]') as List)
            AiMessage.fromMap((m as Map).cast<String, dynamic>()),
        ],
        updatedAt: DateTime.parse(map['updated_at'] as String),
      );
}
