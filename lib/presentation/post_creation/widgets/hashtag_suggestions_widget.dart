import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class HashtagSuggestionsWidget extends StatelessWidget {
  final List<String> suggestions;
  final Function(String) onHashtagSelected;
  final bool isVisible;

  const HashtagSuggestionsWidget({
    super.key,
    required this.suggestions,
    required this.onHashtagSelected,
    required this.isVisible,
  });

  @override
  Widget build(BuildContext context) {
    if (!isVisible || suggestions.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: EdgeInsets.only(top: 2.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomIconWidget(
                iconName: 'tag',
                color: colorScheme.primary,
                size: 20,
              ),
              SizedBox(width: 2.w),
              Text(
                'Suggested Hashtags',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          _buildHashtagCategories(context, colorScheme),
        ],
      ),
    );
  }

  Widget _buildHashtagCategories(
      BuildContext context, ColorScheme colorScheme) {
    final trendingTags = suggestions.take(5).toList();
    final brandTags = _getBrandApprovedTags();
    final industryTags = _getIndustryTags();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (trendingTags.isNotEmpty) ...[
          _buildCategorySection(
            context,
            'Trending',
            trendingTags,
            colorScheme.tertiary,
            'trending_up',
          ),
          SizedBox(height: 2.h),
        ],
        if (brandTags.isNotEmpty) ...[
          _buildCategorySection(
            context,
            'Brand Approved',
            brandTags,
            colorScheme.primary,
            'verified',
          ),
          SizedBox(height: 2.h),
        ],
        if (industryTags.isNotEmpty) ...[
          _buildCategorySection(
            context,
            'Industry',
            industryTags,
            colorScheme.secondary,
            'business',
          ),
        ],
      ],
    );
  }

  Widget _buildCategorySection(
    BuildContext context,
    String title,
    List<String> tags,
    Color categoryColor,
    String iconName,
  ) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CustomIconWidget(
              iconName: iconName,
              color: categoryColor,
              size: 16,
            ),
            SizedBox(width: 1.w),
            Text(
              title,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: categoryColor,
              ),
            ),
          ],
        ),
        SizedBox(height: 1.h),
        Wrap(
          spacing: 2.w,
          runSpacing: 1.h,
          children: tags
              .map((tag) => _buildHashtagChip(
                    context,
                    tag,
                    categoryColor,
                  ))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildHashtagChip(
    BuildContext context,
    String hashtag,
    Color categoryColor,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GestureDetector(
      onTap: () => onHashtagSelected(hashtag),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
        decoration: BoxDecoration(
          color: categoryColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: categoryColor.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              hashtag,
              style: theme.textTheme.bodySmall?.copyWith(
                color: categoryColor,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(width: 1.w),
            CustomIconWidget(
              iconName: 'add',
              color: categoryColor,
              size: 14,
            ),
          ],
        ),
      ),
    );
  }

  List<String> _getBrandApprovedTags() {
    return [
      '#SocialSyncPro',
      '#EnterpriseMarketing',
      '#BrandConsistency',
      '#MarketingAutomation',
      '#SocialMediaManagement',
    ];
  }

  List<String> _getIndustryTags() {
    return [
      '#DigitalMarketing',
      '#ContentStrategy',
      '#SocialMedia',
      '#MarketingTech',
      '#BusinessGrowth',
      '#MarketingTips',
      '#ContentCreation',
      '#SocialMediaTips',
    ];
  }
}
