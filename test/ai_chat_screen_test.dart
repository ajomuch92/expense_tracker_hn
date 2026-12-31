import 'dart:io';

import 'package:expense_tracker_hn/db/db_helper.dart';
import 'package:expense_tracker_hn/models/ai_conversation.dart';
import 'package:expense_tracker_hn/providers/expense_provider.dart';
import 'package:expense_tracker_hn/providers/settings_provider.dart';
import 'package:expense_tracker_hn/screens/ai/ai_chat_screen.dart';
import 'package:expense_tracker_hn/services/ai_service.dart';
import 'package:expense_tracker_hn/utils/date_filter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  testWidgets('a proposal is saved only once the user confirms it', (tester) async {
    tester.view
      ..physicalSize = const Size(360, 740)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final provider = ExpenseProvider();
    final db = DbHelper.instance;
    // Real database I/O needs real time to pass between frames.
    Future<void> settle() async {
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
        await tester.pump(const Duration(milliseconds: 400));
      }
    }

    await tester.runAsync(() async {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfiNoIsolate;
      await initializeDateFormatting('es');
      await databaseFactory.setDatabasesPath((await Directory.systemTemp.createTemp('expense_ui')).path);
      await provider.load();
      await db.saveConversation(AiConversation(
        id: '1',
        title: 'Recibo del súper',
        range: DateRange(DateTime(2026, 1, 1), DateTime(2026, 2, 1)),
        updatedAt: DateTime(2026, 3, 1),
        messages: [
          const AiMessage(true, 'Recibo del súper', hasImage: true),
          AiMessage(false, 'Te propongo este gasto.', actions: [
            AiAction.fromModel('exp-1', AiAction.addExpense,
                {'category': 'comida', 'amount': 350.75, 'date': '2026-01-15', 'note': 'La Colonia'}),
            AiAction.fromModel('cat-1', AiAction.addExpense, {'category': 'No existe', 'amount': 5, 'date': '2026-01-15'}),
          ]),
        ],
      ));
    });

    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider.value(value: provider),
      ],
      child: const MaterialApp(home: AiChatScreen(config: AiConfig())),
    ));
    await tester.tap(find.byIcon(Icons.history_rounded));
    await settle();
    await tester.tap(find.text('Recibo del súper'));
    await settle();

    expect(find.text('Gastos del 01/01/2026 al 01/02/2026'), findsOneWidget);
    expect(provider.expenses, isEmpty);

    await tester.tap(find.text('Confirmar').first);
    await settle();
    expect(find.text('Guardado'), findsOneWidget);
    final saved = provider.expenses.single;
    expect((saved.id, saved.amount, saved.notes), ('exp-1', 350.75, 'La Colonia'));
    expect(provider.categoryById(saved.categoryId)!.name, 'Comida');

    // An unknown category saves nothing and stays pending.
    await tester.tap(find.text('Confirmar'));
    await settle();
    expect(provider.expenses.length, 1);
    expect(find.text('Confirmar'), findsOneWidget);

    final stored = await tester.runAsync(() => db.getConversation('1'));
    expect(stored!.messages.last.actions.first.status, AiActionStatus.applied);
    await tester.pump(const Duration(seconds: 5)); // let the toast finish
    await tester.runAsync(() async => (await db.database).close());
  });
}
