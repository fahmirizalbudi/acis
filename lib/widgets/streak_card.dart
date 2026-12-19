import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../data/wallet_dummy_data.dart';
import '../data/wallet_store.dart';
import '../theme/app_theme.dart';
import 'design_system.dart';

class StreakCard extends StatelessWidget {
  const StreakCard({
    super.key,
    required this.store,
    required this.screenWidth,
    required this.onTap,
  });

  final WalletStore store;
  final double screenWidth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final current = store.currentStreak;
    final longest = store.longestStreak;
    final hasToday = store.hasStreakActivityToday;
    final weekDays = store.weeklyStreakOverview;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadii.cardHero),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.cardHero),
        child: HeroCardContainer(
          screenWidth: screenWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            color: AppColors.accentOliveTint,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: const HugeIcon(
                            icon: HugeIcons.strokeRoundedFire,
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
                                'Streak Harian',
                                style: AppTypography.subtitle,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '$current Hari',
                                style: AppTypography.sectionTitle(screenWidth)
                                    .copyWith(
                                  fontFamily: 'SFProDisplay',
                                  fontSize: 19,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: hasToday
                          ? AppColors.accentOliveTint
                          : AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                    child: Text(
                      hasToday ? 'Sudah Catat' : 'Belum Catat',
                      style: AppTypography.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        color: hasToday
                            ? AppColors.accentOlive
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final day in weekDays)
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            day.label,
                            style: AppTypography.caption.copyWith(
                              fontSize: 11,
                              fontWeight: day.isToday
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: day.isToday
                                  ? AppColors.accentOlive
                                  : AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: day.isActive
                                  ? AppColors.accentOlive
                                  : AppColors.surfaceMuted,
                              shape: BoxShape.circle,
                              border: day.isToday && !day.isActive
                                  ? Border.all(
                                      color: AppColors.accentOlive,
                                      width: 1.5,
                                    )
                                  : null,
                            ),
                            alignment: Alignment.center,
                            child: day.isActive
                                ? const HugeIcon(
                                    icon: HugeIcons.strokeRoundedTick01,
                                    size: 14,
                                    color: AppColors.surfaceWhite,
                                  )
                                : null,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Container(
                padding: const EdgeInsets.only(top: AppSpacing.md),
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(color: AppColors.borderLight, width: 0.5),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Terpanjang: $longest Hari',
                      style: AppTypography.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      'Lihat Detail',
                      style: AppTypography.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.accentOlive,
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

Future<void> showStreakDetailSheet({
  required BuildContext context,
  required WalletStore store,
}) async {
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
      final bottomInset = MediaQuery.paddingOf(sheetContext).bottom;
      final screenWidth = MediaQuery.sizeOf(sheetContext).width;
      final now = DateTime.now();
      final monthName = WalletDummyData.monthNames[now.month] ?? '';

      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.82,
        minChildSize: 0.55,
        maxChildSize: 0.94,
        builder: (context, scrollController) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              AppSpacing.xl + bottomInset,
            ),
            child: ListView(
              controller: scrollController,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.borderInput,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: AppColors.accentOliveTint,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const HugeIcon(
                        icon: HugeIcons.strokeRoundedFire,
                        size: 20,
                        color: AppColors.accentOlive,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Detail Streak',
                            style: AppTypography.sectionTitle(screenWidth),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            store.hasStreakActivityToday
                                ? 'Aktivitas hari ini sudah tercatat'
                                : 'Catat transaksi hari ini untuk menjaga streak',
                            style: AppTypography.subtitle,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                Row(
                  children: [
                    Expanded(
                      child: _StreakMetricBox(
                        label: 'Saat Ini',
                        value: '${store.currentStreak} Hari',
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _StreakMetricBox(
                        label: 'Terpanjang',
                        value: '${store.longestStreak} Hari',
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _StreakMetricBox(
                        label: 'Total Aktif',
                        value: '${store.totalActiveDays} Hari',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxl),
                SectionHeader(
                  title: 'Kalender $monthName ${now.year}',
                  screenWidth: screenWidth,
                ),
                _MonthlyStreakCalendar(
                  year: now.year,
                  month: now.month,
                  todayDay: now.day,
                  streakDays: store.streakDays,
                ),
                const SizedBox(height: AppSpacing.xxl),
                SectionHeader(
                  title: 'Pencapaian Streak',
                  screenWidth: screenWidth,
                  trailing: Text(
                    '${store.unlockedMilestones.length}/${WalletStore.streakMilestones.length}',
                    style: AppTypography.caption.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.accentOlive,
                    ),
                  ),
                ),
                for (var i = 0; i < WalletStore.streakMilestones.length; i++) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.sm),
                  _MilestoneTile(
                    milestone: WalletStore.streakMilestones[i],
                    isUnlocked: store.unlockedMilestones
                        .contains(WalletStore.streakMilestones[i].days),
                  ),
                ],
              ],
            ),
          );
        },
      );
    },
  );
}

class _StreakMetricBox extends StatelessWidget {
  const _StreakMetricBox({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadii.innerBox),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.caption),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTypography.itemAmount.copyWith(
              color: AppColors.accentOlive,
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthlyStreakCalendar extends StatelessWidget {
  const _MonthlyStreakCalendar({
    required this.year,
    required this.month,
    required this.todayDay,
    required this.streakDays,
  });

  final int year;
  final int month;
  final int todayDay;
  final Set<String> streakDays;

  @override
  Widget build(BuildContext context) {
    const headers = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    final firstDay = DateTime(year, month, 1);
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final leadingBlanks = firstDay.weekday - 1;
    final totalCells = ((leadingBlanks + daysInMonth + 6) ~/ 7) * 7;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadii.cardItem),
      ),
      child: Column(
        children: [
          Row(
            children: [
              for (final h in headers)
                Expanded(
                  child: Center(
                    child: Text(
                      h,
                      style: AppTypography.caption.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          for (var row = 0; row < totalCells ~/ 7; row++) ...[
            if (row > 0) const SizedBox(height: 6),
            Row(
              children: [
                for (var col = 0; col < 7; col++)
                  Expanded(
                    child: Builder(
                      builder: (context) {
                        final cellIndex = row * 7 + col;
                        final dayNum = cellIndex - leadingBlanks + 1;
                        if (dayNum < 1 || dayNum > daysInMonth) {
                          return const SizedBox(height: 32);
                        }
                        final key = WalletStore.dateKeyFor(
                          DateTime(year, month, dayNum),
                        );
                        final isActive = streakDays.contains(key);
                        final isToday = dayNum == todayDay;
                        return Center(
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: isActive
                                  ? AppColors.accentOlive
                                  : Colors.transparent,
                              shape: BoxShape.circle,
                              border: isToday && !isActive
                                  ? Border.all(
                                      color: AppColors.accentOlive,
                                      width: 1.5,
                                    )
                                  : null,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '$dayNum',
                              style: AppTypography.caption.copyWith(
                                fontSize: 12,
                                fontWeight: (isActive || isToday)
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isActive
                                    ? AppColors.surfaceWhite
                                    : (isToday
                                        ? AppColors.accentOlive
                                        : AppColors.textPrimary),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _MilestoneTile extends StatelessWidget {
  const _MilestoneTile({
    required this.milestone,
    required this.isUnlocked,
  });

  final StreakMilestone milestone;
  final bool isUnlocked;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: isUnlocked ? AppColors.accentOliveTint : AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadii.listTile),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isUnlocked
                  ? AppColors.accentOlive
                  : AppColors.categoryBadgeBg,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: HugeIcon(
              icon: isUnlocked
                  ? HugeIcons.strokeRoundedTick01
                  : HugeIcons.strokeRoundedFire,
              size: 16,
              color: isUnlocked
                  ? AppColors.surfaceWhite
                  : AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  milestone.title,
                  style: AppTypography.itemTitle,
                ),
                const SizedBox(height: 2),
                Text(
                  '${milestone.days} Hari berturut-turut',
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
          Text(
            isUnlocked ? 'Tercapai' : 'Terkunci',
            style: AppTypography.caption.copyWith(
              fontWeight: FontWeight.w600,
              color: isUnlocked
                  ? AppColors.accentOlive
                  : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
