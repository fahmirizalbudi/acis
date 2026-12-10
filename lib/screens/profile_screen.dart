import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/custom_marks.dart';

class ProfileCategoryItem {
  const ProfileCategoryItem({
    required this.name,
    required this.type,
    required this.icon,
    required this.bgColor,
    required this.fgColor,
  });

  final String name;
  final String type;
  final List<List<dynamic>> icon;
  final Color bgColor;
  final Color fgColor;
}

class ProfileView extends StatefulWidget {
  const ProfileView({
    super.key,
    required this.screenWidth,
    required this.topInset,
    required this.isDesktop,
    required this.onFeedback,
  });

  final double screenWidth;
  final double topInset;
  final bool isDesktop;
  final ValueChanged<String> onFeedback;

  static const List<ProfileCategoryItem> categories = [
    ProfileCategoryItem(
      name: 'Makanan',
      type: 'Pengeluaran',
      icon: HugeIcons.strokeRoundedRestaurant01,
      bgColor: Color(0xFFFFF3EB),
      fgColor: Color(0xFFE66A22),
    ),
    ProfileCategoryItem(
      name: 'Transportasi',
      type: 'Pengeluaran',
      icon: HugeIcons.strokeRoundedCar01,
      bgColor: Color(0xFFEBF3FC),
      fgColor: Color(0xFF1C6DD0),
    ),
    ProfileCategoryItem(
      name: 'Tagihan',
      type: 'Pengeluaran',
      icon: HugeIcons.strokeRoundedReceipt,
      bgColor: AppColors.spendingBg,
      fgColor: AppColors.spendingIcon,
    ),
    ProfileCategoryItem(
      name: 'Belanja',
      type: 'Pengeluaran',
      icon: HugeIcons.strokeRoundedShoppingBag01,
      bgColor: AppColors.savedBg,
      fgColor: AppColors.savedIcon,
    ),
    ProfileCategoryItem(
      name: 'Gaji',
      type: 'Pemasukan',
      icon: HugeIcons.strokeRoundedMoneyReceive01,
      bgColor: Color(0xFFEEF4E6),
      fgColor: AppColors.accentOlive,
    ),
    ProfileCategoryItem(
      name: 'Lainnya',
      type: 'Umum',
      icon: HugeIcons.strokeRoundedDashboardSquare01,
      bgColor: Color(0xFFF2F4F3),
      fgColor: AppColors.textQuickLabel,
    ),
  ];

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  String _lastBackupText = 'Terakhir dibackup: Hari ini, 10:30 WIB';

  void _handleBackupNow() {
    final now = DateTime.now();
    final hours = now.hour.toString().padLeft(2, '0');
    final minutes = now.minute.toString().padLeft(2, '0');
    setState(() {
      _lastBackupText = 'Terakhir dibackup: Baru saja, $hours:$minutes WIB';
    });
    widget.onFeedback('Data berhasil dibackup');
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = widget.screenWidth;
    final horizontalPad = (screenWidth * 0.04).clamp(16.0, 32.0);
    final headerTopPad =
        widget.topInset + (screenWidth * 0.04).clamp(20.0, 28.0);
    final overlapAmount = (screenWidth * 0.10).clamp(74.0, 88.0);
    final backdropBottomExtra = (screenWidth * 0.03).clamp(16.0, 24.0);
    final sectionGap = (screenWidth * 0.04).clamp(20.0, 26.0);
    final titleSize = (screenWidth * 0.045).clamp(18.0, 22.0);
    final sectionTitleSize = (screenWidth * 0.04).clamp(15.0, 16.5);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                headerTopPad,
                horizontalPad,
                overlapAmount + backdropBottomExtra,
              ),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.bgHeaderTop, AppColors.bgHeaderBottom],
                ),
                borderRadius: widget.isDesktop
                    ? const BorderRadius.vertical(top: Radius.circular(28))
                    : null,
              ),
              child: SizedBox(
                height: 32,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Profile',
                    style: TextStyle(
                      fontSize: titleSize,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.01 * titleSize,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                headerTopPad + 32 + backdropBottomExtra,
                horizontalPad,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ProfileHeaderCard(
                    screenWidth: screenWidth,
                    onEditTap: () =>
                        widget.onFeedback('Mode edit profil aktif'),
                  ),
                  SizedBox(height: sectionGap),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Kategori',
                          style: TextStyle(
                            fontSize: sectionTitleSize,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          child: InkWell(
                            onTap: () => widget.onFeedback(
                              'Membuka form tambah kategori',
                            ),
                            borderRadius: BorderRadius.circular(8),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 44),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 8),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    HugeIcon(
                                      icon: HugeIcons.strokeRoundedAdd01,
                                      size: 16,
                                      color: AppColors.accentDarkGreen,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'Tambah',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.accentDarkGreen,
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
                  _buildCategoryGrid(screenWidth),
                  SizedBox(height: sectionGap),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      'Backup Data',
                      style: TextStyle(
                        fontSize: sectionTitleSize,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  _BackupCard(
                    lastBackupText: _lastBackupText,
                    onBackupNowTap: _handleBackupNow,
                    onRestoreTap: () => widget.onFeedback(
                      'Memeriksa file cadangan terbaru...',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: widget.isDesktop ? 36 : 16),
      ],
    );
  }

  Widget _buildCategoryGrid(double screenWidth) {
    final columns = screenWidth >= 640 ? 3 : 2;
    final gap = screenWidth >= 640 ? 14.0 : 12.0;
    const categories = ProfileView.categories;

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
                onTap: () => widget.onFeedback('Kategori: ${item.name}'),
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
    required this.screenWidth,
    required this.onEditTap,
  });

  final double screenWidth;
  final VoidCallback onEditTap;

  @override
  Widget build(BuildContext context) {
    final padding = (screenWidth * 0.04).clamp(18.0, 24.0);
    final nameSize = (screenWidth * 0.042).clamp(16.0, 18.0);

    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderSubtle, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0E141715),
            blurRadius: 32,
            offset: Offset(0, 12),
          ),
        ],
      ),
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
                  child: const NetworkOrInitialsAvatar(
                    imageUrl:
                        'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=150&q=80',
                    initials: 'ZA',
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
                        'Zachary Alpiana',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: nameSize,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      const Text(
                        'zachary.alpiana@email.com',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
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
              color: AppColors.pillBg,
              borderRadius: BorderRadius.circular(999),
              child: InkWell(
                onTap: onEditTap,
                borderRadius: BorderRadius.circular(999),
                hoverColor: const Color(0xFFEFF2F0),
                child: Container(
                  constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: const Color(0xFFECEEED),
                      width: 1,
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      HugeIcon(
                        icon: HugeIcons.strokeRoundedPencilEdit01,
                        size: 16,
                        color: AppColors.textPrimary,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Edit',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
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
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.item,
    required this.onTap,
  });

  final ProfileCategoryItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceWhite,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        hoverColor: const Color(0xFFFCFDFC),
        child: Container(
          constraints: const BoxConstraints(minHeight: 68),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFECEEED), width: 1),
            boxShadow: const [
              BoxShadow(
                color: Color(0x05141715),
                blurRadius: 14,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: item.bgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: HugeIcon(icon: item.icon, size: 20, color: item.fgColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.type,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textMuted,
                      ),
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
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFECEEED), width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06141715),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.only(bottom: 14),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.borderLight, width: 1),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEEF4E6),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        alignment: Alignment.center,
                        child: const HugeIcon(
                          icon: HugeIcons.strokeRoundedCloudSavingDone01,
                          size: 22,
                          color: AppColors.accentOlive,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Cadangan Cloud & Lokal',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              lastBackupText,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF6F1),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'Tersinkron',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accentDarkGreen,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Material(
                  color: AppColors.accentOlive,
                  borderRadius: BorderRadius.circular(999),
                  child: InkWell(
                    onTap: onBackupNowTap,
                    borderRadius: BorderRadius.circular(999),
                    hoverColor: AppColors.accentOliveHover,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 44),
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
                                'Backup Sekarang',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.surfaceWhite,
                                ),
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
                  color: AppColors.pillBg,
                  borderRadius: BorderRadius.circular(999),
                  child: InkWell(
                    onTap: onRestoreTap,
                    borderRadius: BorderRadius.circular(999),
                    hoverColor: const Color(0xFFEFF2F0),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 44),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: const Color(0xFFE6E9E7),
                          width: 1,
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          HugeIcon(
                            icon: HugeIcons.strokeRoundedDownload01,
                            size: 18,
                            color: AppColors.textPrimary,
                          ),
                          SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'Pulihkan Data',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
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
