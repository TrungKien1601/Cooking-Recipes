import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../utils/media_url_helper.dart';

class AppNetworkImage extends StatelessWidget {
  final String? imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final IconData fallbackIcon;
  final Color? fallbackBackground;
  final Color? fallbackIconColor;
  final Widget? overlayChild;

  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.fallbackIcon = Icons.restaurant_menu_rounded,
    this.fallbackBackground,
    this.fallbackIconColor,
    this.overlayChild,
  });

  Widget _buildFallback() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: fallbackBackground ?? AppColors.primaryLight,
        gradient: fallbackBackground == null
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFFF1EB), Color(0xFFF8E5DC)],
              )
            : null,
      ),
      child: Center(
        child: Icon(
          fallbackIcon,
          color: fallbackIconColor ?? AppColors.primary,
          size: (height != null && height! < 80) ? 24 : 40,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final resolvedUrl = MediaUrlHelper.resolve(imageUrl);

    Widget content;
    if (resolvedUrl.isEmpty) {
      content = _buildFallback();
    } else {
      content = Image.network(
        resolvedUrl,
        width: width,
        height: height,
        fit: fit,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            width: width,
            height: height,
            color: AppColors.divider,
            child: const Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              ),
            ),
          );
        },
        errorBuilder: (_, __, ___) => _buildFallback(),
      );
    }

    if (overlayChild != null) {
      content = Stack(
        fit: StackFit.passthrough,
        children: [content, overlayChild!],
      );
    }

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: content,
      );
    }
    return content;
  }
}

class AppNetworkAvatar extends StatelessWidget {
  final String? imageUrl;
  final double radius;
  final Color backgroundColor;

  const AppNetworkAvatar({
    super.key,
    required this.imageUrl,
    this.radius = 22,
    this.backgroundColor = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    final size = radius * 2;
    return ClipOval(
      child: Container(
        width: size,
        height: size,
        color: backgroundColor,
        child: AppNetworkImage(
          imageUrl: imageUrl,
          width: size,
          height: size,
          fit: BoxFit.cover,
          fallbackIcon: Icons.person_rounded,
          fallbackBackground: AppColors.primaryLight,
          fallbackIconColor: AppColors.primaryDark,
        ),
      ),
    );
  }
}
