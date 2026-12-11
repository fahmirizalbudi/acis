import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class WalletBottomNav extends StatelessWidget {
  const WalletBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
    required this.onScanTap,
  });

  final int selectedIndex;
  final ValueChanged<int> onItemSelected;
  final VoidCallback onScanTap;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return RepaintBoundary(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxShellWidth),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Container(
              height: AppSizes.bottomNavHeight + bottomInset,
              padding: EdgeInsets.fromLTRB(
                AppSpacing.sm,
                0,
                AppSpacing.sm,
                bottomInset,
              ),
              decoration: const BoxDecoration(
                color: AppColors.surfaceWhite,
                border: Border(
                  top: BorderSide(color: AppColors.borderLight, width: 0.5),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x08000000),
                    blurRadius: 16,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _NavItem(
                      label: 'Beranda',
                      icon: HugeIcons.strokeRoundedHome01,
                      isActive: selectedIndex == 0,
                      onTap: () => onItemSelected(0),
                    ),
                  ),
                  Expanded(
                    child: _NavItem(
                      label: 'Transaksi',
                      icon: HugeIcons.strokeRoundedArrowDataTransferHorizontal,
                      isActive: selectedIndex == 1,
                      onTap: () => onItemSelected(1),
                    ),
                  ),
                  const SizedBox(width: 72),
                  Expanded(
                    child: _NavItem(
                      label: 'Dompet',
                      icon: HugeIcons.strokeRoundedWalletMinimal,
                      isActive: selectedIndex == 2,
                      onTap: () => onItemSelected(2),
                    ),
                  ),
                  Expanded(
                    child: _NavItem(
                      label: 'Profil',
                      icon: HugeIcons.strokeRoundedUserCircle,
                      isActive: selectedIndex == 3,
                      onTap: () => onItemSelected(3),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: -22,
              child: Semantics(
                button: true,
                label: 'Scan QR',
                child: Material(
                  color: AppColors.accentLime,
                  shape: const CircleBorder(
                    side: BorderSide(color: AppColors.bgApp, width: 4),
                  ),
                  elevation: 0,
                  child: InkWell(
                    onTap: onScanTap,
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: AppSizes.scanButton,
                      height: AppSizes.scanButton,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x59A4D64E),
                            blurRadius: 16,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: const HugeIcon(
                        icon: HugeIcons.strokeRoundedQrCodeScan,
                        size: 26,
                        color: AppColors.scanIconDark,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final List<List<dynamic>> icon;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color =
        isActive ? AppColors.accentDarkGreen : AppColors.textNavInactive;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 0,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              width: isActive ? 28 : 0,
              height: 3,
              decoration: const BoxDecoration(
                color: AppColors.accentDarkGreen,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(4),
                ),
              ),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              HugeIcon(
                icon: icon,
                size: 22,
                color: color,
                strokeWidth: isActive ? 2.0 : 1.5,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                  color: color,
                  letterSpacing: -0.1,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
