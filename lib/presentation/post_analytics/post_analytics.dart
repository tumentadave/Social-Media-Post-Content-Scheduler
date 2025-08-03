import 'dart:convert';
import 'dart:html' as html if (dart.library.html) 'dart:html';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_bottom_bar.dart';
import './widgets/analytics_header_widget.dart';
import './widgets/date_range_picker_widget.dart';
import './widgets/kpi_cards_widget.dart';
import './widgets/platform_analytics_widget.dart';
import './widgets/post_performance_widget.dart';

class PostAnalytics extends StatefulWidget {
  const PostAnalytics({super.key});

  @override
  State<PostAnalytics> createState() => _PostAnalyticsState();
}

class _PostAnalyticsState extends State<PostAnalytics>
    with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = false;
  String _selectedDateRange = 'Last 30 days';
  DateTime _lastUpdated = DateTime.now();

  // Mock data for analytics
  final Map<String, dynamic> _kpiData = {
    "totalReach": "2.4M",
    "reachChange": "+12.5%",
    "engagementRate": 4.8,
    "engagementChange": "+8.2%",
    "ctrRate": 2.1,
    "ctrChange": "-3.1%",
    "bestPlatform": "LinkedIn",
    "platformChange": "+15.3%",
  };

  final List<Map<String, dynamic>> _platformData = [
    {
      "platform": "LinkedIn",
      "posts": 24,
      "reach": "1.2M",
      "engagement": 6.2,
      "clicks": 8420,
      "shares": 342,
      "chartData": [
        {"day": "Mon", "value": 65},
        {"day": "Tue", "value": 78},
        {"day": "Wed", "value": 82},
        {"day": "Thu", "value": 71},
        {"day": "Fri", "value": 89},
        {"day": "Sat", "value": 45},
        {"day": "Sun", "value": 52},
      ],
    },
    {
      "platform": "Facebook",
      "posts": 18,
      "reach": "890K",
      "engagement": 3.8,
      "clicks": 5240,
      "shares": 198,
      "chartData": [
        {"day": "Mon", "value": 42},
        {"day": "Tue", "value": 55},
        {"day": "Wed", "value": 48},
        {"day": "Thu", "value": 61},
        {"day": "Fri", "value": 73},
        {"day": "Sat", "value": 38},
        {"day": "Sun", "value": 44},
      ],
    },
    {
      "platform": "X",
      "posts": 32,
      "reach": "340K",
      "engagement": 2.4,
      "clicks": 2180,
      "shares": 89,
      "chartData": [
        {"day": "Mon", "value": 28},
        {"day": "Tue", "value": 35},
        {"day": "Wed", "value": 31},
        {"day": "Thu", "value": 42},
        {"day": "Fri", "value": 38},
        {"day": "Sat", "value": 25},
        {"day": "Sun", "value": 29},
      ],
    },
  ];

  final List<Map<String, dynamic>> _postPerformanceData = [
    {
      "id": 1,
      "content":
          "Exciting news about our Q4 product launch! Join us for the virtual event next week.",
      "platform": "LinkedIn",
      "publishedAt": "2 days ago",
      "thumbnail":
          "https://images.unsplash.com/photo-1560472354-b33ff0c44a43?w=400&h=300&fit=crop",
      "reach": "45.2K",
      "likes": 892,
      "comments": 67,
      "shares": 134,
      "engagementRate": 8.4,
      "clickRate": 3.2,
      "saveRate": 1.8,
      "shareRate": 2.1,
      "performanceScore": 87,
    },
    {
      "id": 2,
      "content":
          "Behind the scenes: How our team collaborates remotely to deliver exceptional results.",
      "platform": "Facebook",
      "publishedAt": "4 days ago",
      "thumbnail":
          "https://images.unsplash.com/photo-1522202176988-66273c2fd55f?w=400&h=300&fit=crop",
      "reach": "32.8K",
      "likes": 654,
      "comments": 43,
      "shares": 89,
      "engagementRate": 5.9,
      "clickRate": 2.8,
      "saveRate": 1.2,
      "shareRate": 1.6,
      "performanceScore": 72,
    },
    {
      "id": 3,
      "content":
          "Quick tip: 5 ways to boost your productivity while working from home. Thread 🧵",
      "platform": "X",
      "publishedAt": "1 week ago",
      "thumbnail":
          "https://images.unsplash.com/photo-1484480974693-6ca0a78fb36b?w=400&h=300&fit=crop",
      "reach": "18.5K",
      "likes": 342,
      "comments": 28,
      "shares": 156,
      "engagementRate": 4.2,
      "clickRate": 1.9,
      "saveRate": 0.8,
      "shareRate": 3.1,
      "performanceScore": 68,
    },
    {
      "id": 4,
      "content":
          "Customer spotlight: How \$Company transformed their workflow with our solution.",
      "platform": "LinkedIn",
      "publishedAt": "1 week ago",
      "thumbnail":
          "https://images.unsplash.com/photo-1553877522-43269d4ea984?w=400&h=300&fit=crop",
      "reach": "28.9K",
      "likes": 478,
      "comments": 52,
      "shares": 97,
      "engagementRate": 6.8,
      "clickRate": 4.1,
      "saveRate": 2.3,
      "shareRate": 1.9,
      "performanceScore": 79,
    },
    {
      "id": 5,
      "content":
          "Industry insights: The future of digital marketing in 2024. What trends should you watch?",
      "platform": "Facebook",
      "publishedAt": "2 weeks ago",
      "thumbnail":
          "https://images.unsplash.com/photo-1460925895917-afdab827c52f?w=400&h=300&fit=crop",
      "reach": "41.3K",
      "likes": 723,
      "comments": 89,
      "shares": 167,
      "engagementRate": 7.1,
      "clickRate": 3.8,
      "saveRate": 2.1,
      "shareRate": 2.4,
      "performanceScore": 84,
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadAnalyticsData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadAnalyticsData() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _isLoading = false;
      _lastUpdated = DateTime.now();
    });
  }

  Future<void> _refreshData() async {
    await _loadAnalyticsData();
  }

  void _showDateRangePicker() {
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => DateRangePickerWidget(
            selectedRange: _selectedDateRange,
            onRangeSelected: (range) {
              setState(() {
                _selectedDateRange = range;
              });
              _loadAnalyticsData();
            }));
  }

  Future<void> _exportAnalytics() async {
    try {
      final reportData = _generateReportData();
      final csvContent = _convertToCSV(reportData);

      await _downloadFile(csvContent,
          'analytics_report_${DateTime.now().millisecondsSinceEpoch}.csv');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: const Text('Analytics report exported successfully'),
            backgroundColor: AppTheme.lightTheme.colorScheme.tertiary,
            duration: const Duration(seconds: 3)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: const Text('Failed to export report'),
            backgroundColor: AppTheme.lightTheme.colorScheme.error,
            duration: const Duration(seconds: 3)));
      }
    }
  }

  Future<void> _downloadFile(String content, String filename) async {
    if (kIsWeb) {
      final bytes = utf8.encode(content);
      final blob = html.Blob([bytes]);
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url)
        ..setAttribute("download", filename)
        ..click();
      html.Url.revokeObjectUrl(url);
    } else {
      // For mobile platforms, you would typically use path_provider
      // and save to the device's documents directory
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('File saved to device storage'),
          duration: Duration(seconds: 2)));
    }
  }

  Map<String, dynamic> _generateReportData() {
    return {
      'dateRange': _selectedDateRange,
      'generatedAt': DateTime.now().toIso8601String(),
      'kpiData': _kpiData,
      'platformData': _platformData,
      'postPerformance': _postPerformanceData,
    };
  }

  String _convertToCSV(Map<String, dynamic> data) {
    final buffer = StringBuffer();

    // Header
    buffer.writeln('SocialSync Pro Analytics Report');
    buffer.writeln('Generated: ${DateTime.now().toString()}');
    buffer.writeln('Date Range: ${_selectedDateRange}');
    buffer.writeln('');

    // KPI Data
    buffer.writeln('Key Performance Indicators');
    buffer.writeln('Metric,Value,Change');
    buffer.writeln(
        'Total Reach,${_kpiData['totalReach']},${_kpiData['reachChange']}');
    buffer.writeln(
        'Engagement Rate,${_kpiData['engagementRate']}%,${_kpiData['engagementChange']}');
    buffer.writeln(
        'Click-through Rate,${_kpiData['ctrRate']}%,${_kpiData['ctrChange']}');
    buffer.writeln(
        'Best Platform,${_kpiData['bestPlatform']},${_kpiData['platformChange']}');
    buffer.writeln('');

    // Platform Performance
    buffer.writeln('Platform Performance');
    buffer.writeln('Platform,Posts,Reach,Engagement Rate,Clicks,Shares');
    for (final platform in _platformData) {
      buffer.writeln(
          '${platform['platform']},${platform['posts']},${platform['reach']},${platform['engagement']}%,${platform['clicks']},${platform['shares']}');
    }

    return buffer.toString();
  }

  void _showChartDetails(Map<String, dynamic> platformData) {
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => Container(
            height: 70.h,
            decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20))),
            child: Column(children: [
              Container(
                  width: 10.w,
                  height: 0.5.h,
                  margin: EdgeInsets.symmetric(vertical: 2.h),
                  decoration: BoxDecoration(
                      color: AppTheme.lightTheme.colorScheme.outline,
                      borderRadius: BorderRadius.circular(2))),
              Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  child: Text('${platformData['platform']} Detailed Analytics',
                      style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                          color: AppTheme.lightTheme.colorScheme.onSurface,
                          fontWeight: FontWeight.w600))),
              SizedBox(height: 2.h),
              Expanded(
                  child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Weekly Performance Breakdown',
                                style: AppTheme.lightTheme.textTheme.titleMedium
                                    ?.copyWith(
                                        color: AppTheme
                                            .lightTheme.colorScheme.onSurface,
                                        fontWeight: FontWeight.w600)),
                            SizedBox(height: 2.h),
                            ...(platformData['chartData'] as List<dynamic>)
                                .map((dayData) {
                              final data = dayData as Map<String, dynamic>;
                              return Container(
                                  margin: EdgeInsets.only(bottom: 1.h),
                                  padding: EdgeInsets.all(3.w),
                                  decoration: BoxDecoration(
                                      color: AppTheme
                                          .lightTheme.colorScheme.surface,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                          color: AppTheme
                                              .lightTheme.colorScheme.outline
                                              .withValues(alpha: 0.2),
                                          width: 1)),
                                  child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(data['day'] as String,
                                            style: AppTheme
                                                .lightTheme.textTheme.bodyMedium
                                                ?.copyWith(
                                                    color: AppTheme.lightTheme
                                                        .colorScheme.onSurface,
                                                    fontWeight:
                                                        FontWeight.w500)),
                                        Text('${data['value']}% engagement',
                                            style: AppTheme
                                                .lightTheme.textTheme.bodyMedium
                                                ?.copyWith(
                                                    color: AppTheme.lightTheme
                                                        .colorScheme.primary,
                                                    fontWeight:
                                                        FontWeight.w600)),
                                      ]));
                            }).toList(),
                          ]))),
            ])));
  }

  void _showPostDetails(Map<String, dynamic> postData) {
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => Container(
            height: 80.h,
            decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20))),
            child: Column(children: [
              Container(
                  width: 10.w,
                  height: 0.5.h,
                  margin: EdgeInsets.symmetric(vertical: 2.h),
                  decoration: BoxDecoration(
                      color: AppTheme.lightTheme.colorScheme.outline,
                      borderRadius: BorderRadius.circular(2))),
              Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                            child: Text('Post Analytics',
                                style: AppTheme.lightTheme.textTheme.titleLarge
                                    ?.copyWith(
                                        color: AppTheme
                                            .lightTheme.colorScheme.onSurface,
                                        fontWeight: FontWeight.w600))),
                        IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: CustomIconWidget(
                                iconName: 'close',
                                color: AppTheme.lightTheme.colorScheme.onSurface
                                    .withValues(alpha: 0.6),
                                size: 24)),
                      ])),
              SizedBox(height: 2.h),
              Expanded(
                  child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Post Content
                            Container(
                                padding: EdgeInsets.all(4.w),
                                decoration: BoxDecoration(
                                    color: AppTheme.lightTheme.colorScheme
                                        .primaryContainer,
                                    borderRadius: BorderRadius.circular(12)),
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('Post Content',
                                          style: AppTheme
                                              .lightTheme.textTheme.titleMedium
                                              ?.copyWith(
                                                  color: AppTheme.lightTheme
                                                      .colorScheme.primary,
                                                  fontWeight: FontWeight.w600)),
                                      SizedBox(height: 1.h),
                                      Text(
                                          postData['content']?.toString() ??
                                              'No content',
                                          style: AppTheme
                                              .lightTheme.textTheme.bodyMedium
                                              ?.copyWith(
                                                  color: AppTheme
                                                      .lightTheme
                                                      .colorScheme
                                                      .onPrimaryContainer)),
                                    ])),
                            SizedBox(height: 2.h),

                            // Detailed Metrics
                            Text('Performance Metrics',
                                style: AppTheme.lightTheme.textTheme.titleMedium
                                    ?.copyWith(
                                        color: AppTheme
                                            .lightTheme.colorScheme.onSurface,
                                        fontWeight: FontWeight.w600)),
                            SizedBox(height: 2.h),

                            GridView.count(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                crossAxisCount: 2,
                                childAspectRatio: 1.5,
                                crossAxisSpacing: 3.w,
                                mainAxisSpacing: 2.h,
                                children: [
                                  _buildDetailMetricCard(
                                      'Reach',
                                      postData['reach']?.toString() ?? '0',
                                      'visibility'),
                                  _buildDetailMetricCard(
                                      'Likes',
                                      postData['likes']?.toString() ?? '0',
                                      'favorite'),
                                  _buildDetailMetricCard(
                                      'Comments',
                                      postData['comments']?.toString() ?? '0',
                                      'comment'),
                                  _buildDetailMetricCard(
                                      'Shares',
                                      postData['shares']?.toString() ?? '0',
                                      'share'),
                                  _buildDetailMetricCard(
                                      'Engagement Rate',
                                      '${postData['engagementRate'] ?? 0}%',
                                      'trending_up'),
                                  _buildDetailMetricCard(
                                      'Performance Score',
                                      '${postData['performanceScore'] ?? 0}/100',
                                      'analytics'),
                                ]),
                          ]))),
            ])));
  }

  Widget _buildDetailMetricCard(String label, String value, String iconName) {
    return Container(
        padding: EdgeInsets.all(3.w),
        decoration: BoxDecoration(
            color: AppTheme.lightTheme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.2),
                width: 1),
            boxShadow: [
              BoxShadow(
                  color: AppTheme.lightTheme.colorScheme.shadow
                      .withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2)),
            ]),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          CustomIconWidget(
              iconName: iconName,
              color: AppTheme.lightTheme.colorScheme.primary,
              size: 24),
          SizedBox(height: 1.h),
          Text(value,
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurface,
                  fontWeight: FontWeight.w600),
              textAlign: TextAlign.center),
          SizedBox(height: 0.5.h),
          Text(label,
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurface
                      .withValues(alpha: 0.7)),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis),
        ]));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: AppTheme.lightTheme.colorScheme.surface,
        appBar:
            const CustomAppBar(title: 'Post Analytics', showBackButton: false),
        body: RefreshIndicator(
            onRefresh: _refreshData,
            color: AppTheme.lightTheme.colorScheme.primary,
            child: _isLoading
                ? _buildLoadingSkeleton()
                : SingleChildScrollView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Analytics Header
                          AnalyticsHeaderWidget(
                              selectedDateRange: _selectedDateRange,
                              onDateRangePressed: _showDateRangePicker,
                              onExportPressed: _exportAnalytics),

                          // KPI Cards
                          KpiCardsWidget(kpiData: _kpiData),

                          SizedBox(height: 3.h),

                          // Platform Analytics
                          PlatformAnalyticsWidget(
                              platformData: _platformData,
                              onChartTap: _showChartDetails),

                          SizedBox(height: 3.h),

                          // Post Performance
                          PostPerformanceWidget(
                              posts: _postPerformanceData,
                              onPostTap: _showPostDetails),

                          SizedBox(height: 2.h),

                          // Last Updated Info
                          Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 4.w, vertical: 2.h),
                              child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    CustomIconWidget(
                                        iconName: 'update',
                                        color: AppTheme
                                            .lightTheme.colorScheme.onSurface
                                            .withValues(alpha: 0.6),
                                        size: 16),
                                    SizedBox(width: 2.w),
                                    Text(
                                        'Last updated: ${_formatLastUpdated(_lastUpdated)}',
                                        style: AppTheme
                                            .lightTheme.textTheme.bodySmall
                                            ?.copyWith(
                                                color: AppTheme.lightTheme
                                                    .colorScheme.onSurface
                                                    .withValues(alpha: 0.6))),
                                  ])),

                          SizedBox(
                              height: 10.h), // Bottom padding for navigation
                        ]))),
        bottomNavigationBar: CustomBottomBar(
            currentIndex: 3, // Analytics tab
            onTap: (index) {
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
                  Navigator.pushNamedAndRemoveUntil(
                      context, '/content-calendar', (route) => false);
                  break;
                case 3:
                  // Already on analytics
                  break;
                case 4:
                  Navigator.pushNamedAndRemoveUntil(
                      context, '/account-management', (route) => false);
                  break;
              }
            }));
  }

  Widget _buildLoadingSkeleton() {
    return SingleChildScrollView(
        child: Column(children: [
      // Header skeleton
      Container(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
          child: Row(children: [
            Expanded(
                child: Container(
                    height: 6.h,
                    decoration: BoxDecoration(
                        color: AppTheme.lightTheme.colorScheme.outline
                            .withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8)))),
            SizedBox(width: 3.w),
            Container(
                width: 20.w,
                height: 6.h,
                decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.outline
                        .withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8))),
          ])),

      // KPI cards skeleton
      Container(
          padding: EdgeInsets.symmetric(horizontal: 4.w),
          child: Column(children: [
            Row(children: [
              Expanded(
                  child: Container(
                      height: 15.h,
                      decoration: BoxDecoration(
                          color: AppTheme.lightTheme.colorScheme.outline
                              .withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12)))),
              SizedBox(width: 3.w),
              Expanded(
                  child: Container(
                      height: 15.h,
                      decoration: BoxDecoration(
                          color: AppTheme.lightTheme.colorScheme.outline
                              .withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12)))),
            ]),
            SizedBox(height: 2.h),
            Row(children: [
              Expanded(
                  child: Container(
                      height: 15.h,
                      decoration: BoxDecoration(
                          color: AppTheme.lightTheme.colorScheme.outline
                              .withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12)))),
              SizedBox(width: 3.w),
              Expanded(
                  child: Container(
                      height: 15.h,
                      decoration: BoxDecoration(
                          color: AppTheme.lightTheme.colorScheme.outline
                              .withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12)))),
            ]),
          ])),

      SizedBox(height: 4.h),

      // Platform cards skeleton
      ...List.generate(
          3,
          (index) => Container(
              margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
              height: 20.h,
              decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.outline
                      .withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12)))),
    ]));
  }

  String _formatLastUpdated(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minutes ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    } else {
      return '${dateTime.month}/${dateTime.day}/${dateTime.year} at ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    }
  }
}
