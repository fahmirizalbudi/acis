import 'package:flutter/services.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../data/wallet_dummy_data.dart';
import '../data/wallet_store.dart';
import '../theme/app_theme.dart';
import 'design_system.dart';

Future<void> showTransactionFormSheet({
  required BuildContext context,
  required WalletStore store,
  required bool isIncome,
  required ValueChanged<String> onSuccess,
}) async {
  final titleController = TextEditingController();
  final amountController = TextEditingController();
  final matchingCategories = store.categories
      .where(
        (c) =>
            c.type == (isIncome ? 'Pemasukan' : 'Pengeluaran') ||
            c.type == 'Umum',
      )
      .toList();
  var selectedCategoryId = matchingCategories.isNotEmpty
      ? matchingCategories.first.id
      : (store.categories.isNotEmpty ? store.categories.first.id : 'lainnya');
  var selectedWalletId = store.wallets.first.id;
  String? errorText;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surfaceWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadii.cardHero),
      ),
    ),
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setSheetState) {
          final bottomInset = MediaQuery.viewInsetsOf(context).bottom +
              MediaQuery.paddingOf(context).bottom;
          return Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              AppSpacing.xl + bottomInset,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _SheetHandle(),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    isIncome ? 'Catat Pemasukan' : 'Catat Pengeluaran',
                    style: AppTypography.sectionTitle(
                      MediaQuery.sizeOf(context).width,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _SheetInputField(
                    controller: titleController,
                    label: 'Keterangan',
                    hint: isIncome
                        ? 'Contoh: Bonus Proyek'
                        : 'Contoh: Makan Siang',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _SheetInputField(
                    controller: amountController,
                    label: 'Nominal (Rp)',
                    hint: 'Contoh: 50000',
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const Text('Kategori', style: AppTypography.itemTitle),
                  const SizedBox(height: AppSpacing.sm),
                  _SheetDropdown<String>(
                    value: selectedCategoryId,
                    items: matchingCategories.isNotEmpty
                        ? [
                            for (final cat in matchingCategories)
                              DropdownMenuItem<String>(
                                value: cat.id,
                                child: Text(cat.name),
                              ),
                          ]
                        : [
                            DropdownMenuItem<String>(
                              value: selectedCategoryId,
                              child: const Text('Umum'),
                            ),
                          ],
                    onChanged: (value) {
                      if (value != null) {
                        setSheetState(() => selectedCategoryId = value);
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const Text('Dompet', style: AppTypography.itemTitle),
                  const SizedBox(height: AppSpacing.sm),
                  _SheetDropdown<String>(
                    value: selectedWalletId,
                    items: [
                      for (final w in store.wallets)
                        DropdownMenuItem<String>(
                          value: w.id,
                          child: Text('${w.name} (Rp ${w.formattedBalance})'),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setSheetState(() => selectedWalletId = value);
                      }
                    },
                  ),
                  if (errorText != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      errorText!,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.amountRed,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  PrimaryPillButton(
                    label: isIncome ? 'Simpan Pemasukan' : 'Simpan Pengeluaran',
                    onTap: () async {
                      final title = titleController.text.trim();
                      final amount = int.tryParse(amountController.text) ?? 0;
                      if (title.isEmpty || amount <= 0) {
                        setSheetState(() {
                          errorText = 'Lengkapi keterangan dan nominal valid.';
                        });
                        return;
                      }
                      if (!isIncome) {
                        final wallet = store.walletById(selectedWalletId);
                        if (wallet != null && wallet.balanceValue < amount) {
                          setSheetState(() {
                            errorText =
                                'Saldo ${wallet.name} tidak mencukupi.';
                          });
                          return;
                        }
                      }
                      await store.addTransaction(
                        title: title,
                        categoryId: selectedCategoryId,
                        walletId: selectedWalletId,
                        amount: amount,
                        isIncome: isIncome,
                      );
                      if (sheetContext.mounted) {
                        Navigator.of(sheetContext).pop();
                      }
                      onSuccess(
                        '${isIncome ? 'Pemasukan' : 'Pengeluaran'} Rp ${WalletDummyData.formatIdr(amount)} disimpan',
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

Future<void> showTransferWalletSheet({
  required BuildContext context,
  required WalletStore store,
  required ValueChanged<String> onSuccess,
}) async {
  if (store.wallets.length < 2) return;
  final amountController = TextEditingController();
  var fromWalletId = store.wallets.first.id;
  var toWalletId = store.wallets[1].id;
  String? errorText;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surfaceWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadii.cardHero),
      ),
    ),
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setSheetState) {
          final bottomInset = MediaQuery.viewInsetsOf(context).bottom +
              MediaQuery.paddingOf(context).bottom;
          return Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              AppSpacing.xl + bottomInset,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _SheetHandle(),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Pindah Saldo Antar Dompet',
                    style: AppTypography.sectionTitle(
                      MediaQuery.sizeOf(context).width,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const Text('Dari Dompet', style: AppTypography.itemTitle),
                  const SizedBox(height: AppSpacing.sm),
                  _SheetDropdown<String>(
                    value: fromWalletId,
                    items: [
                      for (final w in store.wallets)
                        DropdownMenuItem<String>(
                          value: w.id,
                          child: Text('${w.name} (Rp ${w.formattedBalance})'),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setSheetState(() => fromWalletId = value);
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const Text('Ke Dompet', style: AppTypography.itemTitle),
                  const SizedBox(height: AppSpacing.sm),
                  _SheetDropdown<String>(
                    value: toWalletId,
                    items: [
                      for (final w in store.wallets)
                        DropdownMenuItem<String>(
                          value: w.id,
                          child: Text('${w.name} (Rp ${w.formattedBalance})'),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setSheetState(() => toWalletId = value);
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _SheetInputField(
                    controller: amountController,
                    label: 'Nominal Transfer (Rp)',
                    hint: 'Contoh: 100000',
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                  if (errorText != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      errorText!,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.amountRed,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  PrimaryPillButton(
                    label: 'Kirim Saldo',
                    onTap: () async {
                      final amount = int.tryParse(amountController.text) ?? 0;
                      if (fromWalletId == toWalletId) {
                        setSheetState(() {
                          errorText = 'Pilih dompet tujuan yang berbeda.';
                        });
                        return;
                      }
                      if (amount <= 0) {
                        setSheetState(() {
                          errorText = 'Masukkan nominal transfer yang valid.';
                        });
                        return;
                      }
                      final ok = await store.transferBetweenWallets(
                        fromWalletId: fromWalletId,
                        toWalletId: toWalletId,
                        amount: amount,
                      );
                      if (!ok) {
                        setSheetState(() {
                          errorText = 'Saldo dompet asal tidak mencukupi.';
                        });
                        return;
                      }
                      if (sheetContext.mounted) {
                        Navigator.of(sheetContext).pop();
                      }
                      onSuccess(
                        'Berhasil pindah Rp ${WalletDummyData.formatIdr(amount)}',
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

Future<void> showTopUpSheet({
  required BuildContext context,
  required WalletStore store,
  String? initialWalletId,
  required ValueChanged<String> onSuccess,
}) async {
  final amountController = TextEditingController(text: '100000');
  var selectedWalletId = initialWalletId ?? store.wallets.first.id;
  String? errorText;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surfaceWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadii.cardHero),
      ),
    ),
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setSheetState) {
          final bottomInset = MediaQuery.viewInsetsOf(context).bottom +
              MediaQuery.paddingOf(context).bottom;
          return Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              AppSpacing.xl + bottomInset,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _SheetHandle(),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Isi Saldo Dompet',
                    style: AppTypography.sectionTitle(
                      MediaQuery.sizeOf(context).width,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const Text('Pilih Dompet', style: AppTypography.itemTitle),
                  const SizedBox(height: AppSpacing.sm),
                  _SheetDropdown<String>(
                    value: selectedWalletId,
                    items: [
                      for (final w in store.wallets)
                        DropdownMenuItem<String>(
                          value: w.id,
                          child: Text(w.name),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setSheetState(() => selectedWalletId = value);
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _SheetInputField(
                    controller: amountController,
                    label: 'Nominal (Rp)',
                    hint: 'Contoh: 250000',
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final preset in [50000, 100000, 250000, 500000])
                        ActionChip(
                          label: Text('Rp ${WalletDummyData.formatIdr(preset)}'),
                          backgroundColor: AppColors.surfaceMuted,
                          side: const BorderSide(color: AppColors.borderInput),
                          onPressed: () {
                            amountController.text = preset.toString();
                          },
                        ),
                    ],
                  ),
                  if (errorText != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      errorText!,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.amountRed,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  PrimaryPillButton(
                    label: 'Konfirmasi Isi Saldo',
                    onTap: () async {
                      final amount = int.tryParse(amountController.text) ?? 0;
                      if (amount <= 0) {
                        setSheetState(() {
                          errorText = 'Masukkan nominal isi saldo yang valid.';
                        });
                        return;
                      }
                      await store.topUpWallet(
                        walletId: selectedWalletId,
                        amount: amount,
                      );
                      if (sheetContext.mounted) {
                        Navigator.of(sheetContext).pop();
                      }
                      onSuccess(
                        'Saldo bertambah Rp ${WalletDummyData.formatIdr(amount)}',
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

Future<void> showBudgetSheet({
  required BuildContext context,
  required WalletStore store,
  required ValueChanged<String> onSuccess,
}) async {
  final budgetController =
      TextEditingController(text: store.monthlyBudget.toString());
  String? errorText;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surfaceWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadii.cardHero),
      ),
    ),
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setSheetState) {
          final spent = store.currentMonthSpending;
          final budget = store.monthlyBudget;
          final ratio = budget > 0 ? (spent / budget).clamp(0.0, 1.0) : 0.0;
          final bottomInset = MediaQuery.viewInsetsOf(context).bottom +
              MediaQuery.paddingOf(context).bottom;

          return Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              AppSpacing.xl + bottomInset,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _SheetHandle(),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Anggaran Bulanan',
                    style: AppTypography.sectionTitle(
                      MediaQuery.sizeOf(context).width,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(AppRadii.innerBox),
                      border: AppBorders.subtle,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Terpakai Bulan Ini',
                              style: AppTypography.caption,
                            ),
                            Text(
                              '${(ratio * 100).round()}%',
                              style: AppTypography.itemAmount.copyWith(
                                fontSize: 13,
                                color: ratio > 0.85
                                    ? AppColors.amountRed
                                    : AppColors.accentDarkGreen,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                          child: LinearProgressIndicator(
                            value: ratio,
                            minHeight: 8,
                            backgroundColor: AppColors.borderLight,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              ratio > 0.85
                                  ? AppColors.amountRed
                                  : AppColors.accentOlive,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Rp ${WalletDummyData.formatIdr(spent)} dari Rp ${WalletDummyData.formatIdr(budget)}',
                          style: AppTypography.subtitle,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _SheetInputField(
                    controller: budgetController,
                    label: 'Batas Anggaran Baru (Rp)',
                    hint: 'Contoh: 5000000',
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                  if (errorText != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      errorText!,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.amountRed,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  PrimaryPillButton(
                    label: 'Simpan Anggaran',
                    onTap: () async {
                      final newBudget =
                          int.tryParse(budgetController.text) ?? 0;
                      if (newBudget <= 0) {
                        setSheetState(() {
                          errorText = 'Masukkan nominal anggaran yang valid.';
                        });
                        return;
                      }
                      await store.updateMonthlyBudget(newBudget);
                      if (sheetContext.mounted) {
                        Navigator.of(sheetContext).pop();
                      }
                      onSuccess(
                        'Anggaran diatur ke Rp ${WalletDummyData.formatIdr(newBudget)}',
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

Future<void> showAddWalletSheet({
  required BuildContext context,
  required WalletStore store,
  required ValueChanged<String> onSuccess,
}) async {
  const presets = [
    ('Bank Rakyat Indonesia', 'Rekening Bank', 'bri'),
    ('Bank Negara Indonesia', 'Rekening Bank', 'bni'),
    ('DANA', 'E-Wallet', 'dana'),
    ('OVO', 'E-Wallet', 'ovo'),
    ('ShopeePay', 'E-Wallet', 'shopeepay'),
  ];
  var selectedPresetIndex = 0;
  final accountController = TextEditingController(text: '•••• •••• 1234');
  final balanceController = TextEditingController(text: '500000');
  String? errorText;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surfaceWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadii.cardHero),
      ),
    ),
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setSheetState) {
          final bottomInset = MediaQuery.viewInsetsOf(context).bottom +
              MediaQuery.paddingOf(context).bottom;
          return Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              AppSpacing.xl + bottomInset,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _SheetHandle(),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Tambah Akun Dompet',
                    style: AppTypography.sectionTitle(
                      MediaQuery.sizeOf(context).width,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const Text('Bank / E-Wallet', style: AppTypography.itemTitle),
                  const SizedBox(height: AppSpacing.sm),
                  _SheetDropdown<int>(
                    value: selectedPresetIndex,
                    items: [
                      for (var i = 0; i < presets.length; i++)
                        DropdownMenuItem<int>(
                          value: i,
                          child: Text(presets[i].$1),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setSheetState(() => selectedPresetIndex = value);
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _SheetInputField(
                    controller: accountController,
                    label: 'Nomor Akun / Rekening',
                    hint: 'Contoh: •••• •••• 1234',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _SheetInputField(
                    controller: balanceController,
                    label: 'Saldo Awal (Rp)',
                    hint: 'Contoh: 500000',
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                  if (errorText != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      errorText!,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.amountRed,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  PrimaryPillButton(
                    label: 'Simpan Akun',
                    onTap: () async {
                      final account = accountController.text.trim();
                      final balance = int.tryParse(balanceController.text) ?? -1;
                      if (account.isEmpty || balance < 0) {
                        setSheetState(() {
                          errorText = 'Lengkapi nomor akun dan saldo awal.';
                        });
                        return;
                      }
                      final preset = presets[selectedPresetIndex];
                      await store.addWallet(
                        name: preset.$1,
                        accountMasked: account,
                        initialBalance: balance,
                        type: preset.$2,
                        logoSlug: preset.$3,
                      );
                      if (sheetContext.mounted) {
                        Navigator.of(sheetContext).pop();
                      }
                      onSuccess('${preset.$1} berhasil ditambahkan');
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

Future<void> showEditProfileSheet({
  required BuildContext context,
  required WalletStore store,
  required ValueChanged<String> onSuccess,
}) async {
  final nameController = TextEditingController(text: store.userProfile.name);
  final emailController = TextEditingController(text: store.userProfile.email);
  String? errorText;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surfaceWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadii.cardHero),
      ),
    ),
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setSheetState) {
          final bottomInset = MediaQuery.viewInsetsOf(context).bottom +
              MediaQuery.paddingOf(context).bottom;
          return Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              AppSpacing.xl + bottomInset,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _SheetHandle(),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Ubah Profil',
                    style: AppTypography.sectionTitle(
                      MediaQuery.sizeOf(context).width,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _SheetInputField(
                    controller: nameController,
                    label: 'Nama Lengkap',
                    hint: 'Masukkan nama lengkap',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _SheetInputField(
                    controller: emailController,
                    label: 'Email',
                    hint: 'Masukkan email',
                    keyboardType: TextInputType.emailAddress,
                  ),
                  if (errorText != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      errorText!,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.amountRed,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  PrimaryPillButton(
                    label: 'Simpan Perubahan',
                    onTap: () async {
                      final name = nameController.text.trim();
                      final email = emailController.text.trim();
                      if (name.isEmpty || email.isEmpty) {
                        setSheetState(() {
                          errorText = 'Nama dan email tidak boleh kosong.';
                        });
                        return;
                      }
                      await store.updateProfile(name: name, email: email);
                      if (sheetContext.mounted) {
                        Navigator.of(sheetContext).pop();
                      }
                      onSuccess('Profil berhasil diperbarui');
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

Future<void> showAddCategorySheet({
  required BuildContext context,
  required WalletStore store,
  required ValueChanged<String> onSuccess,
}) async {
  final nameController = TextEditingController();
  var selectedType = 'Pengeluaran';
  const iconOptions = [
    (
      'Makanan',
      HugeIcons.strokeRoundedRestaurant01,
      Color(0xFFFFF3EB),
      Color(0xFFE66A22),
    ),
    (
      'Listrik',
      HugeIcons.strokeRoundedFlash,
      AppColors.spendingBg,
      AppColors.spendingIcon,
    ),
    (
      'Belanja',
      HugeIcons.strokeRoundedShoppingBag01,
      AppColors.savedBg,
      AppColors.savedIcon,
    ),
    (
      'Tabungan',
      HugeIcons.strokeRoundedPiggyBank,
      AppColors.accentOliveTint,
      AppColors.accentOlive,
    ),
  ];
  var selectedIconIdx = 0;
  String? errorText;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surfaceWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadii.cardHero),
      ),
    ),
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setSheetState) {
          final bottomInset = MediaQuery.viewInsetsOf(context).bottom +
              MediaQuery.paddingOf(context).bottom;
          return Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              AppSpacing.xl + bottomInset,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _SheetHandle(),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Tambah Kategori',
                    style: AppTypography.sectionTitle(
                      MediaQuery.sizeOf(context).width,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _SheetInputField(
                    controller: nameController,
                    label: 'Nama Kategori',
                    hint: 'Contoh: Kesehatan',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const Text('Jenis', style: AppTypography.itemTitle),
                  const SizedBox(height: AppSpacing.sm),
                  _SheetDropdown<String>(
                    value: selectedType,
                    items: const [
                      DropdownMenuItem(
                        value: 'Pengeluaran',
                        child: Text('Pengeluaran'),
                      ),
                      DropdownMenuItem(
                        value: 'Pemasukan',
                        child: Text('Pemasukan'),
                      ),
                      DropdownMenuItem(value: 'Umum', child: Text('Umum')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setSheetState(() => selectedType = value);
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const Text('Pilih Ikon', style: AppTypography.itemTitle),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      for (var i = 0; i < iconOptions.length; i++) ...[
                        if (i > 0) const SizedBox(width: AppSpacing.sm),
                        GestureDetector(
                          onTap: () => setSheetState(() => selectedIconIdx = i),
                          child: Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: iconOptions[i].$3,
                              borderRadius: BorderRadius.circular(
                                AppRadii.iconBadge,
                              ),
                              border: Border.all(
                                color: selectedIconIdx == i
                                    ? AppColors.accentOlive
                                    : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: HugeIcon(
                              icon: iconOptions[i].$2,
                              size: 20,
                              color: iconOptions[i].$4,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (errorText != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      errorText!,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.amountRed,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  PrimaryPillButton(
                    label: 'Simpan Kategori',
                    onTap: () async {
                      final name = nameController.text.trim();
                      if (name.isEmpty) {
                        setSheetState(() {
                          errorText = 'Nama kategori tidak boleh kosong.';
                        });
                        return;
                      }
                      final option = iconOptions[selectedIconIdx];
                      await store.addCategory(
                        name: name,
                        type: selectedType,
                        icon: option.$2,
                        bgColor: option.$3,
                        fgColor: option.$4,
                      );
                      if (sheetContext.mounted) {
                        Navigator.of(sheetContext).pop();
                      }
                      onSuccess('Kategori "$name" ditambahkan');
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

Future<void> showTransactionDetailSheet({
  required BuildContext context,
  required WalletStore store,
  required WalletTransactionData tx,
  required ValueChanged<String> onDeleted,
}) async {
  final category = store.categoryById(tx.categoryId);
  final wallet = store.walletById(tx.walletId);

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surfaceWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadii.cardHero),
      ),
    ),
    builder: (sheetContext) {
      final bottomInset = MediaQuery.paddingOf(context).bottom;
      return Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.md,
          AppSpacing.xl,
          AppSpacing.xl + bottomInset,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _SheetHandle(),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: category.bgColor,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: HugeIcon(
                    icon: category.icon,
                    size: 22,
                    color: category.fgColor,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tx.title,
                        style: AppTypography.sectionTitle(
                          MediaQuery.sizeOf(context).width,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${tx.dateGroup} – ${tx.timeLabel}',
                        style: AppTypography.subtitle,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(AppRadii.innerBox),
                border: AppBorders.subtle,
              ),
              child: Column(
                children: [
                  _DetailRow(label: 'Nominal', value: tx.formattedAmount),
                  const SizedBox(height: AppSpacing.sm),
                  _DetailRow(label: 'Kategori', value: category.name),
                  const SizedBox(height: AppSpacing.sm),
                  _DetailRow(
                    label: 'Dompet',
                    value: wallet?.name ?? '-',
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _DetailRow(label: 'Status', value: tx.status),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton(
              onPressed: () async {
                await store.deleteTransaction(tx.id);
                if (sheetContext.mounted) {
                  Navigator.of(sheetContext).pop();
                }
                onDeleted('Transaksi "${tx.title}" dihapus');
              },
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, AppSizes.tapTarget),
                side: const BorderSide(color: AppColors.amountRed),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
              ),
              child: Text(
                'Hapus Transaksi',
                style: AppTypography.buttonLabel.copyWith(
                  color: AppColors.amountRed,
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

Future<void> showScanQrisSheet({
  required BuildContext context,
  required WalletStore store,
  required ValueChanged<String> onSuccess,
}) async {
  final merchantController = TextEditingController();
  final amountController = TextEditingController();
  var selectedWalletId = store.wallets.first.id;
  String? errorText;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surfaceWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadii.cardHero),
      ),
    ),
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setSheetState) {
          final bottomInset = MediaQuery.viewInsetsOf(context).bottom +
              MediaQuery.paddingOf(context).bottom;
          return Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              AppSpacing.xl + bottomInset,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _SheetHandle(),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Pembayaran QRIS',
                    style: AppTypography.sectionTitle(
                      MediaQuery.sizeOf(context).width,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _SheetInputField(
                    controller: merchantController,
                    label: 'Nama Merchant',
                    hint: 'Contoh: Warung Kopi Nusantara',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _SheetInputField(
                    controller: amountController,
                    label: 'Nominal Bayar (Rp)',
                    hint: 'Contoh: 35000',
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const Text('Sumber Dana', style: AppTypography.itemTitle),
                  const SizedBox(height: AppSpacing.sm),
                  _SheetDropdown<String>(
                    value: selectedWalletId,
                    items: [
                      for (final w in store.wallets)
                        DropdownMenuItem<String>(
                          value: w.id,
                          child: Text('${w.name} (Rp ${w.formattedBalance})'),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setSheetState(() => selectedWalletId = value);
                      }
                    },
                  ),
                  if (errorText != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      errorText!,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.amountRed,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  PrimaryPillButton(
                    label: 'Bayar Sekarang',
                    onTap: () async {
                      final merchant = merchantController.text.trim();
                      final amount = int.tryParse(amountController.text) ?? 0;
                      if (merchant.isEmpty || amount <= 0) {
                        setSheetState(() {
                          errorText = 'Lengkapi nama merchant dan nominal.';
                        });
                        return;
                      }
                      final wallet = store.walletById(selectedWalletId);
                      if (wallet != null && wallet.balanceValue < amount) {
                        setSheetState(() {
                          errorText = 'Saldo ${wallet.name} tidak mencukupi.';
                        });
                        return;
                      }
                      await store.addTransaction(
                        title: merchant,
                        categoryId: 'belanja',
                        walletId: selectedWalletId,
                        amount: amount,
                        isIncome: false,
                      );
                      if (sheetContext.mounted) {
                        Navigator.of(sheetContext).pop();
                      }
                      onSuccess(
                        'Pembayaran QRIS ke $merchant Rp ${WalletDummyData.formatIdr(amount)} berhasil',
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 36,
        height: 4,
        decoration: BoxDecoration(
          color: AppColors.borderInput,
          borderRadius: BorderRadius.circular(AppRadii.pill),
        ),
      ),
    );
  }
}

class _SheetInputField extends StatelessWidget {
  const _SheetInputField({
    required this.controller,
    required this.label,
    required this.hint,
    this.keyboardType,
    this.inputFormatters,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.itemTitle),
        const SizedBox(height: AppSpacing.sm),
        Container(
          constraints: const BoxConstraints(minHeight: AppSizes.tapTarget),
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(AppRadii.pill),
            border: AppBorders.input,
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
            style: const TextStyle(
              fontSize: 13.5,
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(
                fontSize: 13.5,
                color: AppColors.textMuted,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SheetDropdown<T> extends StatelessWidget {
  const _SheetDropdown({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: AppSizes.tapTarget),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: AppBorders.input,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          dropdownColor: AppColors.surfaceWhite,
          borderRadius: BorderRadius.circular(AppRadii.innerBox),
          icon: const HugeIcon(
            icon: HugeIcons.strokeRoundedArrowDown01,
            size: 18,
            color: AppColors.textSecondary,
          ),
          style: AppTypography.itemTitle.copyWith(fontSize: 13.5),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTypography.subtitle),
        Text(value, style: AppTypography.itemTitle),
      ],
    );
  }
}
