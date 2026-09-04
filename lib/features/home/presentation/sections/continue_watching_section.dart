import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../presentation/widgets/continue_watching_card.dart';
import '../../../../presentation/widgets/section_header.dart';
import '../../../media/domain/models/continue_watching_entry.dart';

/// Horizontal row of [ContinueWatchingCard]s.
class ContinueWatchingSection extends StatelessWidget {
  const ContinueWatchingSection({super.key, required this.items});

  final List<ContinueWatchingEntry> items;

  @override
  Widget build(BuildContext context) {
    final activeItems = items.where((item) => item.progress < 1.0).toList();
    if (activeItems.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SectionHeader(
            title: 'Continue Watching',
            actionLabel: 'See All',
            onAction: () {},
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: FlurreDimensions.spaceMD,
              vertical: FlurreDimensions.spaceMD,
            ),
            child: Text(
              'Nothing to continue watching.',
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
          title: 'Continue Watching',
          actionLabel: 'See All',
          onAction: () {},
        ),
        SizedBox(
          height: FlurreDimensions.continueRowHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: FlurreDimensions.spaceMD,
            ),
            itemCount: activeItems.length,
            separatorBuilder: (_, _) =>
                const SizedBox(width: FlurreDimensions.spaceSM),
            itemBuilder: (context, index) {
              final item = activeItems[index];
              return ContinueWatchingCard(
                item: item,
                onTap: () {
                  final parts = item.media.id.split(':');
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
