import 'package:flutter/material.dart';

import '../../theme/app_theme_extension.dart';
import '../../tokens/app_colors.dart';

enum AppAvatarSize { xs, sm, md, lg, xl }

class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    this.imageUrl,
    this.initials,
    this.size = AppAvatarSize.md,
    this.backgroundColor,
    this.onTap,
  });

  final String? imageUrl;
  final String? initials;
  final AppAvatarSize size;
  final Color? backgroundColor;
  final VoidCallback? onTap;

  double get _dimension {
    switch (size) {
      case AppAvatarSize.xs:
        return 24.0;
      case AppAvatarSize.sm:
        return 32.0;
      case AppAvatarSize.md:
        return 40.0;
      case AppAvatarSize.lg:
        return 56.0;
      case AppAvatarSize.xl:
        return 72.0;
    }
  }

  double get _fontSize {
    switch (size) {
      case AppAvatarSize.xs:
        return 9.0;
      case AppAvatarSize.sm:
        return 12.0;
      case AppAvatarSize.md:
        return 15.0;
      case AppAvatarSize.lg:
        return 20.0;
      case AppAvatarSize.xl:
        return 26.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final appTheme = context.appTheme;
    final effectiveBg = backgroundColor ?? appTheme.primary;
    final dim = _dimension;

    Widget inner;

    if (imageUrl != null) {
      inner = Image.network(
        imageUrl!,
        width: dim,
        height: dim,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildInitials(effectiveBg),
      );
    } else {
      inner = _buildInitials(effectiveBg);
    }

    Widget avatar = Semantics(
      image: imageUrl != null,
      label: initials ?? 'Avatar',
      child: ClipOval(
        child: SizedBox(width: dim, height: dim, child: inner),
      ),
    );

    if (onTap != null) {
      avatar = GestureDetector(onTap: onTap, child: avatar);
    }

    return avatar;
  }

  Widget _buildInitials(Color bg) {
    final String display = initials != null
        ? initials!.substring(0, initials!.length.clamp(0, 2)).toUpperCase()
        : '?';

    return ColoredBox(
      color: bg,
      child: Center(
        child: Text(
          display,
          style: TextStyle(
            color: AppColors.white,
            fontSize: _fontSize,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
