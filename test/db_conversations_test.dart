import 'dart:io';

import 'package:expense_tracker_hn/db/db_helper.dart';
import 'package:expense_tracker_hn/models/ai_conversation.dart';
import 'package:expense_tracker_hn/utils/date_filter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  test('upgrading keeps the data and conversations survive a round trip', () async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final dir = await Directory.systemTemp.createTemp('expense_db');
    await databaseFactory.setDatabasesPath(dir.path);

    // The version 2 database an existing user has.
    final old = await openDatabase(join(dir.path, 'expense_tracker.db'), version: 2, onCreate: (db, _) async {
      await db.execute('CREATE TABLE categories (id TEXT PRIMARY KEY, name TEXT NOT NULL, icon TEXT NOT NULL, '
          'color TEXT NOT NULL, monthly_budget REAL, description TEXT, created_at TEXT NOT NULL)');
      await db.execute('CREATE TABLE expenses (id TEXT PRIMARY KEY, category_id TEXT NOT NULL, amount REAL NOT NULL, '
          'date TEXT NOT NULL, notes TEXT, created_at TEXT NOT NULL)');
      await db.insert('expenses',
          {'id': 'e', 'category_id': 'c', 'amount': 25.5, 'date': '2026-01-01', 'created_at': '2026-01-01'});
    });
    await old.close();

    final helper = DbHelper.instance;
    addTearDown(() async {
      await (await helper.database).close();
      await dir.delete(recursive: true);
    });
    expect((await helper.getExpenses()).single.amount, 25.5);

    final action = AiAction.fromModel('a', AiAction.createCategory, {'name': 'Café'})
      ..status = AiActionStatus.applied;
    await helper.saveConversation(AiConversation(
      id: '1',
      title: 'Hola',
      range: DateRange(DateTime(2026, 1, 1), DateTime(2026, 2, 1)),
      messages: [const AiMessage(true, 'Hola', hasImage: true), AiMessage(false, '', actions: [action])],
      updatedAt: DateTime(2026, 2, 1),
    ));
    expect((await helper.getConversations()).single.title, 'Hola');
    final loaded = (await helper.getConversation('1'))!;
    expect(loaded.range.end, DateTime(2026, 2, 1));
    expect(loaded.messages.first.hasImage, isTrue);
    expect(loaded.messages.last.actions.single.status, AiActionStatus.applied);
    expect(loaded.messages.last.actions.single.category, 'Café');

    await helper.resetAllData();
    expect(await helper.getConversations(), isEmpty);
  });
}
