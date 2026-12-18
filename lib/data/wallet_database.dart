import 'dart:io';
import 'dart:typed_data';

import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'wallet_dummy_data.dart';

class WalletDatabase {
  WalletDatabase._({this.inMemory = false});

  static final WalletDatabase instance = WalletDatabase._();

  factory WalletDatabase.inMemory() => WalletDatabase._(inMemory: true);

  final bool inMemory;
  Database? _db;

  static const Map<String, List<List<dynamic>>> iconRegistry = {
    'restaurant': HugeIcons.strokeRoundedRestaurant01,
    'coffee': HugeIcons.strokeRoundedCoffee01,
    'pizza': HugeIcons.strokeRoundedPizza01,
    'car': HugeIcons.strokeRoundedCar01,
    'bus': HugeIcons.strokeRoundedBus01,
    'train': HugeIcons.strokeRoundedTrain01,
    'airplane': HugeIcons.strokeRoundedAirplane01,
    'fuel': HugeIcons.strokeRoundedFuelStation,
    'receipt': HugeIcons.strokeRoundedReceipt,
    'flash': HugeIcons.strokeRoundedFlash,
    'wifi': HugeIcons.strokeRoundedWifi01,
    'phone': HugeIcons.strokeRoundedSmartPhone01,
    'home': HugeIcons.strokeRoundedHome03,
    'shopping_bag': HugeIcons.strokeRoundedShoppingBag01,
    'cart': HugeIcons.strokeRoundedShoppingCart01,
    'store': HugeIcons.strokeRoundedStore01,
    'shirt': HugeIcons.strokeRoundedShirt01,
    'gift': HugeIcons.strokeRoundedGift,
    'money_receive': HugeIcons.strokeRoundedMoneyReceive01,
    'wallet': HugeIcons.strokeRoundedWalletMinimal,
    'piggy_bank': HugeIcons.strokeRoundedPiggyBank,
    'bank': HugeIcons.strokeRoundedBank,
    'coins': HugeIcons.strokeRoundedCoins01,
    'credit_card': HugeIcons.strokeRoundedCreditCard,
    'analytics': HugeIcons.strokeRoundedAnalytics01,
    'briefcase': HugeIcons.strokeRoundedBriefcase01,
    'transfer': HugeIcons.strokeRoundedArrowDataTransferHorizontal,
    'hospital': HugeIcons.strokeRoundedHospital01,
    'medicine': HugeIcons.strokeRoundedMedicine01,
    'dumbbell': HugeIcons.strokeRoundedDumbbell01,
    'book': HugeIcons.strokeRoundedBookOpen01,
    'graduation': HugeIcons.strokeRoundedGraduationScroll,
    'laptop': HugeIcons.strokeRoundedLaptop,
    'game': HugeIcons.strokeRoundedGameController01,
    'music': HugeIcons.strokeRoundedMusicNote01,
    'film': HugeIcons.strokeRoundedFilm01,
    'ticket': HugeIcons.strokeRoundedTicket01,
    'camera': HugeIcons.strokeRoundedCamera01,
    'wrench': HugeIcons.strokeRoundedWrench01,
    'leaf': HugeIcons.strokeRoundedLeaf01,
    'star': HugeIcons.strokeRoundedStar,
    'dashboard': HugeIcons.strokeRoundedDashboardSquare01,
  };

  static String keyForIcon(List<List<dynamic>> icon) {
    for (final entry in iconRegistry.entries) {
      if (entry.value == icon) return entry.key;
    }
    return 'dashboard';
  }

  static List<List<dynamic>> iconForKey(String key) {
    return iconRegistry[key] ?? HugeIcons.strokeRoundedDashboardSquare01;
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
      version: 1,
      onCreate: (db, version) async {
        await _createTables(db);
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
        'icon_key': keyForIcon(cat.icon),
        'bg_color': cat.bgColor.toARGB32(),
        'fg_color': cat.fgColor.toARGB32(),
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
            icon: iconForKey(row['icon_key'] as String),
            bgColor: Color(row['bg_color'] as int),
            fgColor: Color(row['fg_color'] as int),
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
      'icon_key': keyForIcon(category.icon),
      'bg_color': category.bgColor.toARGB32(),
      'fg_color': category.fgColor.toARGB32(),
    });
  }

  Future<void> updateCategory(CategoryData category) async {
    final db = await database;
    await db.update(
      'categories',
      {
        'name': category.name,
        'type': category.type,
        'icon_key': keyForIcon(category.icon),
        'bg_color': category.bgColor.toARGB32(),
        'fg_color': category.fgColor.toARGB32(),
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
      await database;
    } finally {
      final tempFile = File(tempPath);
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
    }
  }

  Future<void> _copyDatabaseContents(Database source, Database target) async {
    await target.delete('transactions');
    await target.delete('wallets');
    await target.delete('categories');
    await target.delete('user_profile');

    final batch = target.batch();
    for (final table in const [
      'user_profile',
      'categories',
      'wallets',
      'transactions',
    ]) {
      final rows = await source.query(table);
      for (final row in rows) {
        batch.insert(table, row);
      }
    }
    await batch.commit(noResult: true);
  }

  Future<void> resetToSeedData() async {
    final db = await database;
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
