import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_bottom_bar.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/calendar_grid_widget.dart';
import './widgets/calendar_header_widget.dart';
import './widgets/filter_bottom_sheet.dart';
import './widgets/post_preview_sheet.dart';

class ContentCalendar extends StatefulWidget {
  const ContentCalendar({super.key});

  @override
  State<ContentCalendar> createState() => _ContentCalendarState();
}

class _ContentCalendarState extends State<ContentCalendar>
    with TickerProviderStateMixin {
  DateTime _currentDate = DateTime.now();
  bool _isWeekView = false;
  List<String> _selectedPlatforms = [];
  List<String> _selectedStatuses = [];
  List<String> _selectedTeamMembers = [];
  bool _isLoading = false;

  // Mock data for scheduled posts
  final List<Map<String, dynamic>> _allPosts = [
    {
      "id": 1,
      "title": "Q4 Marketing Campaign Launch",
      "content":
          "Excited to announce our new product line launching this quarter! Our team has been working tirelessly to bring you innovative solutions that will transform your workflow. Stay tuned for more updates and exclusive previews.",
      "platform": "LinkedIn",
      "status": "scheduled",
      "scheduledTime": DateTime.now().add(const Duration(days: 1, hours: 9)),
      "timezone": "EST",
      "author": "Sarah Johnson",
      "hashtags": ["#Marketing", "#ProductLaunch", "#Innovation", "#Q4Goals"],
      "media": [
        "https://images.unsplash.com/photo-1460925895917-afdab827c52f?w=500&h=300&fit=crop",
        "https://images.unsplash.com/photo-1551288049-bebda4e38f71?w=500&h=300&fit=crop"
      ],
      "metrics": {"likes": 245, "comments": 32, "shares": 18, "reach": 1250}
    },
    {
      "id": 2,
      "title": "Team Achievement Spotlight",
      "content":
          "Congratulations to our amazing development team for achieving 99.9% uptime this month! Their dedication to excellence continues to drive our success.",
      "platform": "Facebook",
      "status": "published",
      "scheduledTime":
          DateTime.now().subtract(const Duration(days: 2, hours: 14)),
      "timezone": "EST",
      "author": "Michael Chen",
      "hashtags": ["#TeamWork", "#Achievement", "#Excellence"],
      "media": [
        "https://images.unsplash.com/photo-1522071820081-009f0129c71c?w=500&h=300&fit=crop"
      ],
      "metrics": {"likes": 189, "comments": 24, "shares": 12, "reach": 890}
    },
    {
      "id": 3,
      "title": "Industry Insights Thread",
      "content":
          "🧵 Thread: 5 key trends shaping the future of enterprise software in 2024. Let's dive into what's driving innovation in our industry.",
      "platform": "X",
      "status": "draft",
      "scheduledTime": DateTime.now().add(const Duration(days: 3, hours: 15)),
      "timezone": "EST",
      "author": "Emily Rodriguez",
      "hashtags": ["#TechTrends", "#Enterprise", "#Innovation", "#2024Trends"],
      "media": null
    },
    {
      "id": 4,
      "title": "Customer Success Story",
      "content":
          "Amazing results from our client partnership! See how we helped increase their operational efficiency by 40% in just 6 months.",
      "platform": "LinkedIn",
      "status": "scheduled",
      "scheduledTime": DateTime.now().add(const Duration(days: 5, hours: 11)),
      "timezone": "EST",
      "author": "David Kim",
      "hashtags": ["#CustomerSuccess", "#Results", "#Partnership"],
      "media": [
        "https://images.unsplash.com/photo-1553484771-371a605b060b?w=500&h=300&fit=crop"
      ]
    },
    {
      "id": 5,
      "title": "Weekly Motivation",
      "content":
          "Monday motivation: Every expert was once a beginner. Every pro was once an amateur. Keep pushing forward! 💪",
      "platform": "Facebook",
      "status": "failed",
      "scheduledTime":
          DateTime.now().subtract(const Duration(days: 1, hours: 8)),
      "timezone": "EST",
      "author": "Jessica Taylor",
      "hashtags": ["#MondayMotivation", "#Growth", "#Success"],
      "media": null
    },
    {
      "id": 6,
      "title": "Product Feature Highlight",
      "content":
          "New feature alert! 🚀 Our latest dashboard update includes real-time collaboration tools that will streamline your team's workflow.",
      "platform": "X",
      "status": "scheduled",
      "scheduledTime": DateTime.now().add(const Duration(days: 7, hours: 13)),
      "timezone": "EST",
      "author": "Sarah Johnson",
      "hashtags": ["#ProductUpdate", "#NewFeature", "#Collaboration"],
      "media": [
        "https://images.unsplash.com/photo-1551650975-87deedd944c3?w=500&h=300&fit=crop"
      ]
    }
  ];

  List<Map<String, dynamic>> get _filteredPosts {
    return _allPosts.where((post) {
      bool platformMatch = _selectedPlatforms.isEmpty ||
          _selectedPlatforms.contains(post['platform']);
      bool statusMatch = _selectedStatuses.isEmpty ||
          _selectedStatuses.contains(post['status']);
      bool authorMatch = _selectedTeamMembers.isEmpty ||
          _selectedTeamMembers.contains(post['author']);

      return platformMatch && statusMatch && authorMatch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
        backgroundColor: colorScheme.surface,
        body: SafeArea(
            child: RefreshIndicator(
                onRefresh: _refreshCalendar,
                color: colorScheme.primary,
                child: Column(children: [
                  // Calendar header
                  CalendarHeaderWidget(
                      currentDate: _currentDate,
                      isWeekView: _isWeekView,
                      onToggleView: _toggleView,
                      onTodayPressed: _goToToday,
                      onPreviousMonth: _previousMonth,
                      onNextMonth: _nextMonth,
                      onFilterPressed: _showFilterSheet),

                  // Calendar grid
                  Expanded(
                      child: _isLoading
                          ? _buildLoadingState(context)
                          : CalendarGridWidget(
                              currentDate: _currentDate,
                              isWeekView: _isWeekView,
                              posts: _filteredPosts,
                              onDateTap: _onDateTap,
                              onPostTap: _onPostTap,
                              onPostDragEnd: _onPostDragEnd)),
                ]))),

        // Bottom navigation
        bottomNavigationBar: CustomBottomBar(
            currentIndex: 2, // Calendar tab
            onTap: _onBottomNavTap),

        // Floating action button for quick post creation
        floatingActionButton: FloatingActionButton(
            onPressed: _createNewPost,
            backgroundColor: colorScheme.primary,
            foregroundColor: colorScheme.onPrimary,
            child: CustomIconWidget(
                iconName: 'add', color: colorScheme.onPrimary, size: 24)));
  }

  Widget _buildLoadingState(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      CircularProgressIndicator(color: colorScheme.primary),
      SizedBox(height: 2.h),
      Text('Loading calendar...',
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: colorScheme.onSurface.withValues(alpha: 0.7))),
    ]));
  }

  void _toggleView() {
    setState(() {
      _isWeekView = !_isWeekView;
    });
  }

  void _goToToday() {
    setState(() {
      _currentDate = DateTime.now();
    });
  }

  void _previousMonth() {
    setState(() {
      if (_isWeekView) {
        _currentDate = _currentDate.subtract(const Duration(days: 7));
      } else {
        _currentDate = DateTime(_currentDate.year, _currentDate.month - 1, 1);
      }
    });
  }

  void _nextMonth() {
    setState(() {
      if (_isWeekView) {
        _currentDate = _currentDate.add(const Duration(days: 7));
      } else {
        _currentDate = DateTime(_currentDate.year, _currentDate.month + 1, 1);
      }
    });
  }

  void _showFilterSheet() {
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => FilterBottomSheet(
            selectedPlatforms: _selectedPlatforms,
            selectedStatuses: _selectedStatuses,
            selectedTeamMembers: _selectedTeamMembers,
            onApplyFilters: _applyFilters,
            onClearFilters: _clearFilters));
  }

  void _applyFilters(
      List<String> platforms, List<String> statuses, List<String> teamMembers) {
    setState(() {
      _selectedPlatforms = platforms;
      _selectedStatuses = statuses;
      _selectedTeamMembers = teamMembers;
    });

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Filters applied successfully'),
        duration: const Duration(seconds: 2),
        backgroundColor: Theme.of(context).colorScheme.primary));
  }

  void _clearFilters() {
    setState(() {
      _selectedPlatforms.clear();
      _selectedStatuses.clear();
      _selectedTeamMembers.clear();
    });
  }

  Future<void> _refreshCalendar() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _isLoading = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Calendar refreshed'),
        duration: const Duration(seconds: 2),
        backgroundColor: Theme.of(context).colorScheme.tertiary));
  }

  void _onDateTap(DateTime date) {
    // Navigate to post creation with pre-selected date
    Navigator.pushNamed(context, '/post-creation',
        arguments: {'selectedDate': date});
  }

  void _onPostTap(Map<String, dynamic> post) {
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => PostPreviewSheet(
            post: post,
            onEdit: () {
              Navigator.of(context).pop();
              _editPost(post);
            },
            onDelete: () {
              Navigator.of(context).pop();
              _deletePost(post);
            },
            onDuplicate: () {
              Navigator.of(context).pop();
              _duplicatePost(post);
            },
            onClose: () => Navigator.of(context).pop()));
  }

  void _onPostDragEnd(Map<String, dynamic> post, DateTime newDate) {
    setState(() {
      final postIndex = _allPosts.indexWhere((p) => p['id'] == post['id']);
      if (postIndex != -1) {
        _allPosts[postIndex]['scheduledTime'] = newDate;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Post rescheduled successfully'),
        duration: const Duration(seconds: 2),
        backgroundColor: Theme.of(context).colorScheme.tertiary));
  }

  void _editPost(Map<String, dynamic> post) {
    Navigator.pushNamed(context, '/post-creation',
        arguments: {'editPost': post});
  }

  void _deletePost(Map<String, dynamic> post) {
    showDialog(
        context: context,
        builder: (context) => AlertDialog(
                title: const Text('Delete Post'),
                content:
                    Text('Are you sure you want to delete "${post['title']}"?'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel')),
                  ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _allPosts.removeWhere((p) => p['id'] == post['id']);
                        });
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text('Post deleted successfully'),
                            duration: const Duration(seconds: 2),
                            backgroundColor:
                                Theme.of(context).colorScheme.error));
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.error),
                      child: const Text('Delete')),
                ]));
  }

  void _duplicatePost(Map<String, dynamic> post) {
    final duplicatedPost = Map<String, dynamic>.from(post);
    duplicatedPost['id'] = _allPosts.length + 1;
    duplicatedPost['title'] = '${post['title']} (Copy)';
    duplicatedPost['status'] = 'draft';
    duplicatedPost['scheduledTime'] =
        DateTime.now().add(const Duration(hours: 1));

    setState(() {
      _allPosts.add(duplicatedPost);
    });

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Post duplicated successfully'),
        duration: const Duration(seconds: 2),
        backgroundColor: Theme.of(context).colorScheme.tertiary));
  }

  void _createNewPost() {
    Navigator.pushNamed(context, '/post-creation');
  }

  void _onBottomNavTap(int index) {
    switch (index) {
      case 0:
        Navigator.pushNamedAndRemoveUntil(
            context, '/content-dashboard', (route) => false);
        break;
      case 1:
        Navigator.pushNamedAndRemoveUntil(
            context, '/post-creation', (route) => false);
        break;
      case 2:
        // Already on calendar
        break;
      case 3:
        Navigator.pushNamedAndRemoveUntil(
            context, '/post-analytics', (route) => false);
        break;
      case 4:
        Navigator.pushNamedAndRemoveUntil(
            context, '/account-management', (route) => false);
        break;
    }
  }
}
