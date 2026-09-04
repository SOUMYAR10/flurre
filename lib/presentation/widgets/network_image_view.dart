import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

class NetworkImageView extends StatelessWidget {
  const NetworkImageView({
    super.key,
    this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  final String? imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return _placeholder();
    }
    
    return LayoutBuilder(
      builder: (context, constraints) {
        final dpr = MediaQuery.of(context).devicePixelRatio;
        
        // Determine the display width. If 'width' is explicitly provided, use it.
        // Otherwise, use the layout constraint if it's finite.
        double? displayWidth = width;
        if (displayWidth == null && constraints.maxWidth.isFinite) {
          displayWidth = constraints.maxWidth;
        }

        double? displayHeight = height;
        if (displayHeight == null && constraints.maxHeight.isFinite) {
          displayHeight = constraints.maxHeight;
        }
        
        // Only constrain if the image is actually constrained by the layout.
        // Cap to a safe minimum (400px width) to avoid blurry tiny thumbnails.
        // We ONLY set memCacheWidth to allow the image decoder to automatically
        // calculate the correct height, preserving the image's original aspect ratio!
        int? memWidth;
        if (displayWidth != null && displayWidth.isFinite && displayWidth > 0) {
          final computed = (displayWidth * dpr).toInt();
          memWidth = computed < 400 ? 400 : computed;
          // STRICT MEMORY LIMIT: Never decode an image larger than 1600 pixels wide
          // to prevent Dart VM Out-Of-Memory crashes on high-DPI screens.
          if (memWidth > 1600) memWidth = 1600;
        } else {
          // If we somehow have infinite width, enforce a safe default limit.
          memWidth = 800;
        }

        return CachedNetworkImage(
          imageUrl: imageUrl!,
          width: width,
          height: height,
          fit: fit,
          memCacheWidth: memWidth,
          fadeInDuration: const Duration(milliseconds: 250),
          placeholder: (context, url) => _placeholderBox(),
          errorWidget: (context, url, error) => _placeholder(),
        );
      },
    );
  }

  Widget _placeholderBox() {
    return ColoredBox(color: FlurreColors.surfaceVariant);
  }

  Widget _placeholder() {
    return Container(
      width: width,
      height: height,
      color: FlurreColors.surfaceVariant,
      child: const Center(
        child: Icon(Icons.image_outlined, color: FlurreColors.textDisabled),
      ),
    );
  }
}
