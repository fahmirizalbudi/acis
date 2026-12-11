import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../data/wallet_dummy_data.dart';
import '../theme/app_theme.dart';
import '../widgets/balance_card.dart';
import '../widgets/custom_marks.dart';
import '../widgets/design_system.dart';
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
  final PageController _pageController = PageController();
  bool _isBalanceHidden = false;
  int _selectedNavIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _navigateToTab(int index) {
    if (_selectedNavIndex == index) return;
    setState(() => _selectedNavIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
    );
  }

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

    final pageBottomPad = isDesktop
        ? 110.0
        : (AppSizes.bottomNavHeight + bottomInset + 28);

    return Scaffold(
      backgroundColor: isDesktop ? AppColors.bgOuter : AppColors.bgApp,
      body: Stack(
        children: [
          Positioned.fill(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSizes.maxShellWidth,
                ),
                child: Padding(
                  padding: EdgeInsets.only(top: isDesktop ? AppSpacing.xxl : 0),
                  child: Container(
                    decoration: isDesktop
                        ? BoxDecoration(
                            color: AppColors.bgApp,
                            borderRadius:
                                BorderRadius.circular(AppRadii.desktopShell),
                            boxShadow: AppShadows.desktopShell,
                          )
                        : const BoxDecoration(color: AppColors.bgApp),
                    clipBehavior: isDesktop ? Clip.antiAlias : Clip.none,
                    child: PageView(
                      controller: _pageController,
                      onPageChanged: (index) {
                        if (_selectedNavIndex != index) {
                          setState(() => _selectedNavIndex = index);
                        }
                      },
                      children: [
                        _KeepAlivePage(
                          child: _buildHomeContent(
                            screenWidth: screenWidth,
                            topInset: isDesktop ? 0 : topInset,
                            isDesktop: isDesktop,
                            bottomPadding: pageBottomPad,
                          ),
                        ),
                        _KeepAlivePage(
                          child: TransactionHistoryView(
                            screenWidth: screenWidth,
                            topInset: isDesktop ? 0 : topInset,
                            isDesktop: isDesktop,
                            bottomPadding: pageBottomPad,
                            onDownloadTap: () => _showActionFeedback(
                              'Mengunduh mutasi transaksi',
                            ),
                            onTransactionTap: (tx) => _showActionFeedback(
                              '${tx.title}: ${tx.formattedAmount} (${tx.status})',
                            ),
                          ),
                        ),
                        _KeepAlivePage(
                          child: WalletView(
                            screenWidth: screenWidth,
                            topInset: isDesktop ? 0 : topInset,
                            isDesktop: isDesktop,
                            bottomPadding: pageBottomPad,
                            onSettingsTap: () =>
                                _showActionFeedback('Pengaturan Dompet'),
                            onLinkAccountTap: () =>
                                _showActionFeedback('Tambah akun baru'),
                            onWalletTap: (wallet) => _showActionFeedback(
                              '${wallet.name}: Rp ${wallet.formattedBalance}',
                            ),
                          ),
                        ),
                        _KeepAlivePage(
                          child: ProfileView(
                            screenWidth: screenWidth,
                            topInset: isDesktop ? 0 : topInset,
                            isDesktop: isDesktop,
                            bottomPadding: pageBottomPad,
                            onFeedback: _showActionFeedback,
                          ),
                        ),
                      ],
                    ),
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
              onItemSelected: _navigateToTab,
              onScanTap: () => _showActionFeedback('Scan QR dibuka'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHomeContent({
    required double screenWidth,
    required double topInset,
    required bool isDesktop,
    required double bottomPadding,
  }) {
    final isTablet = screenWidth >= 640 && screenWidth < 960;

    final balanceCard = BalanceCard(
      isBalanceHidden: _isBalanceHidden,
      onToggleVisibility: () {
        setState(() => _isBalanceHidden = !_isBalanceHidden);
      },
      onTopUpTap: () => _showActionFeedback('Isi saldo'),
      screenWidth: screenWidth,
    );

    final quickAccess = QuickAccessSection(
      screenWidth: screenWidth,
      onItemTap: (label) => _showActionFeedback('Menu $label dipilih'),
    );

    final recentTx = RecentTransactionsSection(
      screenWidth: screenWidth,
      onSeeAllTap: () => _navigateToTab(1),
      onTransactionTap: (tx) => _showActionFeedback(
        '${tx.title}: ${tx.formattedAmount} (${tx.status})',
      ),
    );

    final Widget bodyContent;
    if (isDesktop) {
      bodyContent = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 115, child: balanceCard),
              const SizedBox(width: AppSpacing.xxl),
              Expanded(flex: 85, child: quickAccess),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
          recentTx,
        ],
      );
    } else if (isTablet) {
      bodyContent = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          balanceCard,
          const SizedBox(height: AppSpacing.xxl),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: quickAccess),
              const SizedBox(width: AppSpacing.xxl),
              Expanded(child: recentTx),
            ],
          ),
        ],
      );
    } else {
      bodyContent = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          balanceCard,
          const SizedBox(height: AppSpacing.xxl),
          quickAccess,
          const SizedBox(height: AppSpacing.xxl),
          recentTx,
        ],
      );
    }

    return WalletBackdropPage(
      screenWidth: screenWidth,
      topInset: topInset,
      isDesktop: isDesktop,
      bottomPadding: bottomPadding,
      header: _HomeHeaderBar(
        screenWidth: screenWidth,
        onNotificationTap: () =>
            _showActionFeedback('Tidak ada notifikasi baru'),
      ),
      body: bodyContent,
    );
  }
}

class _KeepAlivePage extends StatefulWidget {
  const _KeepAlivePage({required this.child});

  final Widget child;

  @override
  State<_KeepAlivePage> createState() => _KeepAlivePageState();
}

class _KeepAlivePageState extends State<_KeepAlivePage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return RepaintBoundary(child: widget.child);
  }
}

class _HomeHeaderBar extends StatelessWidget {
  const _HomeHeaderBar({
    required this.screenWidth,
    required this.onNotificationTap,
  });

  final double screenWidth;
  final VoidCallback onNotificationTap;

  @override
  Widget build(BuildContext context) {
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
                size: AppSizes.headerBarHeight,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Selamat Datang',
                      style: AppTypography.subtitle,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${user.name} 👋',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.pageTitle(screenWidth).copyWith(
                        fontSize: screenWidth >= 640 ? 19 : 17,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        HeaderCircleButton(
          semanticLabel: 'Notifikasi',
          icon: HugeIcons.strokeRoundedNotification02,
          showBadgeDot: true,
          onTap: onNotificationTap,
        ),
      ],
    );
  }
}
