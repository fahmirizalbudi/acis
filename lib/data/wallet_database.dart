import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../theme/app_theme.dart';
import 'debt_models.dart';
import 'wallet_dummy_data.dart';

class WalletDatabase {
  WalletDatabase._({this.inMemory = false});

  static final WalletDatabase instance = WalletDatabase._();

  factory WalletDatabase.inMemory() => WalletDatabase._(inMemory: true);

  final bool inMemory;
  Database? _db;

  static const Map<String, String> legacyIconToEmoji = {
    'restaurant': '🍽️',
    'coffee': '☕',
    'pizza': '🍕',
    'car': '🚗',
    'bus': '🚌',
    'train': '🚆',
    'airplane': '✈️',
    'fuel': '⛽',
    'receipt': '🧾',
    'flash': '⚡',
    'wifi': '📶',
    'phone': '📱',
    'home': '🏠',
    'shopping_bag': '🛍️',
    'cart': '🛒',
    'store': '🏪',
    'shirt': '👕',
    'gift': '🎁',
    'money_receive': '💰',
    'wallet': '👛',
    'piggy_bank': '🐷',
    'bank': '🏦',
    'coins': '🪙',
    'credit_card': '💳',
    'analytics': '📈',
    'briefcase': '💼',
    'transfer': '🔁',
    'hospital': '🏥',
    'medicine': '💊',
    'dumbbell': '🏋️',
    'book': '📚',
    'graduation': '🎓',
    'laptop': '💻',
    'game': '🎮',
    'music': '🎵',
    'film': '🎬',
    'ticket': '🎟️',
    'camera': '📷',
    'wrench': '🔧',
    'leaf': '🌿',
    'star': '⭐',
    'dashboard': '📦',
  };

  static String emojiForStoredKey(String stored) {
    final trimmed = stored.trim();
    if (trimmed.isEmpty) return '📦';
    return legacyIconToEmoji[trimmed] ?? trimmed;
  }

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dbPath = inMemory
        ? inMemoryDatabasePath
        : p.join(await getDatabasesPath(), 'acis_wallet.db');
    return openDatabase(
      dbPath,
      version: 3,
      onCreate: (db, version) async {
        await _createTables(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createStreakTables(db);
        }
        if (oldVersion < 3) {
          await _createDebtTables(db);
        }
      },
    );
  }

  Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE user_profile (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT NOT NULL,
        initials TEXT NOT NULL,
        avatar_url TEXT NOT NULL,
        monthly_budget INTEGER NOT NULL,
        last_backup_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE categories (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        icon_key TEXT NOT NULL,
        bg_color INTEGER NOT NULL,
        fg_color INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE wallets (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        account_masked TEXT NOT NULL,
        balance_value INTEGER NOT NULL,
        type TEXT NOT NULL,
        logo_slug TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        category_id TEXT NOT NULL,
        wallet_id TEXT NOT NULL,
        date_group TEXT NOT NULL,
        time_label TEXT NOT NULL,
        amount_value INTEGER NOT NULL,
        is_income INTEGER NOT NULL,
        status TEXT NOT NULL,
        month INTEGER NOT NULL,
        year INTEGER NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');

    await _createStreakTables(db);
    await _createDebtTables(db);
  }

  Future<void> _createDebtTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS debt_records (
        id TEXT PRIMARY KEY,
        type TEXT NOT NULL,
        person_name TEXT NOT NULL,
        original_amount INTEGER NOT NULL,
        note TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        due_date INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS debt_payments (
        id TEXT PRIMARY KEY,
        record_id TEXT NOT NULL,
        amount INTEGER NOT NULL,
        note TEXT NOT NULL,
        paid_at INTEGER NOT NULL
      )
    ''');
  }

  Future<void> _createStreakTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS streak_days (
        date_key TEXT PRIMARY KEY
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS streak_meta (
        id INTEGER PRIMARY KEY,
        longest_streak INTEGER NOT NULL,
        unlocked_milestones TEXT NOT NULL
      )
    ''');
  }

  Future<void> _seedInitialData(Database db) async {
    final batch = db.batch();

    const user = WalletDummyData.userProfile;
    batch.insert('user_profile', {
      'id': 1,
      'name': user.name,
      'email': user.email,
      'initials': user.initials,
      'avatar_url': user.avatarUrl,
      'monthly_budget': 5000000,
      'last_backup_at': 'Terakhir dibackup: Hari ini, 10:30 WIB',
    });

    for (final cat in WalletDummyData.categories) {
      batch.insert('categories', {
        'id': cat.id,
        'name': cat.name,
        'type': cat.type,
        'icon_key': cat.emoji,
        'bg_color': AppColors.categoryBadgeBg.toARGB32(),
        'fg_color': AppColors.textPrimary.toARGB32(),
      });
    }

    for (final wallet in WalletDummyData.wallets) {
      batch.insert('wallets', {
        'id': wallet.id,
        'name': wallet.name,
        'account_masked': wallet.accountMasked,
        'balance_value': wallet.balanceValue,
        'type': wallet.type,
        'logo_slug': wallet.logoSlug,
      });
    }

    var timestamp = DateTime(2025, 8, 15, 13, 30).millisecondsSinceEpoch;
    for (final tx in WalletDummyData.transactions) {
      batch.insert('transactions', {
        'id': tx.id,
        'title': tx.title,
        'category_id': tx.categoryId,
        'wallet_id': tx.walletId,
        'date_group': tx.dateGroup,
        'time_label': tx.timeLabel,
        'amount_value': tx.amountValue,
        'is_income': tx.isIncome ? 1 : 0,
        'status': tx.status,
        'month': tx.month,
        'year': tx.year,
        'created_at': timestamp,
      });
      timestamp -= 60000;
    }

    await batch.commit(noResult: true);
  }

  Future<Map<String, dynamic>?> loadProfile() async {
    final db = await database;
    final rows = await db.query('user_profile', where: 'id = 1', limit: 1);
    if (rows.isEmpty) return null;
    return rows.first;
  }

  Future<void> insertProfile({
    required String name,
    required String email,
    required String initials,
    required String avatarUrl,
  }) async {
    final db = await database;
    await db.insert(
      'user_profile',
      {
        'id': 1,
        'name': name,
        'email': email,
        'initials': initials,
        'avatar_url': avatarUrl,
        'monthly_budget': 5000000,
        'last_backup_at': 'Belum pernah dibackup',
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    required String initials,
    String? avatarUrl,
  }) async {
    final db = await database;
    final values = <String, Object?>{
      'name': name,
      'email': email,
      'initials': initials,
    };
    if (avatarUrl != null && avatarUrl.isNotEmpty) {
      values['avatar_url'] = avatarUrl;
    }
    await db.update(
      'user_profile',
      values,
      where: 'id = 1',
    );
  }

  Future<void> updateMonthlyBudget(int budget) async {
    final db = await database;
    await db.update(
      'user_profile',
      {'monthly_budget': budget},
      where: 'id = 1',
    );
  }

  Future<void> updateLastBackup(String text) async {
    final db = await database;
    await db.update(
      'user_profile',
      {'last_backup_at': text},
      where: 'id = 1',
    );
  }

  Future<List<CategoryData>> loadCategories() async {
    final db = await database;
    final rows = await db.query('categories');
    return rows
        .map(
          (row) => CategoryData(
            id: row['id'] as String,
            name: row['name'] as String,
            type: row['type'] as String,
            emoji: emojiForStoredKey(row['icon_key'] as String),
            bgColor: AppColors.categoryBadgeBg,
          ),
        )
        .toList();
  }

  Future<void> insertCategory(CategoryData category) async {
    final db = await database;
    await db.insert('categories', {
      'id': category.id,
      'name': category.name,
      'type': category.type,
      'icon_key': category.emoji,
      'bg_color': AppColors.categoryBadgeBg.toARGB32(),
      'fg_color': AppColors.textPrimary.toARGB32(),
    });
  }

  Future<void> updateCategory(CategoryData category) async {
    final db = await database;
    await db.update(
      'categories',
      {
        'name': category.name,
        'type': category.type,
        'icon_key': category.emoji,
        'bg_color': AppColors.categoryBadgeBg.toARGB32(),
        'fg_color': AppColors.textPrimary.toARGB32(),
      },
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  Future<void> deleteCategory(String categoryId) async {
    final db = await database;
    await db.delete('categories', where: 'id = ?', whereArgs: [categoryId]);
  }

  Future<List<ConnectedWalletData>> loadWallets() async {
    final db = await database;
    final rows = await db.query('wallets');
    return rows
        .map(
          (row) => ConnectedWalletData(
            id: row['id'] as String,
            name: row['name'] as String,
            accountMasked: row['account_masked'] as String,
            balanceValue: row['balance_value'] as int,
            type: row['type'] as String,
            logoSlug: row['logo_slug'] as String?,
          ),
        )
        .toList();
  }

  Future<void> insertWallet(ConnectedWalletData wallet) async {
    final db = await database;
    await db.insert('wallets', {
      'id': wallet.id,
      'name': wallet.name,
      'account_masked': wallet.accountMasked,
      'balance_value': wallet.balanceValue,
      'type': wallet.type,
      'logo_slug': wallet.logoSlug,
    });
  }

  Future<void> updateWalletBalance(String walletId, int newBalance) async {
    final db = await database;
    await db.update(
      'wallets',
      {'balance_value': newBalance},
      where: 'id = ?',
      whereArgs: [walletId],
    );
  }

  Future<void> updateWallet(ConnectedWalletData wallet) async {
    final db = await database;
    await db.update(
      'wallets',
      {
        'name': wallet.name,
        'account_masked': wallet.accountMasked,
        'balance_value': wallet.balanceValue,
        'type': wallet.type,
        'logo_slug': wallet.logoSlug,
      },
      where: 'id = ?',
      whereArgs: [wallet.id],
    );
  }

  Future<void> deleteWallet(String walletId) async {
    final db = await database;
    await db.delete('wallets', where: 'id = ?', whereArgs: [walletId]);
  }

  Future<List<WalletTransactionData>> loadTransactions() async {
    final db = await database;
    final rows = await db.query(
      'transactions',
      orderBy: 'created_at DESC',
    );
    return rows
        .map(
          (row) => WalletTransactionData(
            id: row['id'] as String,
            title: row['title'] as String,
            categoryId: row['category_id'] as String,
            walletId: row['wallet_id'] as String,
            dateGroup: row['date_group'] as String,
            timeLabel: row['time_label'] as String,
            amountValue: row['amount_value'] as int,
            isIncome: (row['is_income'] as int) == 1,
            status: row['status'] as String,
            month: row['month'] as int,
            year: row['year'] as int,
          ),
        )
        .toList();
  }

  Future<void> insertTransaction(
    WalletTransactionData tx,
    int createdAt,
  ) async {
    final db = await database;
    await db.insert('transactions', {
      'id': tx.id,
      'title': tx.title,
      'category_id': tx.categoryId,
      'wallet_id': tx.walletId,
      'date_group': tx.dateGroup,
      'time_label': tx.timeLabel,
      'amount_value': tx.amountValue,
      'is_income': tx.isIncome ? 1 : 0,
      'status': tx.status,
      'month': tx.month,
      'year': tx.year,
      'created_at': createdAt,
    });
  }

  Future<void> deleteTransaction(String txId) async {
    final db = await database;
    await db.delete('transactions', where: 'id = ?', whereArgs: [txId]);
  }

  Future<Uint8List> exportDatabaseBytes() async {
    final db = await database;
    if (inMemory) {
      final tempPath = p.join(
        Directory.systemTemp.path,
        'acis_mem_export_${DateTime.now().microsecondsSinceEpoch}.db',
      );
      final tempDb = await openDatabase(
        tempPath,
        version: 1,
        onCreate: (newDb, _) async => _createTables(newDb),
      );
      await _copyDatabaseContents(db, tempDb);
      await tempDb.close();
      final bytes = await File(tempPath).readAsBytes();
      await File(tempPath).delete();
      return bytes;
    }

    await db.rawQuery('PRAGMA wal_checkpoint(FULL)');
    await db.close();
    _db = null;
    final dbPath = p.join(await getDatabasesPath(), 'acis_wallet.db');
    final bytes = await File(dbPath).readAsBytes();
    await database;
    return bytes;
  }

  Future<void> restoreFromDatabaseBytes(Uint8List bytes) async {
    const sqliteHeader = 'SQLite format 3\x00';
    if (bytes.length < 16 ||
        String.fromCharCodes(bytes.take(16)) != sqliteHeader) {
      throw const FormatException('File bukan database SQLite yang valid.');
    }

    final tempPath = p.join(
      Directory.systemTemp.path,
      'acis_restore_check_${DateTime.now().microsecondsSinceEpoch}.db',
    );
    await File(tempPath).writeAsBytes(bytes, flush: true);

    try {
      final checkDb = await openReadOnlyDatabase(tempPath);
      try {
        final tables = await checkDb.rawQuery(
          "SELECT name FROM sqlite_master WHERE type='table'",
        );
        final tableNames = tables.map((r) => r['name'] as String).toSet();
        const requiredTables = {
          'user_profile',
          'categories',
          'wallets',
          'transactions',
        };
        if (!tableNames.containsAll(requiredTables)) {
          throw const FormatException(
            'Struktur file SQLite tidak sesuai dengan backup Oang.',
          );
        }

        if (inMemory) {
          final currentDb = await database;
          await _copyDatabaseContents(checkDb, currentDb);
          return;
        }
      } finally {
        await checkDb.close();
      }

      if (_db != null) {
        await _db!.close();
        _db = null;
      }
      final dbPath = p.join(await getDatabasesPath(), 'acis_wallet.db');
      for (final suffix in ['', '-wal', '-shm']) {
        final f = File('$dbPath$suffix');
        if (await f.exists()) {
          await f.delete();
        }
      }
      await File(dbPath).writeAsBytes(bytes, flush: true);
      final restoredDb = await database;
      await _createStreakTables(restoredDb);
      await _createDebtTables(restoredDb);
    } finally {
      final tempFile = File(tempPath);
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
    }
  }

  Future<void> _copyDatabaseContents(Database source, Database target) async {
    await _createStreakTables(target);
    await _createDebtTables(target);
    await target.delete('debt_payments');
    await target.delete('debt_records');
    await target.delete('streak_days');
    await target.delete('streak_meta');
    await target.delete('transactions');
    await target.delete('wallets');
    await target.delete('categories');
    await target.delete('user_profile');

    final sourceTables = (await source.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table'",
    ))
        .map((r) => r['name'] as String)
        .toSet();

    final batch = target.batch();
    for (final table in const [
      'user_profile',
      'categories',
      'wallets',
      'transactions',
      'streak_days',
      'streak_meta',
      'debt_records',
      'debt_payments',
    ]) {
      if (!sourceTables.contains(table)) continue;
      final rows = await source.query(table);
      for (final row in rows) {
        batch.insert(table, row);
      }
    }
    await batch.commit(noResult: true);
  }

  Future<Set<String>> loadStreakDays() async {
    final db = await database;
    final rows = await db.query('streak_days');
    return rows.map((r) => r['date_key'] as String).toSet();
  }

  Future<void> insertStreakDay(String dateKey) async {
    final db = await database;
    await db.insert(
      'streak_days',
      {'date_key': dateKey},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<(int longestStreak, Set<int> unlockedMilestones)>
      loadStreakMeta() async {
    final db = await database;
    final rows = await db.query('streak_meta', where: 'id = 1', limit: 1);
    if (rows.isEmpty) return (0, <int>{});
    final row = rows.first;
    final longest = row['longest_streak'] as int? ?? 0;
    final raw = (row['unlocked_milestones'] as String? ?? '').trim();
    final unlocked = raw.isEmpty
        ? <int>{}
        : raw
            .split(',')
            .map((e) => int.tryParse(e.trim()))
            .whereType<int>()
            .toSet();
    return (longest, unlocked);
  }

  Future<void> saveStreakMeta({
    required int longestStreak,
    required Set<int> unlockedMilestones,
  }) async {
    final db = await database;
    final sorted = unlockedMilestones.toList()..sort();
    await db.insert(
      'streak_meta',
      {
        'id': 1,
        'longest_streak': longestStreak,
        'unlocked_milestones': sorted.join(','),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<DebtRecordData>> loadDebtRecords() async {
    final db = await database;
    final recordRows = await db.query(
      'debt_records',
      orderBy: 'created_at DESC',
    );
    final paymentRows = await db.query(
      'debt_payments',
      orderBy: 'paid_at DESC',
    );

    final paymentsByRecord = <String, List<DebtPaymentData>>{};
    for (final row in paymentRows) {
      final recordId = row['record_id'] as String;
      paymentsByRecord.putIfAbsent(recordId, () => []).add(
            DebtPaymentData(
              id: row['id'] as String,
              recordId: recordId,
              amount: row['amount'] as int,
              note: row['note'] as String,
              paidAtMs: row['paid_at'] as int,
            ),
          );
    }

    return recordRows.map((row) {
      final id = row['id'] as String;
      final typeStr = row['type'] as String;
      return DebtRecordData(
        id: id,
        type: typeStr == 'receivable' ? DebtType.receivable : DebtType.debt,
        personName: row['person_name'] as String,
        originalAmount: row['original_amount'] as int,
        note: row['note'] as String,
        createdAtMs: row['created_at'] as int,
        dueDateMs: row['due_date'] as int?,
        payments: paymentsByRecord[id] ?? const [],
      );
    }).toList();
  }

  Future<void> insertDebtRecord(DebtRecordData record) async {
    final db = await database;
    await db.insert('debt_records', {
      'id': record.id,
      'type': record.type == DebtType.receivable ? 'receivable' : 'debt',
      'person_name': record.personName,
      'original_amount': record.originalAmount,
      'note': record.note,
      'created_at': record.createdAtMs,
      'due_date': record.dueDateMs,
    });
  }

  Future<void> updateDebtRecord(DebtRecordData record) async {
    final db = await database;
    await db.update(
      'debt_records',
      {
        'type': record.type == DebtType.receivable ? 'receivable' : 'debt',
        'person_name': record.personName,
        'original_amount': record.originalAmount,
        'note': record.note,
        'due_date': record.dueDateMs,
      },
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  Future<void> deleteDebtRecord(String recordId) async {
    final db = await database;
    await db.delete(
      'debt_payments',
      where: 'record_id = ?',
      whereArgs: [recordId],
    );
    await db.delete(
      'debt_records',
      where: 'id = ?',
      whereArgs: [recordId],
    );
  }

  Future<void> insertDebtPayment(DebtPaymentData payment) async {
    final db = await database;
    await db.insert('debt_payments', {
      'id': payment.id,
      'record_id': payment.recordId,
      'amount': payment.amount,
      'note': payment.note,
      'paid_at': payment.paidAtMs,
    });
  }

  Future<void> resetToSeedData() async {
    final db = await database;
    await db.delete('debt_payments');
    await db.delete('debt_records');
    await db.delete('streak_days');
    await db.delete('streak_meta');
    await db.delete('transactions');
    await db.delete('wallets');
    await db.delete('categories');
    await db.delete('user_profile');
    await _seedInitialData(db);
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
