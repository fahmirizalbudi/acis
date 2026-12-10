import 'package:fluentui_system_icons/fluentui_system_icons.dart';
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

    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1040),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Container(
              height: 74 + bottomInset,
              padding: EdgeInsets.fromLTRB(8, 0, 8, bottomInset),
              decoration: const BoxDecoration(
                color: AppColors.surfaceWhite,
                border: Border(
                  top: BorderSide(color: AppColors.borderSubtle, width: 1),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x09141715),
                    blurRadius: 20,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _NavItem(
                      label: 'Home',
                      icon: selectedIndex == 0
                          ? FluentIcons.home_24_filled
                          : FluentIcons.home_24_regular,
                      isActive: selectedIndex == 0,
                      onTap: () => onItemSelected(0),
                    ),
                  ),
                  Expanded(
                    child: _NavItem(
                      label: 'Transaction',
                      icon: selectedIndex == 1
                          ? FluentIcons.arrow_swap_24_filled
                          : FluentIcons.arrow_swap_24_regular,
                      isActive: selectedIndex == 1,
                      onTap: () => onItemSelected(1),
                    ),
                  ),
                  const SizedBox(width: 72),
                  Expanded(
                    child: _NavItem(
                      label: 'Wallet',
                      icon: selectedIndex == 2
                          ? FluentIcons.wallet_24_filled
                          : FluentIcons.wallet_24_regular,
                      isActive: selectedIndex == 2,
                      onTap: () => onItemSelected(2),
                    ),
                  ),
                  Expanded(
                    child: _NavItem(
                      label: 'Profile',
                      icon: selectedIndex == 3
                          ? FluentIcons.person_circle_24_filled
                          : FluentIcons.person_circle_24_regular,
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
                      width: 58,
                      height: 58,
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
                      child: const Icon(
                        FluentIcons.scan_dash_24_regular,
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
  final IconData icon;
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
          if (isActive)
            Positioned(
              top: 0,
              child: Container(
                width: 28,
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
              Icon(icon, size: 22, color: color),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
