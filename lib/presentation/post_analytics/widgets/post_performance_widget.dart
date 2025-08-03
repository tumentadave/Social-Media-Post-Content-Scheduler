import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class PostPerformanceWidget extends StatefulWidget {
  final List<Map<String, dynamic>> posts;
  final Function(Map<String, dynamic>) onPostTap;

  const PostPerformanceWidget({
    super.key,
    required this.posts,
    required this.onPostTap,
  });

  @override
  State<PostPerformanceWidget> createState() => _PostPerformanceWidgetState();
}

class _PostPerformanceWidgetState extends State<PostPerformanceWidget> {
  final Map<String, bool> _expandedPosts = {};

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Individual Post Performance',
            style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 2.h),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.posts.length,
            separatorBuilder: (context, index) => SizedBox(height: 2.h),
            itemBuilder: (context, index) {
              final post = widget.posts[index];
              final postId = post['id']?.toString() ?? index.toString();
              final isExpanded = _expandedPosts[postId] ?? false;

              return _buildPostCard(post, isExpanded, postId);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPostCard(
      Map<String, dynamic> post, bool isExpanded, String postId) {
    return GestureDetector(
      onTap: () => widget.onPostTap(post),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color:
                AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.2),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.lightTheme.colorScheme.shadow
                  .withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            // Post Header
            Container(
              padding: EdgeInsets.all(4.w),
              child: Row(
                children: [
                  // Post Thumbnail
                  Container(
                    width: 15.w,
                    height: 15.w,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppTheme.lightTheme.colorScheme.outline
                            .withValues(alpha: 0.2),
                        width: 1,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: post['thumbnail'] != null
                          ? CustomImageWidget(
                              imageUrl: post['thumbnail'] as String,
                              width: 15.w,
                              height: 15.w,
                              fit: BoxFit.cover,
                            )
                          : Container(
                              color: AppTheme
                                  .lightTheme.colorScheme.primaryContainer,
                              child: Center(
                                child: CustomIconWidget(
                                  iconName: 'image',
                                  color:
                                      AppTheme.lightTheme.colorScheme.primary,
                                  size: 24,
                                ),
                              ),
                            ),
                    ),
                  ),

                  SizedBox(width: 3.w),

                  // Post Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          post['content']?.toString() ?? 'No content',
                          style: AppTheme.lightTheme.textTheme.bodyMedium
                              ?.copyWith(
                            color: AppTheme.lightTheme.colorScheme.onSurface,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 1.h),
                        Row(
                          children: [
                            _buildPlatformBadge(
                                post['platform']?.toString() ?? 'Unknown'),
                            SizedBox(width: 2.w),
                            Text(
                              post['publishedAt']?.toString() ?? 'Unknown date',
                              style: AppTheme.lightTheme.textTheme.bodySmall
                                  ?.copyWith(
                                color: AppTheme.lightTheme.colorScheme.onSurface
                                    .withValues(alpha: 0.7),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Expand Button
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _expandedPosts[postId] = !isExpanded;
                      });
                    },
                    child: Container(
                      padding: EdgeInsets.all(2.w),
                      child: CustomIconWidget(
                        iconName: isExpanded
                            ? 'keyboard_arrow_up'
                            : 'keyboard_arrow_down',
                        color: AppTheme.lightTheme.colorScheme.onSurface
                            .withValues(alpha: 0.6),
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Quick Metrics
            Container(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildQuickMetric(
                    'Reach',
                    post['reach']?.toString() ?? '0',
                    'visibility',
                    AppTheme.lightTheme.colorScheme.primary,
                  ),
                  _buildQuickMetric(
                    'Likes',
                    post['likes']?.toString() ?? '0',
                    'favorite',
                    AppTheme.lightTheme.colorScheme.tertiary,
                  ),
                  _buildQuickMetric(
                    'Comments',
                    post['comments']?.toString() ?? '0',
                    'comment',
                    AppTheme.lightTheme.colorScheme.secondary,
                  ),
                  _buildQuickMetric(
                    'Shares',
                    post['shares']?.toString() ?? '0',
                    'share',
                    AppTheme.lightTheme.colorScheme.primary,
                  ),
                ],
              ),
            ),

            // Expanded Details
            if (isExpanded) ...[
              Divider(
                color: AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.2),
                height: 1,
              ),
              Container(
                padding: EdgeInsets.all(4.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Detailed Analytics',
                      style:
                          AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 2.h),

                    // Detailed Metrics Grid
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      childAspectRatio: 2.5,
                      crossAxisSpacing: 3.w,
                      mainAxisSpacing: 2.h,
                      children: [
                        _buildDetailedMetric('Engagement Rate',
                            '${post['engagementRate'] ?? 0}%'),
                        _buildDetailedMetric(
                            'Click Rate', '${post['clickRate'] ?? 0}%'),
                        _buildDetailedMetric(
                            'Save Rate', '${post['saveRate'] ?? 0}%'),
                        _buildDetailedMetric(
                            'Share Rate', '${post['shareRate'] ?? 0}%'),
                      ],
                    ),

                    SizedBox(height: 2.h),

                    // Performance Score
                    Container(
                      padding: EdgeInsets.all(3.w),
                      decoration: BoxDecoration(
                        color: AppTheme.lightTheme.colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          CustomIconWidget(
                            iconName: 'analytics',
                            color: AppTheme.lightTheme.colorScheme.primary,
                            size: 24,
                          ),
                          SizedBox(width: 3.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Performance Score',
                                  style: AppTheme
                                      .lightTheme.textTheme.bodyMedium
                                      ?.copyWith(
                                    color:
                                        AppTheme.lightTheme.colorScheme.primary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  '${post['performanceScore'] ?? 0}/100',
                                  style: AppTheme
                                      .lightTheme.textTheme.titleMedium
                                      ?.copyWith(
                                    color:
                                        AppTheme.lightTheme.colorScheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPlatformBadge(String platform) {
    final platformColor = _getPlatformColor(platform);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
      decoration: BoxDecoration(
        color: platformColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: platformColor.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Text(
        platform,
        style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
          color: platformColor,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildQuickMetric(
      String label, String value, String iconName, Color color) {
    return Column(
      children: [
        CustomIconWidget(
          iconName: iconName,
          color: color,
          size: 20,
        ),
        SizedBox(height: 0.5.h),
        Text(
          value,
          style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          label,
          style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurface
                .withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailedMetric(String label, String value) {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 0.5.h),
          Text(
            label,
            style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurface
                  .withValues(alpha: 0.7),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Color _getPlatformColor(String platform) {
    switch (platform.toLowerCase()) {
      case 'linkedin':
        return const Color(0xFF0077B5);
      case 'facebook':
        return const Color(0xFF1877F2);
      case 'x':
      case 'twitter':
        return const Color(0xFF000000);
      default:
        return AppTheme.lightTheme.colorScheme.primary;
    }
  }
}
