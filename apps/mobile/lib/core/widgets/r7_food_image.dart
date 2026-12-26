import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../constants/r7_catalog_seed.dart';
import '../constants/r7_config.dart';
import '../theme/r7_theme.dart';

class R7FoodImage extends StatelessWidget {
  const R7FoodImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.borderRadius,
    this.isLogo = false,
    this.fallbackAsset,
  });

  final String imageUrl;
  final BoxFit fit;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final bool isLogo;
  final String? fallbackAsset;

  Widget _buildBrandedPlaceholder({bool loading = false}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: isLogo
              ? const [R7Colors.logoBg, R7Colors.brandRed]
              : const [Color(0xFF2B1212), R7Colors.night],
        ),
      ),
      child: Center(
        child: isLogo
            ? const Text(
                'R7',
                style: TextStyle(
                  color: R7Colors.pureWhite,
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              )
            : loading
                ? SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: R7Colors.coral.withValues(alpha: 0.8),
                    ),
                  )
                : Icon(
                    Icons.local_fire_department_rounded,
                    color: R7Colors.coral.withValues(alpha: 0.85),
                    size: 28,
                  ),
      ),
    );
  }

  Widget _buildLocalFallback(String? localAssetPath) {
    final placeholder = _buildBrandedPlaceholder();
    if (localAssetPath == null || localAssetPath.isEmpty) {
      return placeholder;
    }
    return Image.asset(
      localAssetPath,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, __, ___) => placeholder,
    );
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = imageUrl.trim();
    final localFallback = fallbackAsset?.trim().isNotEmpty == true
        ? fallbackAsset!.trim()
        : R7Seed.resolveLocalAsset(trimmed, isLogo: isLogo);
    final loadingPlaceholder = _buildBrandedPlaceholder(loading: true);

    late final Widget image;

    if (trimmed.isEmpty) {
      image = _buildLocalFallback(localFallback);
    } else if (trimmed.startsWith('assets/')) {
      image = _buildLocalFallback(trimmed);
    } else {
      final resolved = R7Config.resolveImageUrl(trimmed);
      final isRelativeOrKnownLocal =
          !trimmed.startsWith('http://') && !trimmed.startsWith('https://');

      if (resolved.isEmpty || (isRelativeOrKnownLocal && localFallback != null)) {
        image = _buildLocalFallback(localFallback);
      } else if (kIsWeb) {
        // Use Image.network on Flutter Web to avoid cached_network_image CORS/cache issues.
        image = Image.network(
          resolved,
          width: width,
          height: height,
          fit: fit,
          loadingBuilder: (_, child, progress) {
            if (progress == null) return child;
            return loadingPlaceholder;
          },
          errorBuilder: (_, __, ___) => _buildLocalFallback(localFallback),
        );
      } else {
        image = CachedNetworkImage(
          imageUrl: resolved,
          width: width,
          height: height,
          fit: fit,
          placeholder: (_, __) => loadingPlaceholder,
          errorWidget: (_, __, ___) => _buildLocalFallback(localFallback),
        );
      }
    }

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: image);
    }
    return image;
  }
}
