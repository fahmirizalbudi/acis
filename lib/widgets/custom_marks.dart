import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../data/wallet_dummy_data.dart';
import '../theme/app_theme.dart';

class IndonesianFlagIcon extends StatelessWidget {
  const IndonesianFlagIcon({super.key, this.size = 18});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFE6E8E7), width: 1),
      ),
      child: ClipOval(
        child: Column(
          children: [
            Expanded(child: Container(color: AppColors.flagRed)),
            Expanded(child: Container(color: AppColors.surfaceWhite)),
          ],
        ),
      ),
    );
  }
}

class AmazonLogoMark extends StatelessWidget {
  const AmazonLogoMark({super.key, this.size = 24});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _AmazonLogoPainter()),
    );
  }
}

class _AmazonLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / 24.0;
    final scaleY = size.height / 24.0;
    canvas.save();
    canvas.scale(scaleX, scaleY);

    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'a',
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.bold,
          fontFamily: 'Arial',
          height: 1.0,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, const Offset(6.5, 2.0));

    final smilePaint = Paint()
      ..color = const Color(0xFFFF9900)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final smilePath = Path()
      ..moveTo(5.0, 18.2)
      ..quadraticBezierTo(11.75, 21.3, 18.5, 17.8);
    canvas.drawPath(smilePath, smilePaint);

    final arrowPaint = Paint()
      ..color = const Color(0xFFFF9900)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final arrowPath = Path()
      ..moveTo(17.2, 17.0)
      ..lineTo(19.0, 17.6)
      ..lineTo(18.2, 19.3);
    canvas.drawPath(arrowPath, arrowPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class NetworkOrInitialsAvatar extends StatelessWidget {
  const NetworkOrInitialsAvatar({
    super.key,
    required this.imageUrl,
    required this.initials,
    this.size = 44,
    this.backgroundColor = AppColors.avatarFallbackBg,
  });

  final String imageUrl;
  final String initials;
  final double size;
  final Color backgroundColor;

  Color _resolveBgColor() {
    if (imageUrl.startsWith('initials:')) {
      final hex = imageUrl.substring('initials:'.length);
      final parsed = int.tryParse('FF$hex', radix: 16);
      if (parsed != null) return Color(parsed);
    }
    return backgroundColor;
  }

  @override
  Widget build(BuildContext context) {
    final resolvedBg = _resolveBgColor();
    final isInitialsOnly =
        imageUrl.isEmpty || imageUrl.startsWith('initials:');
    final isNetworkUrl =
        imageUrl.startsWith('http://') || imageUrl.startsWith('https://');

    Widget fallbackInitials() => Center(
          child: Text(
            initials,
            style: TextStyle(
              color: AppColors.surfaceWhite,
              fontSize: size * 0.36,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.2,
            ),
          ),
        );

    final Widget content;
    if (isInitialsOnly) {
      content = fallbackInitials();
    } else if (isNetworkUrl || kIsWeb) {
      content = Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => fallbackInitials(),
      );
    } else {
      content = Image.file(
        File(imageUrl),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => fallbackInitials(),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: resolvedBg,
      ),
      clipBehavior: Clip.antiAlias,
      child: content,
    );
  }
}

class AvatarPickerSection extends StatefulWidget {
  const AvatarPickerSection({
    super.key,
    required this.selectedAvatarUrl,
    required this.initials,
    required this.onAvatarSelected,
  });

  final String selectedAvatarUrl;
  final String initials;
  final ValueChanged<String> onAvatarSelected;

  @override
  State<AvatarPickerSection> createState() => _AvatarPickerSectionState();
}

class _AvatarPickerSectionState extends State<AvatarPickerSection> {
  bool _isUploading = false;

  Future<void> _pickFromGallery() async {
    if (_isUploading) return;
    setState(() => _isUploading = true);
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );
      if (picked == null) return;

      String savedPath = picked.path;
      if (!kIsWeb) {
        final dbDir = await getDatabasesPath();
        final ext = p.extension(picked.path).isNotEmpty
            ? p.extension(picked.path)
            : '.jpg';
        final targetPath = p.join(
          dbDir,
          'avatar_${DateTime.now().millisecondsSinceEpoch}$ext',
        );
        await File(picked.path).copy(targetPath);
        savedPath = targetPath;
      }
      widget.onAvatarSelected(savedPath);
    } catch (_) {
      // Abaikan jika platform tidak mendukung atau pengguna membatalkan.
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayInitials = widget.initials.isEmpty ? 'U' : widget.initials;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.accentOlive.withValues(alpha: 0.35),
                    width: 2,
                  ),
                ),
                child: NetworkOrInitialsAvatar(
                  imageUrl: widget.selectedAvatarUrl,
                  initials: displayInitials,
                  size: 76,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Semantics(
                button: true,
                label: 'Upload Foto Avatar',
                child: Material(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  child: InkWell(
                    onTap: _isUploading ? null : _pickFromGallery,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.sm,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const HugeIcon(
                            icon: HugeIcons.strokeRoundedImage01,
                            size: 16,
                            color: AppColors.accentDarkGreen,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _isUploading ? 'Mengunggah...' : 'Upload Foto',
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
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        const Text('Pilih Foto Avatar', style: AppTypography.itemTitle),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 52,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: WalletDummyData.avatarPresets.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, index) {
              final preset = WalletDummyData.avatarPresets[index];
              final isSelected = widget.selectedAvatarUrl == preset;
              return Semantics(
                button: true,
                label: 'Pilih Avatar ${index + 1}',
                excludeSemantics: true,
                child: GestureDetector(
                  onTap: () => widget.onAvatarSelected(preset),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: const EdgeInsets.all(2.5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? AppColors.accentOlive
                            : AppColors.borderSubtle,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        NetworkOrInitialsAvatar(
                          imageUrl: preset,
                          initials: displayInitials,
                          size: 42,
                        ),
                        if (isSelected)
                          Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              color: AppColors.accentOlive,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.surfaceWhite,
                                width: 1.5,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: const HugeIcon(
                              icon: HugeIcons.strokeRoundedTick01,
                              size: 10,
                              color: AppColors.surfaceWhite,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
