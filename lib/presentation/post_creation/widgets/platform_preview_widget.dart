import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class PlatformPreviewWidget extends StatelessWidget {
  final String content;
  final List<Map<String, dynamic>> attachments;
  final Map<String, bool> selectedPlatforms;
  final bool isVisible;

  const PlatformPreviewWidget({
    super.key,
    required this.content,
    required this.attachments,
    required this.selectedPlatforms,
    required this.isVisible,
  });

  @override
  Widget build(BuildContext context) {
    if (!isVisible) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: EdgeInsets.only(top: 2.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomIconWidget(
                iconName: 'preview',
                color: colorScheme.primary,
                size: 20,
              ),
              SizedBox(width: 2.w),
              Text(
                'Platform Previews',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          Column(
            children: [
              if (selectedPlatforms['linkedin'] == true)
                _buildLinkedInPreview(context, colorScheme),
              if (selectedPlatforms['facebook'] == true) ...[
                if (selectedPlatforms['linkedin'] == true)
                  SizedBox(height: 3.h),
                _buildFacebookPreview(context, colorScheme),
              ],
              if (selectedPlatforms['twitter'] == true) ...[
                if (selectedPlatforms['linkedin'] == true ||
                    selectedPlatforms['facebook'] == true)
                  SizedBox(height: 3.h),
                _buildTwitterPreview(context, colorScheme),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLinkedInPreview(BuildContext context, ColorScheme colorScheme) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: const Color(0xFF0A66C2).withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: const Color(0xFF0A66C2).withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(2.w),
                decoration: BoxDecoration(
                  color: const Color(0xFF0A66C2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: CustomIconWidget(
                  iconName: 'business',
                  color: Colors.white,
                  size: 16,
                ),
              ),
              SizedBox(width: 2.w),
              Text(
                'LinkedIn',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: const Color(0xFF0A66C2),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                '${content.length}/3000',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: content.length > 3000
                      ? colorScheme.error
                      : colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          _buildMockProfile(context, 'SocialSync Pro', 'Enterprise Marketing'),
          SizedBox(height: 2.h),
          Text(
            content.isEmpty
                ? 'Your LinkedIn post will appear here...'
                : content,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: content.isEmpty
                  ? colorScheme.onSurface.withValues(alpha: 0.5)
                  : colorScheme.onSurface,
            ),
          ),
          if (attachments.isNotEmpty) ...[
            SizedBox(height: 2.h),
            _buildAttachmentPreview(context, colorScheme),
          ],
          SizedBox(height: 2.h),
          _buildEngagementButtons(context, colorScheme, 'linkedin'),
        ],
      ),
    );
  }

  Widget _buildFacebookPreview(BuildContext context, ColorScheme colorScheme) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: const Color(0xFF1877F2).withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: const Color(0xFF1877F2).withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(2.w),
                decoration: BoxDecoration(
                  color: const Color(0xFF1877F2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: CustomIconWidget(
                  iconName: 'facebook',
                  color: Colors.white,
                  size: 16,
                ),
              ),
              SizedBox(width: 2.w),
              Text(
                'Facebook',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: const Color(0xFF1877F2),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                '${content.length}/63206',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: content.length > 63206
                      ? colorScheme.error
                      : colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          _buildMockProfile(context, 'SocialSync Pro', '2 hours ago'),
          SizedBox(height: 2.h),
          Text(
            content.isEmpty
                ? 'Your Facebook post will appear here...'
                : content,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: content.isEmpty
                  ? colorScheme.onSurface.withValues(alpha: 0.5)
                  : colorScheme.onSurface,
            ),
          ),
          if (attachments.isNotEmpty) ...[
            SizedBox(height: 2.h),
            _buildAttachmentPreview(context, colorScheme),
          ],
          SizedBox(height: 2.h),
          _buildEngagementButtons(context, colorScheme, 'facebook'),
        ],
      ),
    );
  }

  Widget _buildTwitterPreview(BuildContext context, ColorScheme colorScheme) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.black.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(2.w),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: CustomIconWidget(
                  iconName: 'close',
                  color: Colors.white,
                  size: 16,
                ),
              ),
              SizedBox(width: 2.w),
              Text(
                'X (Twitter)',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: Colors.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                '${content.length}/280',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: content.length > 280
                      ? colorScheme.error
                      : colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          _buildMockProfile(context, '@SocialSyncPro', '2h'),
          SizedBox(height: 2.h),
          Text(
            content.isEmpty ? 'Your X post will appear here...' : content,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: content.isEmpty
                  ? colorScheme.onSurface.withValues(alpha: 0.5)
                  : colorScheme.onSurface,
            ),
          ),
          if (attachments.isNotEmpty) ...[
            SizedBox(height: 2.h),
            _buildAttachmentPreview(context, colorScheme),
          ],
          SizedBox(height: 2.h),
          _buildEngagementButtons(context, colorScheme, 'twitter'),
        ],
      ),
    );
  }

  Widget _buildMockProfile(BuildContext context, String name, String subtitle) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: colorScheme.primary.withValues(alpha: 0.1),
          child: CustomIconWidget(
            iconName: 'business',
            color: colorScheme.primary,
            size: 20,
          ),
        ),
        SizedBox(width: 3.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAttachmentPreview(
      BuildContext context, ColorScheme colorScheme) {
    if (attachments.isEmpty) return const SizedBox.shrink();

    return Container(
      height: 15.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: attachments.length,
        itemBuilder: (context, index) {
          final attachment = attachments[index];
          return Container(
            width: 20.w,
            margin: EdgeInsets.all(1.w),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: attachment['type'] == 'image'
                  ? CustomImageWidget(
                      imageUrl: attachment['url'] as String,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      color: colorScheme.surface,
                      child: Center(
                        child: CustomIconWidget(
                          iconName: attachment['type'] == 'video'
                              ? 'play_circle_outline'
                              : 'insert_drive_file',
                          color: colorScheme.primary,
                          size: 24,
                        ),
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEngagementButtons(
    BuildContext context,
    ColorScheme colorScheme,
    String platform,
  ) {
    final theme = Theme.of(context);

    List<Map<String, dynamic>> buttons = [];

    switch (platform) {
      case 'linkedin':
        buttons = [
          {'icon': 'thumb_up_outlined', 'label': 'Like'},
          {'icon': 'comment_outlined', 'label': 'Comment'},
          {'icon': 'share_outlined', 'label': 'Share'},
        ];
        break;
      case 'facebook':
        buttons = [
          {'icon': 'thumb_up_outlined', 'label': 'Like'},
          {'icon': 'comment_outlined', 'label': 'Comment'},
          {'icon': 'share_outlined', 'label': 'Share'},
        ];
        break;
      case 'twitter':
        buttons = [
          {'icon': 'chat_bubble_outline', 'label': 'Reply'},
          {'icon': 'repeat', 'label': 'Repost'},
          {'icon': 'favorite_border', 'label': 'Like'},
          {'icon': 'share_outlined', 'label': 'Share'},
        ];
        break;
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: buttons.map((button) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomIconWidget(
              iconName: button['icon'] as String,
              color: colorScheme.onSurface.withValues(alpha: 0.6),
              size: 16,
            ),
            SizedBox(width: 1.w),
            Text(
              button['label'] as String,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }
}
