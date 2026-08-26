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
    return CachedNetworkImage(
      imageUrl: imageUrl!,
      width: width,
      height: height,
      fit: fit,
      fadeInDuration: const Duration(milliseconds: 250),
      placeholder: (context, url) => _placeholderBox(),
      errorWidget: (context, url, error) => _placeholder(),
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
        child: Icon(
          Icons.image_outlined,
          color: FlurreColors.textDisabled,
        ),
      ),
    );
  }
}
