import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:idn_finlogos/idn_finlogos.dart';
import 'package:material_ui/material_ui.dart';

import '../data/wallet_dummy_data.dart';
import '../data/wallet_store.dart';
import '../theme/app_theme.dart';
import 'custom_marks.dart';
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
                          side: BorderSide.none,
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

class _WalletPresetOption {
  const _WalletPresetOption({
    required this.name,
    required this.type,
    required this.logoSlug,
  });

  final String name;
  final String type;
  final String? logoSlug;
}

List<_WalletPresetOption> _allWalletPresets() {
  final banks = IdnFinLogos.byCategory('bank-logo').map(
    (logo) => _WalletPresetOption(
      name: logo.name,
      type: 'Rekening Bank',
      logoSlug: logo.slug,
    ),
  );
  final ewallets = IdnFinLogos.byCategory('e-wallet').map(
    (logo) => _WalletPresetOption(
      name: logo.name,
      type: 'E-Wallet',
      logoSlug: logo.slug,
    ),
  );
  return [
    const _WalletPresetOption(
      name: 'Uang Tunai',
      type: 'Tunai',
      logoSlug: null,
    ),
    ...ewallets,
    ...banks,
  ];
}

Future<void> showAddWalletSheet({
  required BuildContext context,
  required WalletStore store,
  required ValueChanged<String> onSuccess,
}) =>
    showWalletFormSheet(
      context: context,
      store: store,
      onSuccess: onSuccess,
    );

Future<void> showWalletFormSheet({
  required BuildContext context,
  required WalletStore store,
  ConnectedWalletData? existingWallet,
  required ValueChanged<String> onSuccess,
}) async {
  final isEditing = existingWallet != null;
  final allPresets = _allWalletPresets();

  var selectedSlug = existingWallet?.logoSlug;
  var selectedType = existingWallet?.type ?? 'Tunai';
  final nameController = TextEditingController(
    text: existingWallet?.name ?? 'Uang Tunai',
  );
  final accountController = TextEditingController(
    text: existingWallet?.accountMasked ?? 'Kas Tunai – Dompet Fisik',
  );
  final balanceController = TextEditingController(
    text: (existingWallet?.balanceValue ?? 0).toString(),
  );
  final searchController = TextEditingController();
  var searchQuery = '';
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
          final filteredPresets = searchQuery.isEmpty
              ? allPresets
              : allPresets
                  .where(
                    (p) =>
                        p.name.toLowerCase().contains(searchQuery) ||
                        p.type.toLowerCase().contains(searchQuery),
                  )
                  .toList();

          return ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.88,
            ),
            child: Padding(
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
                      isEditing ? 'Edit Dompet' : 'Tambah Akun Dompet',
                      style: AppTypography.sectionTitle(
                        MediaQuery.sizeOf(context).width,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Pilih Bank / E-Wallet (${allPresets.length} opsi)',
                      style: AppTypography.itemTitle,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      constraints: const BoxConstraints(
                        minHeight: AppSizes.tapTarget,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceMuted,
                        borderRadius: BorderRadius.circular(AppRadii.innerBox),
                      ),
                      child: TextField(
                        controller: searchController,
                        onChanged: (val) => setSheetState(
                          () => searchQuery = val.trim().toLowerCase(),
                        ),
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: AppColors.textPrimary,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Cari BCA, BRI, DANA, OVO, GoPay...',
                          hintStyle: TextStyle(
                            fontSize: 13,
                            color: AppColors.textMuted,
                          ),
                          prefixIcon: Padding(
                            padding: EdgeInsets.only(
                              left: 14,
                              right: AppSpacing.sm,
                            ),
                            child: HugeIcon(
                              icon: HugeIcons.strokeRoundedSearch01,
                              size: 18,
                              color: AppColors.textMuted,
                            ),
                          ),
                          prefixIconConstraints: BoxConstraints(
                            minWidth: 40,
                            minHeight: AppSizes.tapTarget,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.md,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SizedBox(
                      height: 156,
                      child: Material(
                        color: AppColors.surfaceMuted,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppRadii.innerBox),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: filteredPresets.isEmpty
                            ? const Center(
                                child: Text(
                                  'Bank / e-wallet tidak ditemukan',
                                  style: AppTypography.subtitle,
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.all(AppSpacing.xs),
                                itemCount: filteredPresets.length,
                                itemBuilder: (context, index) {
                                  final preset = filteredPresets[index];
                                  final isSelected =
                                      preset.logoSlug == selectedSlug &&
                                          (preset.logoSlug != null ||
                                              nameController.text ==
                                                  preset.name);
                                  final logo = preset.logoSlug != null
                                      ? IdnFinLogos.get(preset.logoSlug!)
                                      : null;

                                  return ListTile(
                                    dense: true,
                                    selected: isSelected,
                                    selectedTileColor:
                                        AppColors.accentOliveTint,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        AppRadii.listTile,
                                      ),
                                    ),
                                    leading: SizedBox(
                                      width: 40,
                                      height: 30,
                                      child: Center(
                                        child: logo != null
                                            ? SvgPicture.asset(
                                                logo.assetPath,
                                                width: 38,
                                                height: 28,
                                                fit: BoxFit.contain,
                                              )
                                            : const HugeIcon(
                                                icon: HugeIcons
                                                    .strokeRoundedWallet01,
                                                size: 20,
                                                color: AppColors.accentOlive,
                                              ),
                                      ),
                                    ),
                                    title: Text(
                                      preset.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.itemTitle.copyWith(
                                        fontSize: 13,
                                      ),
                                    ),
                                    subtitle: Text(
                                      preset.type,
                                      style: AppTypography.caption,
                                    ),
                                    onTap: () {
                                      setSheetState(() {
                                        selectedSlug = preset.logoSlug;
                                        selectedType = preset.type;
                                        nameController.text = preset.name;
                                        if (preset.logoSlug == null &&
                                            accountController.text.isEmpty) {
                                          accountController.text =
                                              'Kas Tunai – Dompet Fisik';
                                        }
                                      });
                                    },
                                  );
                                },
                              ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _SheetInputField(
                      controller: nameController,
                      label: 'Nama Dompet',
                      hint: 'Contoh: Bank Central Asia',
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _SheetInputField(
                      controller: accountController,
                      label: 'Nomor Akun / Keterangan',
                      hint: 'Contoh: •••• •••• 1234',
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _SheetInputField(
                      controller: balanceController,
                      label: isEditing ? 'Saldo (Rp)' : 'Saldo Awal (Rp)',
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
                      label: isEditing ? 'Simpan Perubahan' : 'Simpan Akun',
                      onTap: () async {
                        final name = nameController.text.trim();
                        final account = accountController.text.trim();
                        final balance =
                            int.tryParse(balanceController.text) ?? -1;
                        if (name.isEmpty || account.isEmpty || balance < 0) {
                          setSheetState(() {
                            errorText =
                                'Lengkapi nama, nomor akun, dan saldo valid.';
                          });
                          return;
                        }
                        if (isEditing) {
                          await store.updateWallet(
                            ConnectedWalletData(
                              id: existingWallet.id,
                              name: name,
                              accountMasked: account,
                              balanceValue: balance,
                              type: selectedType,
                              logoSlug: selectedSlug,
                            ),
                          );
                          if (sheetContext.mounted) {
                            Navigator.of(sheetContext).pop();
                          }
                          onSuccess('$name berhasil diperbarui');
                        } else {
                          await store.addWallet(
                            name: name,
                            accountMasked: account,
                            initialBalance: balance,
                            type: selectedType,
                            logoSlug: selectedSlug,
                          );
                          if (sheetContext.mounted) {
                            Navigator.of(sheetContext).pop();
                          }
                          onSuccess('$name berhasil ditambahkan');
                        }
                      },
                    ),
                    if (isEditing) ...[
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                Navigator.of(sheetContext).pop();
                                showTopUpSheet(
                                  context: context,
                                  store: store,
                                  initialWalletId: existingWallet.id,
                                  onSuccess: onSuccess,
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(
                                  double.infinity,
                                  AppSizes.tapTarget,
                                ),
                                side: const BorderSide(
                                  color: AppColors.accentOlive,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.pill),
                                ),
                              ),
                              child: Text(
                                'Isi Saldo',
                                style: AppTypography.buttonLabel.copyWith(
                                  color: AppColors.accentOlive,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () async {
                                await store.deleteWallet(existingWallet.id);
                                if (sheetContext.mounted) {
                                  Navigator.of(sheetContext).pop();
                                }
                                onSuccess('${existingWallet.name} dihapus');
                              },
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(
                                  double.infinity,
                                  AppSizes.tapTarget,
                                ),
                                side: const BorderSide(
                                  color: AppColors.amountRed,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.pill),
                                ),
                              ),
                              child: Text(
                                'Hapus Dompet',
                                style: AppTypography.buttonLabel.copyWith(
                                  color: AppColors.amountRed,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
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
  var selectedAvatarUrl = store.userProfile.avatarUrl;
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
          final previewNameParts = nameController.text
              .trim()
              .split(RegExp(r'\s+'))
              .where((p) => p.isNotEmpty)
              .toList();
          final previewInitials = previewNameParts.isEmpty
              ? store.userProfile.initials
              : (previewNameParts.length == 1
                  ? previewNameParts.first[0].toUpperCase()
                  : '${previewNameParts.first[0]}${previewNameParts[1][0]}'
                      .toUpperCase());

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
                  AvatarPickerSection(
                    selectedAvatarUrl: selectedAvatarUrl,
                    initials: previewInitials,
                    onAvatarSelected: (url) {
                      setSheetState(() => selectedAvatarUrl = url);
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _SheetInputField(
                    controller: nameController,
                    label: 'Nama Lengkap',
                    hint: 'Masukkan nama lengkap',
                    onChanged: (_) => setSheetState(() {}),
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
                      await store.updateProfile(
                        name: name,
                        email: email,
                        avatarUrl: selectedAvatarUrl,
                      );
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
}) =>
    showCategoryFormSheet(
      context: context,
      store: store,
      onSuccess: onSuccess,
    );

Future<void> showCategoryFormSheet({
  required BuildContext context,
  required WalletStore store,
  CategoryData? existingCategory,
  required ValueChanged<String> onSuccess,
}) async {
  final isEditing = existingCategory != null;
  final nameController = TextEditingController(
    text: existingCategory?.name ?? '',
  );
  var selectedType = existingCategory?.type ?? 'Pengeluaran';
  const iconOptions = [
    (
      'Makanan',
      HugeIcons.strokeRoundedRestaurant01,
      Color(0xFFFFF3EB),
      Color(0xFFE66A22),
    ),
    (
      'Kopi & Cafe',
      HugeIcons.strokeRoundedCoffee01,
      Color(0xFFFAF3EB),
      Color(0xFF9A5B25),
    ),
    (
      'Jajanan',
      HugeIcons.strokeRoundedPizza01,
      Color(0xFFFFF4E6),
      Color(0xFFD97706),
    ),
    (
      'Transportasi',
      HugeIcons.strokeRoundedCar01,
      Color(0xFFEBF3FC),
      Color(0xFF1C6DD0),
    ),
    (
      'Bus',
      HugeIcons.strokeRoundedBus01,
      Color(0xFFEAF4FF),
      Color(0xFF2563EB),
    ),
    (
      'Kereta',
      HugeIcons.strokeRoundedTrain01,
      Color(0xFFEEF2FF),
      Color(0xFF4F46E5),
    ),
    (
      'Perjalanan',
      HugeIcons.strokeRoundedAirplane01,
      Color(0xFFE0F2FE),
      Color(0xFF0284C7),
    ),
    (
      'Bensin',
      HugeIcons.strokeRoundedFuelStation,
      Color(0xFFFFF1F2),
      Color(0xFFE11D48),
    ),
    (
      'Tagihan',
      HugeIcons.strokeRoundedReceipt,
      AppColors.spendingBg,
      AppColors.spendingIcon,
    ),
    (
      'Listrik',
      HugeIcons.strokeRoundedFlash,
      Color(0xFFFFF8E1),
      Color(0xFFD97706),
    ),
    (
      'Internet',
      HugeIcons.strokeRoundedWifi01,
      Color(0xFFECFEFF),
      Color(0xFF0891B2),
    ),
    (
      'Pulsa',
      HugeIcons.strokeRoundedSmartPhone01,
      Color(0xFFF0FDFA),
      Color(0xFF0D9488),
    ),
    (
      'Rumah',
      HugeIcons.strokeRoundedHome03,
      Color(0xFFF5F3FF),
      Color(0xFF7C3AED),
    ),
    (
      'Belanja',
      HugeIcons.strokeRoundedShoppingBag01,
      AppColors.savedBg,
      AppColors.savedIcon,
    ),
    (
      'Groceries',
      HugeIcons.strokeRoundedShoppingCart01,
      Color(0xFFF0FDF4),
      Color(0xFF16A34A),
    ),
    (
      'Toko',
      HugeIcons.strokeRoundedStore01,
      Color(0xFFFFF7ED),
      Color(0xFFEA580C),
    ),
    (
      'Fashion',
      HugeIcons.strokeRoundedShirt01,
      Color(0xFFFDF2F8),
      Color(0xFFDB2777),
    ),
    (
      'Hadiah',
      HugeIcons.strokeRoundedGift,
      Color(0xFFFFF1F2),
      Color(0xFFE11D48),
    ),
    (
      'Pemasukan',
      HugeIcons.strokeRoundedMoneyReceive01,
      AppColors.accentOliveTint,
      AppColors.accentOlive,
    ),
    (
      'Dompet',
      HugeIcons.strokeRoundedWalletMinimal,
      AppColors.incomeBg,
      AppColors.accentDarkGreen,
    ),
    (
      'Tabungan',
      HugeIcons.strokeRoundedPiggyBank,
      Color(0xFFEAF7FB),
      Color(0xFF0284C7),
    ),
    (
      'Bank',
      HugeIcons.strokeRoundedBank,
      Color(0xFFEFF6FF),
      Color(0xFF1D4ED8),
    ),
    (
      'Investasi',
      HugeIcons.strokeRoundedAnalytics01,
      Color(0xFFECFDF5),
      Color(0xFF059669),
    ),
    (
      'Koin',
      HugeIcons.strokeRoundedCoins01,
      Color(0xFFFEFCE8),
      Color(0xFFCA8A04),
    ),
    (
      'Kartu',
      HugeIcons.strokeRoundedCreditCard,
      Color(0xFFF1F5F9),
      Color(0xFF334155),
    ),
    (
      'Kerja',
      HugeIcons.strokeRoundedBriefcase01,
      Color(0xFFEEF2FF),
      Color(0xFF4338CA),
    ),
    (
      'Transfer',
      HugeIcons.strokeRoundedArrowDataTransferHorizontal,
      Color(0xFFF3E8FF),
      Color(0xFF7E22CE),
    ),
    (
      'Kesehatan',
      HugeIcons.strokeRoundedHospital01,
      Color(0xFFFEF2F2),
      Color(0xFFDC2626),
    ),
    (
      'Obat',
      HugeIcons.strokeRoundedMedicine01,
      Color(0xFFFFF1F2),
      Color(0xFFBE123C),
    ),
    (
      'Olahraga',
      HugeIcons.strokeRoundedDumbbell01,
      Color(0xFFF0FDF4),
      Color(0xFF15803D),
    ),
    (
      'Edukasi',
      HugeIcons.strokeRoundedGraduationScroll,
      Color(0xFFEFF6FF),
      Color(0xFF2563EB),
    ),
    (
      'Buku',
      HugeIcons.strokeRoundedBookOpen01,
      Color(0xFFFAF5FF),
      Color(0xFF9333EA),
    ),
    (
      'Teknologi',
      HugeIcons.strokeRoundedLaptop,
      Color(0xFFF8FAFC),
      Color(0xFF475569),
    ),
    (
      'Game',
      HugeIcons.strokeRoundedGameController01,
      Color(0xFFF5F3FF),
      Color(0xFF6D28D9),
    ),
    (
      'Musik',
      HugeIcons.strokeRoundedMusicNote01,
      Color(0xFFFDF2F8),
      Color(0xFFBE185D),
    ),
    (
      'Film',
      HugeIcons.strokeRoundedFilm01,
      Color(0xFFFFF7ED),
      Color(0xFFC2410C),
    ),
    (
      'Hiburan',
      HugeIcons.strokeRoundedTicket01,
      Color(0xFFFEFCE8),
      Color(0xFFA16207),
    ),
    (
      'Hobi',
      HugeIcons.strokeRoundedCamera01,
      Color(0xFFECFEFF),
      Color(0xFF0E7490),
    ),
    (
      'Servis',
      HugeIcons.strokeRoundedWrench01,
      Color(0xFFF4F4F5),
      Color(0xFF52525B),
    ),
    (
      'Alam',
      HugeIcons.strokeRoundedLeaf01,
      Color(0xFFECFDF5),
      Color(0xFF16A34A),
    ),
    (
      'Favorit',
      HugeIcons.strokeRoundedStar,
      Color(0xFFFEFCE8),
      Color(0xFFEAB308),
    ),
    (
      'Umum',
      HugeIcons.strokeRoundedDashboardSquare01,
      Color(0xFFF2F4F3),
      AppColors.textQuickLabel,
    ),
  ];
  var selectedIconIdx = existingCategory != null
      ? iconOptions
          .indexWhere((opt) => opt.$2 == existingCategory.icon)
          .clamp(0, iconOptions.length - 1)
      : 0;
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
                    isEditing ? 'Edit Kategori' : 'Tambah Kategori',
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
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (var i = 0; i < iconOptions.length; i++)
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
                    label: isEditing ? 'Simpan Perubahan' : 'Simpan Kategori',
                    onTap: () async {
                      final name = nameController.text.trim();
                      if (name.isEmpty) {
                        setSheetState(() {
                          errorText = 'Nama kategori tidak boleh kosong.';
                        });
                        return;
                      }
                      final option = iconOptions[selectedIconIdx];
                      if (isEditing) {
                        await store.updateCategory(
                          CategoryData(
                            id: existingCategory.id,
                            name: name,
                            type: selectedType,
                            icon: option.$2,
                            bgColor: option.$3,
                            fgColor: option.$4,
                          ),
                        );
                        if (sheetContext.mounted) {
                          Navigator.of(sheetContext).pop();
                        }
                        onSuccess('Kategori "$name" diperbarui');
                      } else {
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
                      }
                    },
                  ),
                  if (isEditing) ...[
                    const SizedBox(height: AppSpacing.md),
                    OutlinedButton(
                      onPressed: () async {
                        await store.deleteCategory(existingCategory.id);
                        if (sheetContext.mounted) {
                          Navigator.of(sheetContext).pop();
                        }
                        onSuccess('Kategori "${existingCategory.name}" dihapus');
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(
                          double.infinity,
                          AppSizes.tapTarget,
                        ),
                        side: const BorderSide(color: AppColors.amountRed),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                        ),
                      ),
                      child: Text(
                        'Hapus Kategori',
                        style: AppTypography.buttonLabel.copyWith(
                          color: AppColors.amountRed,
                        ),
                      ),
                    ),
                  ],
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
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.itemTitle),
        const SizedBox(height: AppSpacing.sm),
        Container(
          constraints: const BoxConstraints(minHeight: 46),
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(AppRadii.innerBox),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
            onChanged: onChanged,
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
      constraints: const BoxConstraints(minHeight: 46),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadii.innerBox),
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
