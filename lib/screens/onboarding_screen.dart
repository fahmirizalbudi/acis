import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../data/wallet_dummy_data.dart';
import '../data/wallet_store.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_marks.dart';
import '../widgets/design_system.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.store,
  });

  final WalletStore store;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _avatarUrlController = TextEditingController();
  String _selectedAvatarUrl = WalletDummyData.defaultAvatarUrl;
  String? _errorText;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _avatarUrlController.dispose();
    super.dispose();
  }

  String _previewInitials() {
    final parts = _nameController.text
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    if (name.isEmpty) {
      setState(() => _errorText = 'Masukkan nama lengkap terlebih dahulu.');
      return;
    }
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _errorText = 'Masukkan alamat email yang valid.');
      return;
    }
    setState(() {
      _errorText = null;
      _isSubmitting = true;
    });
    final customUrl = _avatarUrlController.text.trim();
    await widget.store.createProfile(
      name: name,
      email: email,
      avatarUrl: customUrl.isNotEmpty ? customUrl : _selectedAvatarUrl,
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final topInset = mediaQuery.padding.top;
    final isDesktop = screenWidth >= 960;

    return Scaffold(
      backgroundColor: isDesktop ? AppColors.bgOuter : AppColors.bgApp,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxShellWidth),
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: isDesktop ? AppSpacing.xxl : 0,
            ),
            child: Container(
              decoration: isDesktop
                  ? BoxDecoration(
                      color: AppColors.bgApp,
                      borderRadius: BorderRadius.circular(AppRadii.desktopShell),
                      boxShadow: AppShadows.desktopShell,
                    )
                  : const BoxDecoration(color: AppColors.bgApp),
              clipBehavior: isDesktop ? Clip.antiAlias : Clip.none,
              child: WalletBackdropPage(
                screenWidth: screenWidth,
                topInset: isDesktop ? 0 : topInset,
                isDesktop: isDesktop,
                bottomPadding: AppSpacing.xxxl,
                header: Row(
                  children: [
                    Container(
                      width: AppSizes.headerBarHeight,
                      height: AppSizes.headerBarHeight,
                      decoration: const BoxDecoration(
                        color: AppColors.surfaceWhite,
                        shape: BoxShape.circle,
                        boxShadow: AppShadows.iconButton,
                      ),
                      alignment: Alignment.center,
                      child: const HugeIcon(
                        icon: HugeIcons.strokeRoundedWallet01,
                        size: 22,
                        color: AppColors.accentDarkGreen,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'Dompet Digital',
                            style: AppTypography.subtitle,
                          ),
                          Text(
                            'Selamat Datang 👋',
                            style: AppTypography.pageTitle(screenWidth).copyWith(
                              fontSize: screenWidth >= 640 ? 19 : 17,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                body: HeroCardContainer(
                  screenWidth: screenWidth,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Atur Profil Kamu',
                        style: AppTypography.sectionTitle(screenWidth),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      const Text(
                        'Lengkapi avatar, nama, dan email untuk mulai mencatat keuanganmu.',
                        style: AppTypography.subtitle,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      AvatarPickerSection(
                        selectedAvatarUrl: _avatarUrlController.text.trim().isNotEmpty
                            ? _avatarUrlController.text.trim()
                            : _selectedAvatarUrl,
                        initials: _previewInitials(),
                        onAvatarSelected: (url) {
                          setState(() {
                            _selectedAvatarUrl = url;
                            _avatarUrlController.clear();
                          });
                        },
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      const Text(
                        'URL Foto Avatar (Opsional)',
                        style: AppTypography.itemTitle,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _OnboardingTextField(
                        controller: _avatarUrlController,
                        hint: 'https://...',
                        icon: HugeIcons.strokeRoundedImage01,
                        keyboardType: TextInputType.url,
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      const Text('Nama Lengkap', style: AppTypography.itemTitle),
                      const SizedBox(height: AppSpacing.sm),
                      _OnboardingTextField(
                        controller: _nameController,
                        hint: 'Contoh: Zachary Alpiana',
                        icon: HugeIcons.strokeRoundedUserCircle,
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      const Text('Email', style: AppTypography.itemTitle),
                      const SizedBox(height: AppSpacing.sm),
                      _OnboardingTextField(
                        controller: _emailController,
                        hint: 'Contoh: zachary@email.com',
                        icon: HugeIcons.strokeRoundedMail01,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      if (_errorText != null) ...[
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          _errorText!,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.amountRed,
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.xxl),
                      PrimaryPillButton(
                        label: _isSubmitting ? 'Menyimpan...' : 'Mulai Sekarang',
                        onTap: _isSubmitting ? () {} : _submit,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingTextField extends StatelessWidget {
  const _OnboardingTextField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.keyboardType,
    this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final List<List<dynamic>> icon;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 46),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadii.innerBox),
        border: AppBorders.input,
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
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
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 14, right: AppSpacing.sm),
            child: HugeIcon(
              icon: icon,
              size: 18,
              color: AppColors.textMuted,
            ),
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 42,
            minHeight: AppSizes.tapTarget,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
        ),
      ),
    );
  }
}
