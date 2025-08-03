import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class AccountDetailsWidget extends StatelessWidget {
  final Map<String, dynamic> account;
  final VoidCallback? onClose;

  const AccountDetailsWidget({
    super.key,
    required this.account,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      height: 85.h,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: colorScheme.outline,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Account Details',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onClose,
                  icon: CustomIconWidget(
                    iconName: 'close',
                    color: colorScheme.onSurface,
                    size: 24,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Account Overview
                  _buildSection(
                    context,
                    'Account Overview',
                    [
                      _buildDetailRow(context, 'Platform', account["platform"]),
                      _buildDetailRow(
                          context, 'Account Name', account["accountName"]),
                      _buildDetailRow(
                          context, 'Account ID', account["accountId"]),
                      _buildDetailRow(
                          context,
                          'Connection Status',
                          account["isConnected"] == true
                              ? 'Connected'
                              : 'Disconnected'),
                    ],
                  ),

                  SizedBox(height: 3.h),

                  // Posting Permissions
                  _buildSection(
                    context,
                    'Posting Permissions',
                    [
                      _buildPermissionRow(context, 'Create Posts',
                          account["permissions"]["createPosts"]),
                      _buildPermissionRow(context, 'Schedule Posts',
                          account["permissions"]["schedulePosts"]),
                      _buildPermissionRow(context, 'Upload Media',
                          account["permissions"]["uploadMedia"]),
                      _buildPermissionRow(context, 'Access Analytics',
                          account["permissions"]["accessAnalytics"]),
                    ],
                  ),

                  SizedBox(height: 3.h),

                  // API Status
                  _buildSection(
                    context,
                    'API Status',
                    [
                      _buildProgressRow(
                          context,
                          'Rate Limit Usage',
                          account["apiStatus"]["rateLimitUsed"],
                          account["apiStatus"]["rateLimitTotal"]),
                      _buildProgressRow(
                          context,
                          'Monthly Quota',
                          account["apiStatus"]["monthlyUsed"],
                          account["apiStatus"]["monthlyTotal"]),
                      _buildDetailRow(
                          context,
                          'Token Expires',
                          _formatTokenExpiry(
                              account["apiStatus"]["tokenExpiry"])),
                      _buildDetailRow(
                          context,
                          'Last API Call',
                          _formatLastApiCall(
                              account["apiStatus"]["lastApiCall"])),
                    ],
                  ),

                  SizedBox(height: 3.h),

                  // Account Statistics
                  _buildSection(
                    context,
                    'Account Statistics',
                    [
                      _buildDetailRow(context, 'Followers',
                          _formatNumber(account["followerCount"])),
                      _buildDetailRow(context, 'Following',
                          _formatNumber(account["followingCount"])),
                      _buildDetailRow(context, 'Posts Published',
                          account["postsPublished"].toString()),
                      _buildDetailRow(context, 'Last Post',
                          _formatLastPost(account["lastPostDate"])),
                    ],
                  ),

                  SizedBox(height: 4.h),

                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _refreshToken(context),
                          icon: CustomIconWidget(
                            iconName: 'refresh',
                            color: colorScheme.primary,
                            size: 20,
                          ),
                          label: const Text('Refresh Token'),
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _disconnectAccount(context),
                          icon: CustomIconWidget(
                            iconName: 'link_off',
                            color: colorScheme.onError,
                            size: 20,
                          ),
                          label: const Text('Disconnect'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colorScheme.error,
                            foregroundColor: colorScheme.onError,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
      BuildContext context, String title, List<Widget> children) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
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
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 2.h),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.only(bottom: 1.5.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionRow(
      BuildContext context, String permission, bool granted) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.only(bottom: 1.5.h),
      child: Row(
        children: [
          CustomIconWidget(
            iconName: granted ? 'check_circle' : 'cancel',
            color: granted ? colorScheme.tertiary : colorScheme.error,
            size: 20,
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Text(
              permission,
              style: theme.textTheme.bodyMedium,
            ),
          ),
          Text(
            granted ? 'Granted' : 'Denied',
            style: theme.textTheme.bodySmall?.copyWith(
              color: granted ? colorScheme.tertiary : colorScheme.error,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressRow(
      BuildContext context, String label, int used, int total) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final percentage = total > 0 ? (used / total) : 0.0;

    return Padding(
      padding: EdgeInsets.only(bottom: 2.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: theme.textTheme.bodyMedium,
              ),
              Text(
                '$used / $total',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
          SizedBox(height: 1.h),
          LinearProgressIndicator(
            value: percentage,
            backgroundColor: colorScheme.outline.withValues(alpha: 0.2),
            valueColor: AlwaysStoppedAnimation<Color>(
              percentage > 0.8 ? colorScheme.error : colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  String _formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toString();
  }

  String _formatTokenExpiry(DateTime expiry) {
    final now = DateTime.now();
    final difference = expiry.difference(now);

    if (difference.inDays > 0) {
      return '${difference.inDays} days';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hours';
    } else {
      return 'Expired';
    }
  }

  String _formatLastApiCall(DateTime lastCall) {
    final now = DateTime.now();
    final difference = now.difference(lastCall);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }

  String _formatLastPost(DateTime? lastPost) {
    if (lastPost == null) return 'Never';

    final now = DateTime.now();
    final difference = now.difference(lastPost);

    if (difference.inDays < 1) {
      return 'Today';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${(difference.inDays / 7).floor()} weeks ago';
    }
  }

  void _refreshToken(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Refresh Token'),
        content: const Text(
            'This will refresh the authentication token for this account. Continue?'),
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
                  content: Text('Token refreshed successfully'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: const Text('Refresh'),
          ),
        ],
      ),
    );
  }

  void _disconnectAccount(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Disconnect Account'),
        content: const Text(
            'This will disconnect the account and revoke all permissions. This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context); // Close details sheet
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Account disconnected successfully'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            child: const Text('Disconnect'),
          ),
        ],
      ),
    );
  }
}
