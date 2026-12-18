import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import 'wallet_database.dart';
import 'wallet_dummy_data.dart';

class WalletStore extends ChangeNotifier {
  WalletStore({WalletDatabase? database})
      : _db = database ?? WalletDatabase.instance;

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
  bool _isInitialized = false;

  bool get hasProfile => _hasProfile;
  UserProfileData get userProfile => _userProfile;
  int get monthlyBudget => _monthlyBudget;
  String get lastBackupText => _lastBackupText;
  List<CategoryData> get categories => List.unmodifiable(_categories);
  List<ConnectedWalletData> get wallets => List.unmodifiable(_wallets);
  List<WalletTransactionData> get transactions =>
      List.unmodifiable(_transactions);
  bool get isInitialized => _isInitialized;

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
    notifyListeners();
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
    required List<List<dynamic>> icon,
    required Color bgColor,
    required Color fgColor,
  }) async {
    final category = CategoryData(
      id: 'cat-${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      type: type,
      icon: icon,
      bgColor: bgColor,
      fgColor: fgColor,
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
