import 'package:flutter/material.dart';

import '../../../../app/theme/app_dimensions.dart';
import '../../../../presentation/widgets/media_card.dart';
import '../../../../presentation/widgets/section_header.dart';
import '../../data/media_item.dart';

/// Generic horizontal row of [MediaCard]s for sections such as
/// My List and Recently Watched.
class MediaRowSection extends StatelessWidget {
  const MediaRowSection({
    super.key,
    required this.title,
    required this.items,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final List<MediaItem> items;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        SectionHeader(
          title: title,
          actionLabel: actionLabel,
          onAction: onAction,
        ),
        SizedBox(
          height: FlurreDimensions.mediaRowHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: FlurreDimensions.spaceMD,
            ),
            itemCount: items.length,
            separatorBuilder: (_, _) =>
                const SizedBox(width: FlurreDimensions.spaceSM),
            itemBuilder: (context, index) => MediaCard(item: items[index]),
          ),
        ),
      ],
    );
  }
}
