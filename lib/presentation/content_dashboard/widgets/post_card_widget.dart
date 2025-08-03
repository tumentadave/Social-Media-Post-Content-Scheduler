import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class PostCardWidget extends StatelessWidget {
  final Map<String, dynamic> post;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onDuplicate;
  final VoidCallback? onAnalytics;
  final VoidCallback? onShare;

  const PostCardWidget({
    super.key,
    required this.post,
    this.onEdit,
    this.onDelete,
    this.onDuplicate,
    this.onAnalytics,
    this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Dismissible(
      key: Key(post['id'].toString()),
      background: _buildSwipeBackground(context, true),
      secondaryBackground: _buildSwipeBackground(context, false),
      onDismissed: (direction) {
        if (direction == DismissDirection.startToEnd) {
          onEdit?.call();
        } else {
          onDelete?.call();
        }
      },
      child: GestureDetector(
        onLongPress: () => _showContextMenu(context),
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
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
              if (post['thumbnail'] != null) _buildThumbnail(context),
              Padding(
                padding: EdgeInsets.all(4.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context),
                    SizedBox(height: 2.h),
                    _buildContent(context),
                    SizedBox(height: 2.h),
                    _buildFooter(context),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnail(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
      child: CustomImageWidget(
        imageUrl: post['thumbnail'] as String,
        width: double.infinity,
        height: 20.h,
        fit: BoxFit.cover,
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              _buildStatusIndicator(context),
              SizedBox(width: 2.w),
              Expanded(
                child: Text(
                  post['title'] as String? ?? 'Untitled Post',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        _buildPlatformBadges(context),
      ],
    );
  }

  Widget _buildStatusIndicator(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final status = post['status'] as String? ?? 'draft';

    Color statusColor;
    String statusIcon;

    switch (status.toLowerCase()) {
      case 'published':
        statusColor = colorScheme.tertiary;
        statusIcon = 'check_circle';
        break;
      case 'scheduled':
        statusColor = colorScheme.primary;
        statusIcon = 'schedule';
        break;
      case 'failed':
        statusColor = colorScheme.error;
        statusIcon = 'error';
        break;
      default:
        statusColor = colorScheme.outline;
        statusIcon = 'edit';
    }

    return Container(
      width: 8.w,
      height: 8.w,
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: CustomIconWidget(
        iconName: statusIcon,
        size: 16,
        color: statusColor,
      ),
    );
  }

  Widget _buildPlatformBadges(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final platforms = (post['platforms'] as List<dynamic>?) ?? [];

    return Row(
      children: platforms.map<Widget>((platform) {
        String iconName;
        switch (platform.toString().toLowerCase()) {
          case 'linkedin':
            iconName = 'business';
            break;
          case 'facebook':
            iconName = 'facebook';
            break;
          case 'twitter':
          case 'x':
            iconName = 'alternate_email';
            break;
          default:
            iconName = 'public';
        }

        return Container(
          margin: EdgeInsets.only(left: 1.w),
          padding: EdgeInsets.all(1.w),
          decoration: BoxDecoration(
            color: colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: CustomIconWidget(
            iconName: iconName,
            size: 14,
            color: colorScheme.primary,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildContent(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Text(
      post['content'] as String? ?? 'No content available',
      style: theme.textTheme.bodyMedium?.copyWith(
        color: colorScheme.onSurface.withValues(alpha: 0.8),
      ),
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildFooter(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final scheduledTime = post['scheduledTime'] as String?;
    final lastModified = post['lastModified'] as String?;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            scheduledTime != null
                ? 'Scheduled: $scheduledTime'
                : lastModified != null
                    ? 'Modified: $lastModified'
                    : 'Draft',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.6),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        GestureDetector(
          onTap: () => _showContextMenu(context),
          child: Container(
            padding: EdgeInsets.all(2.w),
            child: CustomIconWidget(
              iconName: 'more_vert',
              size: 18,
              color: colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSwipeBackground(BuildContext context, bool isEdit) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: isEdit ? colorScheme.primary : colorScheme.error,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: isEdit ? Alignment.centerLeft : Alignment.centerRight,
      padding: EdgeInsets.symmetric(horizontal: 6.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomIconWidget(
            iconName: isEdit ? 'edit' : 'delete',
            size: 24,
            color: Colors.white,
          ),
          SizedBox(height: 1.h),
          Text(
            isEdit ? 'Edit' : 'Delete',
            style: theme.textTheme.labelMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  void _showContextMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.outline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'content_copy',
                size: 24,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              title: const Text('Duplicate'),
              onTap: () {
                Navigator.pop(context);
                onDuplicate?.call();
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'analytics',
                size: 24,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              title: const Text('View Analytics'),
              onTap: () {
                Navigator.pop(context);
                onAnalytics?.call();
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'share',
                size: 24,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              title: const Text('Share'),
              onTap: () {
                Navigator.pop(context);
                onShare?.call();
              },
            ),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }
}
