import 'package:flutter/material.dart';

import '../../../../app/theme/app_dimensions.dart';
import '../../../../presentation/widgets/media_card.dart';
import '../../../../presentation/widgets/section_header.dart';
import '../../data/media_item.dart';

/// A responsive grid of [MediaCard]s for the Discover section.
///
/// Uses [Wrap] so that the number of columns adapts naturally to the
/// available width without any breakpoint logic in this widget.
class DiscoverSection extends StatelessWidget {
  const DiscoverSection({super.key, required this.items});

  final List<MediaItem> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        SectionHeader(
          title: 'Discover',
          actionLabel: 'Browse All',
          onAction: () {},
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: FlurreDimensions.spaceMD,
          ),
          child: Wrap(
            spacing: FlurreDimensions.spaceSM,
            runSpacing: FlurreDimensions.spaceMD,
            children: [
              for (final item in items) MediaCard(item: item),
            ],
          ),
        ),
        const SizedBox(height: FlurreDimensions.spaceLG),
      ],
    );
  }
}
