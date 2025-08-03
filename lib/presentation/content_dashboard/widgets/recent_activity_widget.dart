import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';
import './post_card_widget.dart';

class RecentActivityWidget extends StatelessWidget {
  final List<Map<String, dynamic>> posts;
  final VoidCallback? onRefresh;

  const RecentActivityWidget({
    super.key,
    required this.posts,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Activity',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (onRefresh != null)
                GestureDetector(
                  onTap: onRefresh,
                  child: Container(
                    padding: EdgeInsets.all(2.w),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: CustomIconWidget(
                      iconName: 'refresh',
                      size: 20,
                      color: colorScheme.primary,
                    ),
                  ),
                ),
            ],
          ),
        ),
        posts.isEmpty ? _buildEmptyState(context) : _buildPostsList(context),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(8.w),
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 20.w,
            height: 20.w,
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(40),
            ),
            child: CustomIconWidget(
              iconName: 'post_add',
              size: 40,
              color: colorScheme.primary,
            ),
          ),
          SizedBox(height: 3.h),
          Text(
            'Create Your First Post',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            'Start managing your social media presence by creating and scheduling your first post across multiple platforms.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.7),
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 3.h),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pushNamed(context, '/post-creation');
            },
            icon: CustomIconWidget(
              iconName: 'add',
              size: 20,
              color: colorScheme.onPrimary,
            ),
            label: const Text('Create Post'),
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.5.h),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostsList(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: posts.length,
      itemBuilder: (context, index) {
        final post = posts[index];
        return PostCardWidget(
          post: post,
          onEdit: () => _handleEdit(context, post),
          onDelete: () => _handleDelete(context, post),
          onDuplicate: () => _handleDuplicate(context, post),
          onAnalytics: () => _handleAnalytics(context, post),
          onShare: () => _handleShare(context, post),
        );
      },
    );
  }

  void _handleEdit(BuildContext context, Map<String, dynamic> post) {
    Navigator.pushNamed(
      context,
      '/post-creation',
      arguments: {'postId': post['id'], 'mode': 'edit'},
    );
  }

  void _handleDelete(BuildContext context, Map<String, dynamic> post) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Post'),
        content: const Text(
            'Are you sure you want to delete this post? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Post deleted successfully'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _handleDuplicate(BuildContext context, Map<String, dynamic> post) {
    Navigator.pushNamed(
      context,
      '/post-creation',
      arguments: {'duplicateFrom': post['id']},
    );
  }

  void _handleAnalytics(BuildContext context, Map<String, dynamic> post) {
    Navigator.pushNamed(
      context,
      '/post-analytics',
      arguments: {'postId': post['id']},
    );
  }

  void _handleShare(BuildContext context, Map<String, dynamic> post) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Share functionality will be implemented'),
        duration: Duration(seconds: 2),
      ),
    );
  }
}
