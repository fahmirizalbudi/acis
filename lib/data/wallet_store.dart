import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import 'debt_models.dart';
import 'wallet_database.dart';
import 'wallet_dummy_data.dart';

class StreakMilestone {
  const StreakMilestone({required this.days, required this.title});

  final int days;
  final String title;
}

class WalletStore extends ChangeNotifier {
  WalletStore({WalletDatabase? database})
      : _db = database ?? WalletDatabase.instance;

  static const List<StreakMilestone> streakMilestones = [
    StreakMilestone(days: 3, title: 'Getting Started'),
    StreakMilestone(days: 7, title: 'One Week Strong'),
    StreakMilestone(days: 14, title: 'Consistent Saver'),
    StreakMilestone(days: 30, title: 'Financial Discipline'),
    StreakMilestone(days: 60, title: 'Money Master'),
    StreakMilestone(days: 100, title: 'Financial Legend'),
    StreakMilestone(days: 365, title: 'Year of Discipline'),
  ];

  final WalletDatabase _db;

  bool _hasProfile = false;
  UserProfileData _userProfile = const UserProfileData(
    name: '',
    email: '',
    initials: '',
    avatarUrl: WalletDummyData.defaultAvatarUrl,
  );
  int _monthlyBudget = 5000000;
  String _lastBackupText = 'Belum pernah dibackup';
  List<CategoryData> _categories = [];
  List<ConnectedWalletData> _wallets = [];
  List<WalletTransactionData> _transactions = [];
  List<DebtRecordData> _debtRecords = [];
  Set<String> _streakDays = {};
  int _longestStreak = 0;
  Set<int> _unlockedMilestones = {};
  bool _isInitialized = false;

  bool get hasProfile => _hasProfile;
  UserProfileData get userProfile => _userProfile;
  int get monthlyBudget => _monthlyBudget;
  String get lastBackupText => _lastBackupText;
  List<CategoryData> get categories => List.unmodifiable(_categories);
  List<ConnectedWalletData> get wallets => List.unmodifiable(_wallets);
  List<WalletTransactionData> get transactions =>
      List.unmodifiable(_transactions);
  List<DebtRecordData> get debtRecords => List.unmodifiable(_debtRecords);
  int get totalOutstandingDebt => _debtRecords
      .where((r) => r.type == DebtType.debt)
      .fold(0, (sum, r) => sum + r.remainingAmount);
  int get totalOutstandingReceivables => _debtRecords
      .where((r) => r.type == DebtType.receivable)
      .fold(0, (sum, r) => sum + r.remainingAmount);
  int get activeDebtCount => _debtRecords
      .where((r) => r.type == DebtType.debt && r.remainingAmount > 0)
      .length;
  int get activeReceivableCount => _debtRecords
      .where((r) => r.type == DebtType.receivable && r.remainingAmount > 0)
      .length;
  Set<String> get streakDays => Set.unmodifiable(_streakDays);
  int get totalActiveDays => _streakDays.length;
  Set<int> get unlockedMilestones => Set.unmodifiable(_unlockedMilestones);
  bool get isInitialized => _isInitialized;

  static String dateKeyFor(DateTime date) {
    final local = date.toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  bool get hasStreakActivityToday => _streakDays.contains(dateKeyFor(DateTime.now()));

  int get currentStreak {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    DateTime cursor;
    if (_streakDays.contains(dateKeyFor(today))) {
      cursor = today;
    } else if (_streakDays.contains(dateKeyFor(yesterday))) {
      cursor = yesterday;
    } else {
      return 0;
    }
    var count = 0;
    while (_streakDays.contains(dateKeyFor(cursor))) {
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }

  int get longestStreak =>
      _longestStreak > currentStreak ? _longestStreak : currentStreak;

  List<({String label, bool isActive, bool isToday})> get weeklyStreakOverview {
    const dayLabels = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final monday = today.subtract(Duration(days: today.weekday - 1));
    return List.generate(7, (index) {
      final day = monday.add(Duration(days: index));
      final key = dateKeyFor(day);
      return (
        label: dayLabels[index],
        isActive: _streakDays.contains(key),
        isToday: day == today,
      );
    });
  }

  int get availableMainBalance => totalCombinedBalance;

  int get totalCombinedBalance =>
      _wallets.fold(0, (sum, w) => sum + w.balanceValue);

  int get activeReferenceMonth {
    if (_transactions.isEmpty) return DateTime.now().month;
    return _transactions.first.month;
  }

  int get activeReferenceYear {
    if (_transactions.isEmpty) return DateTime.now().year;
    return _transactions.first.year;
  }

  int get currentMonthIncome {
    final m = activeReferenceMonth;
    final y = activeReferenceYear;
    return _transactions
        .where((t) => t.month == m && t.year == y && t.isIncome)
        .fold(0, (sum, t) => sum + t.amountValue);
  }

  int get currentMonthSpending {
    final m = activeReferenceMonth;
    final y = activeReferenceYear;
    return _transactions
        .where(
          (t) =>
              t.month == m &&
              t.year == y &&
              !t.isIncome &&
              t.status != 'Transfer',
        )
        .fold(0, (sum, t) => sum + t.amountValue);
  }

  CategoryData categoryById(String id) {
    final found = _categories.where((cat) => cat.id == id);
    if (found.isNotEmpty) return found.first;
    if (_categories.isNotEmpty) return _categories.first;
    return WalletDummyData.categories.last;
  }

  ConnectedWalletData? walletById(String id) {
    final found = _wallets.where((w) => w.id == id);
    if (found.isNotEmpty) return found.first;
    if (_wallets.isNotEmpty) return _wallets.first;
    return null;
  }

  Future<void> init() async {
    if (_isInitialized) return;
    await reloadFromDatabase();
    _isInitialized = true;
  }

  Future<void> reloadFromDatabase() async {
    final profileRow = await _db.loadProfile();
    if (profileRow != null) {
      _hasProfile = true;
      _userProfile = UserProfileData(
        name: profileRow['name'] as String,
        email: profileRow['email'] as String,
        initials: profileRow['initials'] as String,
        avatarUrl: profileRow['avatar_url'] as String,
      );
      _monthlyBudget = profileRow['monthly_budget'] as int;
      _lastBackupText = profileRow['last_backup_at'] as String;
    } else {
      _hasProfile = false;
    }
    _categories = await _db.loadCategories();
    _wallets = await _db.loadWallets();
    _transactions = await _db.loadTransactions();
    _debtRecords = await _db.loadDebtRecords();
    _streakDays = await _db.loadStreakDays();
    final meta = await _db.loadStreakMeta();
    _longestStreak = meta.$1;
    _unlockedMilestones = meta.$2;
    notifyListeners();
  }

  Future<void> createProfile({
    required String name,
    required String email,
    String? avatarUrl,
  }) async {
    final trimmedName = name.trim();
    final trimmedEmail = email.trim();
    final initials = _computeInitials(trimmedName);
    final resolvedAvatar = (avatarUrl != null && avatarUrl.trim().isNotEmpty)
        ? avatarUrl.trim()
        : WalletDummyData.defaultAvatarUrl;
    await _db.insertProfile(
      name: trimmedName,
      email: trimmedEmail,
      initials: initials,
      avatarUrl: resolvedAvatar,
    );
    _hasProfile = true;
    _userProfile = UserProfileData(
      name: trimmedName,
      email: trimmedEmail,
      initials: initials,
      avatarUrl: resolvedAvatar,
    );
    _monthlyBudget = 5000000;
    _lastBackupText = 'Belum pernah dibackup';
    notifyListeners();
  }

  Future<void> addTransaction({
    required String title,
    required String categoryId,
    required String walletId,
    required int amount,
    required bool isIncome,
  }) async {
    final now = DateTime.now();
    final id = 'tx-${now.microsecondsSinceEpoch}';
    final timeLabel =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} WIB';
    const shortMonths = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final dateGroup =
        'Hari Ini – ${now.day} ${shortMonths[now.month]} ${now.year}';

    final tx = WalletTransactionData(
      id: id,
      title: title,
      categoryId: categoryId,
      walletId: walletId,
      dateGroup: dateGroup,
      timeLabel: timeLabel,
      amountValue: amount,
      isIncome: isIncome,
      status: isIncome ? 'Masuk' : 'Keluar',
      month: now.month,
      year: now.year,
    );

    await _db.insertTransaction(tx, now.millisecondsSinceEpoch);

    final walletIndex = _wallets.indexWhere((w) => w.id == walletId);
    if (walletIndex != -1) {
      final wallet = _wallets[walletIndex];
      final updatedBalance = isIncome
          ? wallet.balanceValue + amount
          : (wallet.balanceValue - amount).clamp(0, 1 << 60);
      await _db.updateWalletBalance(wallet.id, updatedBalance);
      _wallets[walletIndex] = ConnectedWalletData(
        id: wallet.id,
        name: wallet.name,
        accountMasked: wallet.accountMasked,
        balanceValue: updatedBalance,
        type: wallet.type,
        logoSlug: wallet.logoSlug,
      );
    }

    _transactions = [tx, ..._transactions];
    await _recordStreakForDate(now);
    notifyListeners();
  }

  Future<void> recordStreakActivityForDate(DateTime date) async {
    await _recordStreakForDate(date);
    notifyListeners();
  }

  Future<void> _recordStreakForDate(DateTime date) async {
    final key = dateKeyFor(date);
    if (!_streakDays.contains(key)) {
      await _db.insertStreakDay(key);
      _streakDays = {..._streakDays, key};
    }

    final maxRun = _computeMaxConsecutiveRun(_streakDays);
    if (maxRun > _longestStreak) {
      _longestStreak = maxRun;
    }

    final updatedUnlocked = {..._unlockedMilestones};
    for (final milestone in streakMilestones) {
      if (_longestStreak >= milestone.days) {
        updatedUnlocked.add(milestone.days);
      }
    }
    _unlockedMilestones = updatedUnlocked;
    await _db.saveStreakMeta(
      longestStreak: _longestStreak,
      unlockedMilestones: _unlockedMilestones,
    );
  }

  int _computeMaxConsecutiveRun(Set<String> keys) {
    if (keys.isEmpty) return 0;
    final parsed = keys
        .map((k) {
          final parts = k.split('-');
          if (parts.length != 3) return null;
          final y = int.tryParse(parts[0]);
          final m = int.tryParse(parts[1]);
          final d = int.tryParse(parts[2]);
          if (y == null || m == null || d == null) return null;
          return DateTime(y, m, d);
        })
        .whereType<DateTime>()
        .toList()
      ..sort();
    if (parsed.isEmpty) return 0;

    var maxRun = 1;
    var currentRun = 1;
    for (var i = 1; i < parsed.length; i++) {
      final prev = parsed[i - 1];
      final curr = parsed[i];
      if (curr.difference(prev).inDays == 1) {
        currentRun++;
        if (currentRun > maxRun) maxRun = currentRun;
      } else if (curr != prev) {
        currentRun = 1;
      }
    }
    return maxRun;
  }

  Future<void> deleteTransaction(String txId) async {
    final index = _transactions.indexWhere((t) => t.id == txId);
    if (index == -1) return;
    final tx = _transactions[index];

    await _db.deleteTransaction(txId);

    final walletIndex = _wallets.indexWhere((w) => w.id == tx.walletId);
    if (walletIndex != -1) {
      final wallet = _wallets[walletIndex];
      final revertedBalance = tx.isIncome
          ? (wallet.balanceValue - tx.amountValue).clamp(0, 1 << 60)
          : wallet.balanceValue + tx.amountValue;
      await _db.updateWalletBalance(wallet.id, revertedBalance);
      _wallets[walletIndex] = ConnectedWalletData(
        id: wallet.id,
        name: wallet.name,
        accountMasked: wallet.accountMasked,
        balanceValue: revertedBalance,
        type: wallet.type,
        logoSlug: wallet.logoSlug,
      );
    }

    _transactions.removeAt(index);
    notifyListeners();
  }

  Future<bool> transferBetweenWallets({
    required String fromWalletId,
    required String toWalletId,
    required int amount,
  }) async {
    if (fromWalletId == toWalletId || amount <= 0) return false;
    final fromIdx = _wallets.indexWhere((w) => w.id == fromWalletId);
    final toIdx = _wallets.indexWhere((w) => w.id == toWalletId);
    if (fromIdx == -1 || toIdx == -1) return false;

    final fromWallet = _wallets[fromIdx];
    final toWallet = _wallets[toIdx];
    if (fromWallet.balanceValue < amount) return false;

    final newFromBalance = fromWallet.balanceValue - amount;
    final newToBalance = toWallet.balanceValue + amount;

    await _db.updateWalletBalance(fromWallet.id, newFromBalance);
    await _db.updateWalletBalance(toWallet.id, newToBalance);

    _wallets[fromIdx] = ConnectedWalletData(
      id: fromWallet.id,
      name: fromWallet.name,
      accountMasked: fromWallet.accountMasked,
      balanceValue: newFromBalance,
      type: fromWallet.type,
      logoSlug: fromWallet.logoSlug,
    );
    _wallets[toIdx] = ConnectedWalletData(
      id: toWallet.id,
      name: toWallet.name,
      accountMasked: toWallet.accountMasked,
      balanceValue: newToBalance,
      type: toWallet.type,
      logoSlug: toWallet.logoSlug,
    );

    final now = DateTime.now();
    final timeLabel =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} WIB';
    const shortMonths = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final tx = WalletTransactionData(
      id: 'tx-${now.microsecondsSinceEpoch}',
      title: 'Pindah ke ${toWallet.name}',
      categoryId: 'lainnya',
      walletId: fromWallet.id,
      dateGroup:
          'Hari Ini – ${now.day} ${shortMonths[now.month]} ${now.year}',
      timeLabel: timeLabel,
      amountValue: amount,
      isIncome: false,
      status: 'Transfer',
      month: now.month,
      year: now.year,
    );
    await _db.insertTransaction(tx, now.millisecondsSinceEpoch);
    _transactions = [tx, ..._transactions];

    notifyListeners();
    return true;
  }

  Future<void> topUpWallet({
    required String walletId,
    required int amount,
  }) async {
    final wallet = walletById(walletId);
    if (wallet == null) return;
    await addTransaction(
      title: 'Isi Saldo ${wallet.name}',
      categoryId: 'gaji',
      walletId: wallet.id,
      amount: amount,
      isIncome: true,
    );
  }

  Future<void> addWallet({
    required String name,
    required String accountMasked,
    required int initialBalance,
    required String type,
    String? logoSlug,
  }) async {
    final wallet = ConnectedWalletData(
      id: 'w-${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      accountMasked: accountMasked,
      balanceValue: initialBalance,
      type: type,
      logoSlug: logoSlug,
    );
    await _db.insertWallet(wallet);
    _wallets = [..._wallets, wallet];
    notifyListeners();
  }

  Future<void> updateWallet(ConnectedWalletData updated) async {
    await _db.updateWallet(updated);
    final idx = _wallets.indexWhere((w) => w.id == updated.id);
    if (idx != -1) {
      _wallets[idx] = updated;
      notifyListeners();
    }
  }

  Future<void> deleteWallet(String walletId) async {
    await _db.deleteWallet(walletId);
    _wallets = _wallets.where((w) => w.id != walletId).toList();
    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    String? avatarUrl,
  }) async {
    final trimmedName = name.trim();
    final trimmedEmail = email.trim();
    final initials = _computeInitials(trimmedName);
    final resolvedAvatar = (avatarUrl != null && avatarUrl.trim().isNotEmpty)
        ? avatarUrl.trim()
        : _userProfile.avatarUrl;

    await _db.updateProfile(
      name: trimmedName,
      email: trimmedEmail,
      initials: initials,
      avatarUrl: resolvedAvatar,
    );
    _userProfile = UserProfileData(
      name: trimmedName,
      email: trimmedEmail,
      initials: initials,
      avatarUrl: resolvedAvatar,
    );
    notifyListeners();
  }

  Future<void> addCategory({
    required String name,
    required String type,
    required String emoji,
  }) async {
    final category = CategoryData(
      id: 'cat-${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      type: type,
      emoji: emoji,
    );
    await _db.insertCategory(category);
    _categories = [..._categories, category];
    notifyListeners();
  }

  Future<void> updateCategory(CategoryData updated) async {
    await _db.updateCategory(updated);
    final idx = _categories.indexWhere((c) => c.id == updated.id);
    if (idx != -1) {
      _categories[idx] = updated;
      notifyListeners();
    }
  }

  Future<void> deleteCategory(String categoryId) async {
    await _db.deleteCategory(categoryId);
    _categories = _categories.where((c) => c.id != categoryId).toList();
    notifyListeners();
  }

  Future<void> updateMonthlyBudget(int budget) async {
    await _db.updateMonthlyBudget(budget);
    _monthlyBudget = budget;
    notifyListeners();
  }

  Future<void> recordBackup() async {
    final now = DateTime.now();
    final hours = now.hour.toString().padLeft(2, '0');
    final minutes = now.minute.toString().padLeft(2, '0');
    final text = 'Terakhir dibackup: Baru saja, $hours:$minutes WIB';
    await _db.updateLastBackup(text);
    _lastBackupText = text;
    notifyListeners();
  }

  Future<Uint8List> exportBackupBytes() => _db.exportDatabaseBytes();

  Future<void> restoreFromBackupBytes(Uint8List bytes) async {
    await _db.restoreFromDatabaseBytes(bytes);
    await reloadFromDatabase();
  }

  Future<void> addDebtRecord({
    required DebtType type,
    required String personName,
    required int originalAmount,
    String note = '',
    DateTime? dueDate,
  }) async {
    final now = DateTime.now();
    final record = DebtRecordData(
      id: 'debt-${now.microsecondsSinceEpoch}',
      type: type,
      personName: personName.trim(),
      originalAmount: originalAmount,
      note: note.trim(),
      createdAtMs: now.millisecondsSinceEpoch,
      dueDateMs: dueDate?.millisecondsSinceEpoch,
    );
    await _db.insertDebtRecord(record);
    _debtRecords = [record, ..._debtRecords];
    notifyListeners();
  }

  Future<void> updateDebtRecord(DebtRecordData updated) async {
    await _db.updateDebtRecord(updated);
    final idx = _debtRecords.indexWhere((r) => r.id == updated.id);
    if (idx != -1) {
      _debtRecords[idx] = updated;
      notifyListeners();
    }
  }

  Future<void> deleteDebtRecord(String recordId) async {
    await _db.deleteDebtRecord(recordId);
    _debtRecords = _debtRecords.where((r) => r.id != recordId).toList();
    notifyListeners();
  }

  Future<bool> recordDebtPayment({
    required String recordId,
    required int amount,
    String note = '',
  }) async {
    final idx = _debtRecords.indexWhere((r) => r.id == recordId);
    if (idx == -1) return false;
    final record = _debtRecords[idx];
    if (amount <= 0 ||
        record.remainingAmount == 0 ||
        amount > record.remainingAmount) {
      return false;
    }
    final now = DateTime.now();
    final payment = DebtPaymentData(
      id: 'pay-${now.microsecondsSinceEpoch}',
      recordId: recordId,
      amount: amount,
      note: note.trim(),
      paidAtMs: now.millisecondsSinceEpoch,
    );
    await _db.insertDebtPayment(payment);
    _debtRecords[idx] = record.copyWith(
      payments: [payment, ...record.payments],
    );
    notifyListeners();
    return true;
  }

  Future<void> restoreDefaultData() async {
    await _db.resetToSeedData();
    await reloadFromDatabase();
  }

  String _computeInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'U';
    if (parts.length >= 2 && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name
        .trim()
        .substring(0, name.trim().length >= 2 ? 2 : 1)
        .toUpperCase();
  }
}
