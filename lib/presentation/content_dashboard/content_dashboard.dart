import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_bottom_bar.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/dashboard_header_widget.dart';
import './widgets/recent_activity_widget.dart';
import './widgets/status_card_widget.dart';

class ContentDashboard extends StatefulWidget {
  const ContentDashboard({super.key});

  @override
  State<ContentDashboard> createState() => _ContentDashboardState();
}

class _ContentDashboardState extends State<ContentDashboard> {
  bool _isLoading = false;
  bool _isOffline = false;
  String _currentAccount = 'Marketing Team - Main';
  int _pendingApprovals = 3;

  // Mock data for dashboard
  final List<Map<String, dynamic>> _mockPosts = [
    {
      "id": 1,
      "title": "Q4 Product Launch Campaign",
      "content":
          "Excited to announce our latest product innovation! This revolutionary solution will transform how businesses approach digital transformation. Join us for the official launch event next week. #Innovation #ProductLaunch #DigitalTransformation",
      "thumbnail":
          "https://images.unsplash.com/photo-1460925895917-afdab827c52f?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
      "status": "scheduled",
      "platforms": ["linkedin", "facebook", "twitter"],
      "scheduledTime": "Dec 15, 2024 at 2:00 PM",
      "lastModified": "2 hours ago"
    },
    {
      "id": 2,
      "title": "Team Achievement Recognition",
      "content":
          "Congratulations to our amazing development team for achieving 99.9% uptime this quarter! Their dedication and expertise continue to drive our success. #TeamWork #Achievement #Excellence",
      "thumbnail":
          "https://images.unsplash.com/photo-1522071820081-009f0129c71c?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
      "status": "published",
      "platforms": ["linkedin"],
      "scheduledTime": null,
      "lastModified": "1 day ago"
    },
    {
      "id": 3,
      "title": "Industry Insights Report",
      "content":
          "Our latest market research reveals fascinating trends in enterprise software adoption. Download our comprehensive report to stay ahead of the competition. Link in bio. #MarketResearch #Insights #Enterprise",
      "thumbnail":
          "https://images.unsplash.com/photo-1551288049-bebda4e38f71?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
      "status": "failed",
      "platforms": ["facebook", "twitter"],
      "scheduledTime": "Dec 10, 2024 at 10:00 AM",
      "lastModified": "3 days ago"
    },
    {
      "id": 4,
      "title": "Customer Success Story",
      "content":
          "Amazing results from our client partnership! They achieved 300% ROI within 6 months of implementation. Read their full success story on our blog. #CustomerSuccess #ROI #Partnership",
      "thumbnail": null,
      "status": "draft",
      "platforms": ["linkedin", "facebook"],
      "scheduledTime": null,
      "lastModified": "5 hours ago"
    },
    {
      "id": 5,
      "title": "Holiday Season Greetings",
      "content":
          "Wishing all our clients, partners, and team members a wonderful holiday season! Thank you for making this year incredible. Looking forward to continued success in 2025. #HolidayGreetings #Gratitude #2025",
      "thumbnail":
          "https://images.unsplash.com/photo-1512389142860-9c449e58a543?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
      "status": "scheduled",
      "platforms": ["linkedin", "facebook", "twitter"],
      "scheduledTime": "Dec 24, 2024 at 9:00 AM",
      "lastModified": "1 hour ago"
    }
  ];

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _refreshData() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate refresh with haptic feedback
    await Future.delayed(const Duration(milliseconds: 800));

    setState(() {
      _isLoading = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Dashboard refreshed successfully'),
          duration: Duration(seconds: 2)));
    }
  }

  void _handleNotificationTap() {
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => Container(
            height: MediaQuery.of(context).size.height * 0.7,
            decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20))),
            child: Column(children: [
              Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.outline,
                      borderRadius: BorderRadius.circular(2))),
              Padding(
                  padding: EdgeInsets.all(4.w),
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Notifications',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.w600)),
                        if (_pendingApprovals > 0)
                          Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 3.w, vertical: 1.h),
                              decoration: BoxDecoration(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .error
                                      .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12)),
                              child: Text('$_pendingApprovals pending',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelMedium
                                      ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .error,
                                          fontWeight: FontWeight.w600))),
                      ])),
              Expanded(
                  child: _pendingApprovals > 0
                      ? _buildNotificationsList()
                      : _buildEmptyNotifications()),
            ])));
  }

  Widget _buildNotificationsList() {
    final notifications = [
      {
        'title': 'Post Approval Required',
        'message':
            'Q4 Product Launch Campaign needs approval before publishing',
        'time': '2 hours ago',
        'type': 'approval'
      },
      {
        'title': 'Scheduled Post Failed',
        'message': 'Industry Insights Report failed to publish on Facebook',
        'time': '1 day ago',
        'type': 'error'
      },
      {
        'title': 'Post Published Successfully',
        'message': 'Team Achievement Recognition was published on LinkedIn',
        'time': '1 day ago',
        'type': 'success'
      },
    ];

    return ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 4.w),
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          final notification = notifications[index];
          return Container(
              margin: EdgeInsets.only(bottom: 2.h),
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: Theme.of(context)
                          .colorScheme
                          .outline
                          .withValues(alpha: 0.2))),
              child: Row(children: [
                Container(
                    width: 10.w,
                    height: 10.w,
                    decoration: BoxDecoration(
                        color: _getNotificationColor(
                                notification['type'] as String)
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20)),
                    child: CustomIconWidget(
                        iconName: _getNotificationIcon(
                            notification['type'] as String),
                        size: 20,
                        color: _getNotificationColor(
                            notification['type'] as String))),
                SizedBox(width: 3.w),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(notification['title'] as String,
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(fontWeight: FontWeight.w600)),
                      SizedBox(height: 0.5.h),
                      Text(notification['message'] as String,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withValues(alpha: 0.7))),
                      SizedBox(height: 0.5.h),
                      Text(notification['time'] as String,
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall
                              ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withValues(alpha: 0.5))),
                    ])),
              ]));
        });
  }

  Widget _buildEmptyNotifications() {
    return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      CustomIconWidget(
          iconName: 'notifications_none',
          size: 48,
          color:
              Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3)),
      SizedBox(height: 2.h),
      Text('No new notifications',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.6))),
    ]));
  }

  Color _getNotificationColor(String type) {
    switch (type) {
      case 'approval':
        return Theme.of(context).colorScheme.primary;
      case 'error':
        return Theme.of(context).colorScheme.error;
      case 'success':
        return Theme.of(context).colorScheme.tertiary;
      default:
        return Theme.of(context).colorScheme.outline;
    }
  }

  String _getNotificationIcon(String type) {
    switch (type) {
      case 'approval':
        return 'pending_actions';
      case 'error':
        return 'error_outline';
      case 'success':
        return 'check_circle_outline';
      default:
        return 'info_outline';
    }
  }

  void _handleAccountSwitcher() {
    showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        builder: (context) => Container(
            decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20))),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.outline,
                      borderRadius: BorderRadius.circular(2))),
              Padding(
                  padding: EdgeInsets.all(4.w),
                  child: Text('Switch Account',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w600))),
              ListTile(
                  leading: CircleAvatar(
                      backgroundColor: Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: 0.1),
                      child: CustomIconWidget(
                          iconName: 'business',
                          size: 20,
                          color: Theme.of(context).colorScheme.primary)),
                  title: const Text('Marketing Team - Main'),
                  subtitle: const Text('3 connected platforms'),
                  trailing: _currentAccount == 'Marketing Team - Main'
                      ? CustomIconWidget(
                          iconName: 'check_circle',
                          size: 20,
                          color: Theme.of(context).colorScheme.primary)
                      : null,
                  onTap: () {
                    setState(() {
                      _currentAccount = 'Marketing Team - Main';
                    });
                    Navigator.pop(context);
                  }),
              ListTile(
                  leading: CircleAvatar(
                      backgroundColor: Theme.of(context)
                          .colorScheme
                          .secondary
                          .withValues(alpha: 0.1),
                      child: CustomIconWidget(
                          iconName: 'campaign',
                          size: 20,
                          color: Theme.of(context).colorScheme.secondary)),
                  title: const Text('Brand Communications'),
                  subtitle: const Text('2 connected platforms'),
                  trailing: _currentAccount == 'Brand Communications'
                      ? CustomIconWidget(
                          iconName: 'check_circle',
                          size: 20,
                          color: Theme.of(context).colorScheme.primary)
                      : null,
                  onTap: () {
                    setState(() {
                      _currentAccount = 'Brand Communications';
                    });
                    Navigator.pop(context);
                  }),
              SizedBox(height: 2.h),
            ])));
  }

  int _getScheduledPostsCount() {
    return _mockPosts.where((post) => post['status'] == 'scheduled').length;
  }

  int _getPendingApprovalsCount() {
    return _pendingApprovals;
  }

  int _getFailedPostsCount() {
    return _mockPosts.where((post) => post['status'] == 'failed').length;
  }

  int _getDraftCount() {
    return _mockPosts.where((post) => post['status'] == 'draft').length;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
        backgroundColor: colorScheme.surface,
        body: SafeArea(
            child: RefreshIndicator(
                onRefresh: _refreshData,
                child: CustomScrollView(slivers: [
                  SliverToBoxAdapter(
                      child: DashboardHeaderWidget(
                          currentAccount: _currentAccount,
                          pendingApprovals: _pendingApprovals,
                          onNotificationTap: _handleNotificationTap,
                          onAccountSwitcher: _handleAccountSwitcher)),
                  if (_isOffline)
                    SliverToBoxAdapter(
                        child: Container(
                            margin: EdgeInsets.all(4.w),
                            padding: EdgeInsets.all(3.w),
                            decoration: BoxDecoration(
                                color: colorScheme.error.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                    color: colorScheme.error
                                        .withValues(alpha: 0.3))),
                            child: Row(children: [
                              CustomIconWidget(
                                  iconName: 'wifi_off',
                                  size: 20,
                                  color: colorScheme.error),
                              SizedBox(width: 2.w),
                              Expanded(
                                  child: Text(
                                      'You\'re offline. Showing cached data.',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                              color: colorScheme.error))),
                            ]))),
                  SliverToBoxAdapter(
                      child: Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: 4.w, vertical: 2.h),
                          child: Text('Overview',
                              style: theme.textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w600)))),
                  SliverToBoxAdapter(
                      child: Column(children: [
                    StatusCardWidget(
                        title: 'Posts Today',
                        count: _getScheduledPostsCount().toString(),
                        platformIcons: const [
                          'business',
                          'facebook',
                          'alternate_email'
                        ],
                        onTap: () =>
                            Navigator.pushNamed(context, '/content-calendar')),
                    StatusCardWidget(
                        title: 'Pending Approval',
                        count: _getPendingApprovalsCount().toString(),
                        badgeColor: colorScheme.error,
                        badgeText: 'Action Required',
                        onTap: _handleNotificationTap),
                    StatusCardWidget(
                        title: 'Failed Posts',
                        count: _getFailedPostsCount().toString(),
                        badgeColor: colorScheme.error,
                        badgeText: _getFailedPostsCount() > 0
                            ? 'Needs Attention'
                            : null,
                        onTap: () =>
                            Navigator.pushNamed(context, '/post-analytics')),
                    StatusCardWidget(
                        title: 'Draft Count',
                        count: _getDraftCount().toString(),
                        onTap: () =>
                            Navigator.pushNamed(context, '/post-creation')),
                  ])),
                  SliverToBoxAdapter(
                      child: RecentActivityWidget(
                          posts: _mockPosts, onRefresh: _refreshData)),
                  SliverToBoxAdapter(child: SizedBox(height: 10.h)),
                ]))),
        floatingActionButton: FloatingActionButton(
            onPressed: () => Navigator.pushNamed(context, '/post-creation'),
            backgroundColor: colorScheme.primary,
            foregroundColor: colorScheme.onPrimary,
            child: CustomIconWidget(
                iconName: 'add', size: 24, color: colorScheme.onPrimary)),
        bottomNavigationBar: CustomBottomBar(
            currentIndex: 0,
            onTap: (index) {
              switch (index) {
                case 0:
                  // Already on dashboard
                  break;
                case 1:
                  Navigator.pushNamed(context, '/post-creation');
                  break;
                case 2:
                  Navigator.pushNamed(context, '/content-calendar');
                  break;
                case 3:
                  Navigator.pushNamed(context, '/post-analytics');
                  break;
                case 4:
                  Navigator.pushNamed(context, '/account-management');
                  break;
              }
            }));
  }
}
