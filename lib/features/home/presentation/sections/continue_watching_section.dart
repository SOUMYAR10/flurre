import 'package:flutter/material.dart';

import '../../../../app/theme/app_dimensions.dart';
import '../../../../presentation/widgets/continue_watching_card.dart';
import '../../../../presentation/widgets/section_header.dart';
import '../../data/media_item.dart';

/// Horizontal row of [ContinueWatchingCard]s.
class ContinueWatchingSection extends StatelessWidget {
  const ContinueWatchingSection({super.key, required this.items});

  final List<ContinueWatchingItem> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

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
            itemCount: items.length,
            separatorBuilder: (_, _) =>
                const SizedBox(width: FlurreDimensions.spaceSM),
            itemBuilder: (context, index) =>
                ContinueWatchingCard(item: items[index]),
          ),
        ),
      ],
    );
  }
}
