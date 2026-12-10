import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../data/wallet_dummy_data.dart';
import '../theme/app_theme.dart';
import '../widgets/balance_card.dart';
import '../widgets/custom_marks.dart';
import '../widgets/quick_access_section.dart';
import '../widgets/recent_transactions_section.dart';
import '../widgets/wallet_bottom_nav.dart';
import 'profile_screen.dart';
import 'transaction_screen.dart';
import 'wallet_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isBalanceHidden = false;
  int _selectedNavIndex = 0;

  void _showActionFeedback(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.accentDarkGreen,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final topInset = mediaQuery.padding.top;
    final bottomInset = mediaQuery.padding.bottom;
    final isDesktop = screenWidth >= 960;

    return Scaffold(
      backgroundColor: isDesktop ? AppColors.bgOuter : AppColors.bgApp,
      body: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                top: isDesktop ? 24 : 0,
                bottom: isDesktop ? 110 : (74 + bottomInset + 28),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1040),
                  child: Container(
                    decoration: isDesktop
                        ? BoxDecoration(
                            color: AppColors.bgApp,
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x0F141715),
                                blurRadius: 48,
                                offset: Offset(0, 16),
                              ),
                            ],
                          )
                        : const BoxDecoration(color: AppColors.bgApp),
                    clipBehavior: isDesktop ? Clip.antiAlias : Clip.none,
                    child: switch (_selectedNavIndex) {
                      1 => TransactionHistoryView(
                          screenWidth: screenWidth,
                          topInset: isDesktop ? 0 : topInset,
                          isDesktop: isDesktop,
                          onDownloadTap: () =>
                              _showActionFeedback('Mengunduh mutasi transaksi'),
                          onTransactionTap: (tx) => _showActionFeedback(
                            '${tx.title}: ${tx.formattedAmount} (${tx.status})',
                          ),
                        ),
                      2 => WalletView(
                          screenWidth: screenWidth,
                          topInset: isDesktop ? 0 : topInset,
                          isDesktop: isDesktop,
                          onSettingsTap: () =>
                              _showActionFeedback('Pengaturan Dompet'),
                          onLinkAccountTap: () =>
                              _showActionFeedback('Tambah akun baru'),
                          onWalletTap: (wallet) => _showActionFeedback(
                            '${wallet.name}: Rp ${wallet.formattedBalance}',
                          ),
                        ),
                      3 => ProfileView(
                          screenWidth: screenWidth,
                          topInset: isDesktop ? 0 : topInset,
                          isDesktop: isDesktop,
                          onFeedback: _showActionFeedback,
                        ),
                      _ => _buildAppContent(
                          screenWidth: screenWidth,
                          topInset: isDesktop ? 0 : topInset,
                          isDesktop: isDesktop,
                        ),
                    },
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: WalletBottomNav(
              selectedIndex: _selectedNavIndex,
              onItemSelected: (index) {
                setState(() => _selectedNavIndex = index);
              },
              onScanTap: () => _showActionFeedback('Scan QR dibuka'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppContent({
    required double screenWidth,
    required double topInset,
    required bool isDesktop,
  }) {
    final horizontalPad = (screenWidth * 0.04).clamp(16.0, 32.0);
    final headerTopPad = topInset + (screenWidth * 0.04).clamp(18.0, 28.0);
    final overlapAmount = (screenWidth * 0.15).clamp(108.0, 124.0);
    final backdropBottomExtra = (screenWidth * 0.03).clamp(16.0, 24.0);
    final sectionGap = (screenWidth * 0.04).clamp(20.0, 28.0);
    final cardPadding = (screenWidth * 0.04).clamp(16.0, 24.0);
    final isTablet = screenWidth >= 640 && screenWidth < 960;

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
                borderRadius: isDesktop
                    ? const BorderRadius.vertical(top: Radius.circular(28))
                    : null,
              ),
              child: _HeaderBar(
                screenWidth: screenWidth,
                onNotificationTap: () =>
                    _showActionFeedback('Tidak ada notifikasi baru'),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                headerTopPad + 48 + backdropBottomExtra,
                horizontalPad,
                0,
              ),
              child: _buildMainGrid(
                screenWidth: screenWidth,
                cardPadding: cardPadding,
                sectionGap: sectionGap,
                isTablet: isTablet,
                isDesktop: isDesktop,
              ),
            ),
          ],
        ),
        SizedBox(height: isDesktop ? 36 : 16),
      ],
    );
  }

  Widget _buildMainGrid({
    required double screenWidth,
    required double cardPadding,
    required double sectionGap,
    required bool isTablet,
    required bool isDesktop,
  }) {
    final balanceCard = BalanceCard(
      isBalanceHidden: _isBalanceHidden,
      onToggleVisibility: () {
        setState(() => _isBalanceHidden = !_isBalanceHidden);
      },
      onTopUpTap: () => _showActionFeedback('Isi saldo'),
      cardPadding: cardPadding,
      screenWidth: screenWidth,
    );

    final quickAccess = QuickAccessSection(
      screenWidth: screenWidth,
      onItemTap: (label) => _showActionFeedback('Menu $label dipilih'),
    );

    final recentTx = RecentTransactionsSection(
      screenWidth: screenWidth,
      onSeeAllTap: () => setState(() => _selectedNavIndex = 1),
      onTransactionTap: (tx) => _showActionFeedback(
        '${tx.title}: ${tx.formattedAmount} (${tx.status})',
      ),
    );

    if (isDesktop) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 115, child: balanceCard),
              const SizedBox(width: 24),
              Expanded(flex: 85, child: quickAccess),
            ],
          ),
          const SizedBox(height: 24),
          recentTx,
        ],
      );
    }

    if (isTablet) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          balanceCard,
          SizedBox(height: sectionGap),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: quickAccess),
              SizedBox(width: sectionGap),
              Expanded(child: recentTx),
            ],
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        balanceCard,
        SizedBox(height: sectionGap),
        quickAccess,
        SizedBox(height: sectionGap),
        recentTx,
      ],
    );
  }
}

class _HeaderBar extends StatelessWidget {
  const _HeaderBar({
    required this.screenWidth,
    required this.onNotificationTap,
  });

  final double screenWidth;
  final VoidCallback onNotificationTap;

  @override
  Widget build(BuildContext context) {
    final welcomeSize = (screenWidth * 0.03).clamp(12.0, 13.0);
    final nameSize = (screenWidth * 0.042).clamp(16.0, 19.0);
    const user = WalletDummyData.userProfile;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              NetworkOrInitialsAvatar(
                imageUrl: user.avatarUrl,
                initials: user.initials,
                size: 46,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Selamat Datang',
                      style: TextStyle(
                        fontSize: welcomeSize,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${user.name} 👋',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: nameSize,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.01 * nameSize,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Semantics(
          button: true,
          label: 'Notifikasi',
          child: Material(
            color: AppColors.surfaceWhite,
            shape: CircleBorder(
              side: BorderSide(
                color: AppColors.textPrimary.withValues(alpha: 0.04),
                width: 1,
              ),
            ),
            child: InkWell(
              onTap: onNotificationTap,
              customBorder: const CircleBorder(),
              child: Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x08000000),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const HugeIcon(
                      icon: HugeIcons.strokeRoundedNotification02,
                      size: 21,
                      color: AppColors.textPrimary,
                    ),
                    Positioned(
                      top: 10,
                      right: 11,
                      child: Container(
                        width: 8.5,
                        height: 8.5,
                        decoration: BoxDecoration(
                          color: AppColors.notifDotRed,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.surfaceWhite,
                            width: 1.5,
                          ),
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
    );
  }
}
