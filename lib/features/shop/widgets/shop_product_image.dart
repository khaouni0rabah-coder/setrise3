import 'package:flutter/material.dart';

/// Product image renderer shared by catalogue, detail, cart, and repeat-buy
/// surfaces. Supports bundled assets and HTTP(S) URLs; legacy emoji values
/// remain a safe fallback for older mock records.
class ShopProductImage extends StatelessWidget {
  const ShopProductImage({
    super.key,
    required this.source,
    this.fit = BoxFit.cover,
    this.fallbackColor,
    this.fallbackFontSize = 36,
    this.width,
    this.height,
  });

  final String? source;
  final BoxFit fit;
  final Color? fallbackColor;
  final double fallbackFontSize;
  final double? width;
  final double? height;

  /// Converts an asset path or HTTP(S) URL to an ImageProvider.
  /// Returns null for legacy emoji values or an empty source.
  static ImageProvider? providerFor(String? source) {
    if (source == null || source.trim().isEmpty) return null;
    final value = source.trim();
    if (value.startsWith('assets/')) return AssetImage(value);
    final uri = Uri.tryParse(value);
    if (uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty) {
      return NetworkImage(value);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final provider = providerFor(source);
    if (provider == null) {
      return Container(
        width: width,
        height: height,
        color: fallbackColor ?? Theme.of(context).colorScheme.surfaceContainerHighest,
        alignment: Alignment.center,
        child: Text(
          source?.isNotEmpty == true ? source! : '📦',
          style: TextStyle(fontSize: fallbackFontSize),
          textAlign: TextAlign.center,
        ),
      );
    }

    return Image(
      image: provider,
      width: width,
      height: height,
      fit: fit,
      filterQuality: FilterQuality.medium,
      errorBuilder: (context, error, stackTrace) => Container(
        width: width,
        height: height,
        color: fallbackColor ?? Theme.of(context).colorScheme.surfaceContainerHighest,
        alignment: Alignment.center,
        child: Icon(
          Icons.image_not_supported_outlined,
          size: fallbackFontSize + 8,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
