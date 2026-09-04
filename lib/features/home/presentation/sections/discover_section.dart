import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../presentation/widgets/media_card.dart';
import '../../../../presentation/widgets/section_header.dart';
import '../../../media/domain/media.dart';

/// A responsive grid of [MediaCard]s for the Discover section.
///
/// Uses [Wrap] so that the number of columns adapts naturally to the
/// available width without any breakpoint logic in this widget.
class DiscoverSection extends StatelessWidget {
  const DiscoverSection({super.key, required this.items});

  final List<Media> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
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
              vertical: FlurreDimensions.spaceMD,
            ),
            child: Text(
              'No items found.',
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
              for (final item in items)
                MediaCard(
                  item: item,
                  onTap: () {
                    final parts = item.id.split(':');
                    if (parts.length >= 2) {
                      context.push('/media/${parts[0]}/${parts[1]}');
                    }
                  },
                ),
            ],
          ),
        ),
        const SizedBox(height: FlurreDimensions.spaceLG),
      ],
    );
  }
}
