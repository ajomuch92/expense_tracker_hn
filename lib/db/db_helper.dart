import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../models/ai_conversation.dart';
import '../models/category.dart';
import '../models/expense.dart';

/// All app data lives in a single local SQLite database file on-device.
/// Nothing is ever sent to a server.
class DbHelper {
  DbHelper._internal();
  static final DbHelper instance = DbHelper._internal();

  static Database? _db;
  static const _uuid = Uuid();

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'expense_tracker.db');
    return openDatabase(path, version: 3, onCreate: _onCreate, onUpgrade: _onUpgrade);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE categories ADD COLUMN description TEXT');
    }
    if (oldVersion < 3) await db.execute(_createConversations);
  }

  static const _createConversations = '''
      CREATE TABLE ai_conversations (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        range_start TEXT NOT NULL,
        range_end TEXT NOT NULL,
        messages TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''';

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        icon TEXT NOT NULL,
        color TEXT NOT NULL,
        monthly_budget REAL,
        description TEXT,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE expenses (
        id TEXT PRIMARY KEY,
        category_id TEXT NOT NULL,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        notes TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE CASCADE
      )
    ''');
    await db.execute(_createConversations);
    for (final category in buildDefaultCategories()) {
      await db.insert('categories', category.toMap());
    }
  }

  // ----------------- Categories -----------------

  Future<List<Category>> getCategories() async {
    final db = await database;
    final rows = await db.query('categories', orderBy: 'created_at ASC');
    return rows.map(Category.fromMap).toList();
  }

  Future<void> insertCategory(Category c) async {
    final db = await database;
    await db.insert('categories', c.toMap());
  }

  Future<void> updateCategory(Category c) async {
    final db = await database;
    await db.update(
      'categories',
      c.toMap(),
      where: 'id = ?',
      whereArgs: [c.id],
    );
  }

  Future<void> deleteCategory(String id) async {
    final db = await database;
    await db.delete('expenses', where: 'category_id = ?', whereArgs: [id]);
    await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  // ----------------- Expenses -----------------

  Future<List<Expense>> getExpenses() async {
    final db = await database;
    final rows = await db.query(
      'expenses',
      orderBy: 'date DESC, created_at DESC',
    );
    return rows.map(Expense.fromMap).toList();
  }

  Future<void> insertExpense(Expense e) async {
    final db = await database;
    await db.insert('expenses', e.toMap());
  }

  Future<void> updateExpense(Expense e) async {
    final db = await database;
    await db.update('expenses', e.toMap(), where: 'id = ?', whereArgs: [e.id]);
  }

  Future<void> deleteExpense(String id) async {
    final db = await database;
    await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }

  // ----------------- AI conversations -----------------

  /// Newest first, without their messages.
  Future<List<AiConversation>> getConversations() async {
    final db = await database;
    final rows = await db.query(
      'ai_conversations',
      columns: ['id', 'title', 'range_start', 'range_end', 'updated_at'],
      orderBy: 'updated_at DESC',
    );
    return rows.map(AiConversation.fromMap).toList();
  }

  Future<AiConversation?> getConversation(String id) async {
    final db = await database;
    final rows = await db.query('ai_conversations', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : AiConversation.fromMap(rows.first);
  }

  Future<void> saveConversation(AiConversation c) async {
    final db = await database;
    await db.insert('ai_conversations', c.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteConversation(String id) async {
    final db = await database;
    await db.delete('ai_conversations', where: 'id = ?', whereArgs: [id]);
  }

  // ----------------- Bulk / reset -----------------

  /// Deletes every expense, leaving categories untouched.
  Future<void> deleteAllExpenses() async {
    final db = await database;
    await db.delete('expenses');
  }

  /// Wipes all data (expenses, categories, AI chats) and reseeds the default
  /// categories, restoring the app to its first-launch state.
  Future<void> resetAllData() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('expenses');
      await txn.delete('categories');
      await txn.delete('ai_conversations');
      for (final category in buildDefaultCategories()) {
        await txn.insert('categories', category.toMap());
      }
    });
  }

  static String newId() => _uuid.v4();
}
