import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../presentation/widgets/media_card.dart';
import '../../../../presentation/widgets/section_header.dart';
import '../../../media/domain/media.dart';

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
  final List<Media> items;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SectionHeader(
            title: title,
            actionLabel: actionLabel,
            onAction: onAction,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: FlurreDimensions.spaceMD,
              vertical: FlurreDimensions.spaceMD,
            ),
            child: Text(
              'Your list is empty.',
              style: FlurreTextStyles.bodyMedium.copyWith(
                color: FlurreColors.textDisabled,
              ),
            ),
          ),
        ],
      );
    }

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
            itemBuilder: (context, index) {
              final item = items[index];
              return MediaCard(
                item: item,
                onTap: () {
                  final parts = item.id.split(':');
                  if (parts.length >= 2) {
                    context.push('/media/${parts[0]}/${parts[1]}');
                  }
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
