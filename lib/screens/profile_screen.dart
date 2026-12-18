import 'package:file_picker/file_picker.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../data/wallet_dummy_data.dart';
import '../data/wallet_store.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_marks.dart';
import '../widgets/design_system.dart';
import '../widgets/wallet_sheets.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({
    super.key,
    required this.store,
    required this.screenWidth,
    required this.topInset,
    required this.isDesktop,
    required this.bottomPadding,
    required this.onFeedback,
    this.onRefresh,
  });

  final WalletStore store;
  final double screenWidth;
  final double topInset;
  final bool isDesktop;
  final double bottomPadding;
  final ValueChanged<String> onFeedback;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    return WalletBackdropPage(
      screenWidth: screenWidth,
      topInset: topInset,
      isDesktop: isDesktop,
      bottomPadding: bottomPadding,
      onRefresh: onRefresh,
      header: Align(
        alignment: Alignment.centerLeft,
        child: Text('Profil', style: AppTypography.pageTitle(screenWidth)),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ProfileHeaderCard(
            store: store,
            screenWidth: screenWidth,
            onEditTap: () => showEditProfileSheet(
              context: context,
              store: store,
              onSuccess: onFeedback,
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          SectionHeader(
            title: 'Kategori',
            screenWidth: screenWidth,
            trailing: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              child: InkWell(
                onTap: () => showAddCategorySheet(
                  context: context,
                  store: store,
                  onSuccess: onFeedback,
                ),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const HugeIcon(
                        icon: HugeIcons.strokeRoundedAdd01,
                        size: 16,
                        color: AppColors.accentDarkGreen,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        'Tambah',
                        style: AppTypography.buttonLabel.copyWith(
                          color: AppColors.accentDarkGreen,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (store.categories.isEmpty)
            EmptyStateCard(
              icon: HugeIcons.strokeRoundedDashboardSquare01,
              title: 'Belum ada kategori',
              subtitle:
                  'Tambahkan kategori untuk mengelompokkan pemasukan dan pengeluaranmu.',
              actionLabel: 'Tambah Kategori',
              onActionTap: () => showAddCategorySheet(
                context: context,
                store: store,
                onSuccess: onFeedback,
              ),
            )
          else
            _buildCategoryGrid(context, screenWidth, store.categories),
          const SizedBox(height: AppSpacing.xxl),
          SectionHeader(title: 'Cadangan Data', screenWidth: screenWidth),
          _BackupCard(
            lastBackupText: store.lastBackupText,
            onBackupNowTap: () async {
              try {
                final bytes = await store.exportBackupBytes();
                final now = DateTime.now();
                final stamp =
                    '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}';
                final savedUri = await FilePicker.saveFile(
                  dialogTitle: 'Pilih Folder Simpan Backup SQLite',
                  fileName: 'oang_backup_$stamp.db',
                  bytes: bytes,
                );
                if (savedUri == null) return;
                await store.recordBackup();
                onFeedback('Backup SQLite berhasil disimpan');
              } catch (_) {
                onFeedback('Gagal menyimpan file backup SQLite');
              }
            },
            onRestoreTap: () async {
              try {
                final files = await FilePicker.pickFiles(
                  dialogTitle: 'Pilih File Backup SQLite',
                  type: FileType.any,
                );
                if (files.isEmpty) return;
                final picked = files.first;
                final bytes = await picked.readAsBytes();
                if (bytes.isEmpty) {
                  onFeedback('File backup tidak dapat dibaca');
                  return;
                }
                await store.restoreFromBackupBytes(bytes);
                onFeedback('Data berhasil dipulihkan dari file SQLite');
              } on FormatException catch (e) {
                onFeedback(e.message);
              } catch (_) {
                onFeedback('Gagal memulihkan data dari file backup');
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryGrid(
    BuildContext context,
    double screenWidth,
    List<CategoryData> categories,
  ) {
    final columns = screenWidth >= 640 ? 3 : 2;
    final gap = screenWidth >= 640 ? 14.0 : AppSpacing.md;

    final rows = <Widget>[];
    for (var i = 0; i < categories.length; i += columns) {
      final rowChildren = <Widget>[];
      for (var j = 0; j < columns; j++) {
        final index = i + j;
        if (j > 0) rowChildren.add(SizedBox(width: gap));
        if (index < categories.length) {
          final item = categories[index];
          rowChildren.add(
            Expanded(
              child: _CategoryTile(
                item: item,
                onTap: () => showCategoryFormSheet(
                  context: context,
                  store: store,
                  existingCategory: item,
                  onSuccess: onFeedback,
                ),
              ),
            ),
          );
        } else {
          rowChildren.add(const Expanded(child: SizedBox.shrink()));
        }
      }
      if (rows.isNotEmpty) rows.add(SizedBox(height: gap));
      rows.add(Row(children: rowChildren));
    }
    return Column(children: rows);
  }
}

class _ProfileHeaderCard extends StatelessWidget {
  const _ProfileHeaderCard({
    required this.store,
    required this.screenWidth,
    required this.onEditTap,
  });

  final WalletStore store;
  final double screenWidth;
  final VoidCallback onEditTap;

  @override
  Widget build(BuildContext context) {
    final user = store.userProfile;

    return HeroCardContainer(
      screenWidth: screenWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.only(bottom: AppSpacing.lg),
            decoration: const BoxDecoration(border: AppBorders.dividerBottom),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFF2F5F3),
                            width: 2,
                          ),
                        ),
                        child: NetworkOrInitialsAvatar(
                          imageUrl: user.avatarUrl,
                          initials: user.initials,
                          size: 56,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              user.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.sectionTitle(screenWidth),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              user.email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.subtitle,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Semantics(
                  button: true,
                  label: 'Edit Nama',
                  child: Material(
                    color: AppColors.surfacePill,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    child: InkWell(
                      onTap: onEditTap,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                      hoverColor: const Color(0xFFEFF2F0),
                      child: Container(
                        constraints: const BoxConstraints(
                          minWidth: AppSizes.tapTarget,
                          minHeight: AppSizes.tapTarget,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const HugeIcon(
                              icon: HugeIcons.strokeRoundedPencilEdit01,
                              size: 16,
                              color: AppColors.textPrimary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Ubah',
                              style: AppTypography.buttonLabel.copyWith(
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: _ProfileStatItem(
                  icon: HugeIcons.strokeRoundedWalletMinimal,
                  iconBg: AppColors.accentOliveTint,
                  iconColor: AppColors.accentOlive,
                  label: 'Akun Terhubung',
                  value: '${store.wallets.length} Akun',
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _ProfileStatItem(
                  icon: HugeIcons.strokeRoundedArrowDataTransferHorizontal,
                  iconBg: AppColors.incomeBg,
                  iconColor: AppColors.accentDarkGreen,
                  label: 'Total Transaksi',
                  value: '${store.transactions.length} Transaksi',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProfileStatItem extends StatelessWidget {
  const _ProfileStatItem({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final List<List<dynamic>> icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: iconBg,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: HugeIcon(icon: icon, size: 18, color: iconColor),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption,
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.itemAmount.copyWith(fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.item,
    required this.onTap,
  });

  final CategoryData item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceWhite,
      borderRadius: BorderRadius.circular(AppRadii.cardItem),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.cardItem),
        hoverColor: AppColors.surfaceHover,
        child: Container(
          constraints: const BoxConstraints(minHeight: 68),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: 14,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.cardItem),
            boxShadow: AppShadows.subtleCard,
          ),
          child: Row(
            children: [
              Container(
                width: AppSizes.listAvatar,
                height: AppSizes.listAvatar,
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: AppColors.categoryBadgeBg,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  item.emoji,
                  style: const TextStyle(fontSize: 21),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.itemTitle,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.type,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.mutedSubtitle,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BackupCard extends StatelessWidget {
  const _BackupCard({
    required this.lastBackupText,
    required this.onBackupNowTap,
    required this.onRestoreTap,
  });

  final String lastBackupText;
  final VoidCallback onBackupNowTap;
  final VoidCallback onRestoreTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadii.cardItem),
        boxShadow: AppShadows.subtleCard,
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.only(bottom: 14),
            decoration: const BoxDecoration(border: AppBorders.dividerBottom),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: AppSizes.listAvatar,
                        height: AppSizes.listAvatar,
                        decoration: BoxDecoration(
                          color: AppColors.accentOliveTint,
                          borderRadius: BorderRadius.circular(
                            AppRadii.iconBadge,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: const HugeIcon(
                          icon: HugeIcons.strokeRoundedCloudSavingDone01,
                          size: 22,
                          color: AppColors.accentOlive,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Cadangan Cloud & Lokal',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.itemTitle,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              lastBackupText,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.subtitle,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accentDarkGreenTint,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: Text(
                    'Tersinkron',
                    style: AppTypography.caption.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.accentDarkGreen,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: Material(
                  color: AppColors.accentOlive,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  child: InkWell(
                    onTap: onBackupNowTap,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    hoverColor: AppColors.accentOliveHover,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: AppSizes.tapTarget,
                      ),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            HugeIcon(
                              icon: HugeIcons.strokeRoundedCloudUpload,
                              size: 18,
                              color: AppColors.surfaceWhite,
                            ),
                            SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'Cadangkan Sekarang',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.buttonLabel,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Material(
                  color: AppColors.surfacePill,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  child: InkWell(
                    onTap: onRestoreTap,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    hoverColor: const Color(0xFFEFF2F0),
                    child: Container(
                      constraints: const BoxConstraints(
                        minHeight: AppSizes.tapTarget,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const HugeIcon(
                            icon: HugeIcons.strokeRoundedDownload01,
                            size: 18,
                            color: AppColors.textPrimary,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'Pulihkan Data',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.buttonLabel.copyWith(
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
