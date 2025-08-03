import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class CalendarGridWidget extends StatelessWidget {
  final DateTime currentDate;
  final bool isWeekView;
  final List<Map<String, dynamic>> posts;
  final Function(DateTime) onDateTap;
  final Function(Map<String, dynamic>) onPostTap;
  final Function(Map<String, dynamic>, DateTime) onPostDragEnd;

  const CalendarGridWidget({
    super.key,
    required this.currentDate,
    required this.isWeekView,
    required this.posts,
    required this.onDateTap,
    required this.onPostTap,
    required this.onPostDragEnd,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: EdgeInsets.all(2.w),
      child: Column(
        children: [
          // Day headers
          _buildDayHeaders(context),

          SizedBox(height: 1.h),

          // Calendar grid
          Expanded(
            child:
                isWeekView ? _buildWeekView(context) : _buildMonthView(context),
          ),
        ],
      ),
    );
  }

  Widget _buildDayHeaders(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    const dayNames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

    return Row(
      children: dayNames
          .map((day) => Expanded(
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 1.h),
                  child: Text(
                    day,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ))
          .toList(),
    );
  }

  Widget _buildMonthView(BuildContext context) {
    final firstDayOfMonth = DateTime(currentDate.year, currentDate.month, 1);
    final lastDayOfMonth = DateTime(currentDate.year, currentDate.month + 1, 0);
    final firstDayOfWeek = firstDayOfMonth.weekday % 7;
    final daysInMonth = lastDayOfMonth.day;

    final totalCells = ((daysInMonth + firstDayOfWeek) / 7).ceil() * 7;

    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: 0.8,
        crossAxisSpacing: 1,
        mainAxisSpacing: 1,
      ),
      itemCount: totalCells,
      itemBuilder: (context, index) {
        final dayNumber = index - firstDayOfWeek + 1;

        if (dayNumber <= 0 || dayNumber > daysInMonth) {
          return Container(); // Empty cell
        }

        final date = DateTime(currentDate.year, currentDate.month, dayNumber);
        final dayPosts = _getPostsForDate(date);

        return _buildCalendarCell(context, date, dayPosts);
      },
    );
  }

  Widget _buildWeekView(BuildContext context) {
    final startOfWeek =
        currentDate.subtract(Duration(days: currentDate.weekday % 7));

    return Row(
      children: List.generate(7, (index) {
        final date = startOfWeek.add(Duration(days: index));
        final dayPosts = _getPostsForDate(date);

        return Expanded(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 0.5.w),
            child: _buildWeekDayColumn(context, date, dayPosts),
          ),
        );
      }),
    );
  }

  Widget _buildCalendarCell(BuildContext context, DateTime date,
      List<Map<String, dynamic>> dayPosts) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isToday = _isSameDay(date, DateTime.now());
    final isCurrentMonth = date.month == currentDate.month;

    return GestureDetector(
      onTap: () => onDateTap(date),
      child: Container(
        decoration: BoxDecoration(
          color: isToday
              ? colorScheme.primary.withValues(alpha: 0.1)
              : colorScheme.surface,
          border: Border.all(
            color: colorScheme.outline.withValues(alpha: 0.2),
            width: 0.5,
          ),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Column(
          children: [
            // Date number
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 0.5.h),
              child: Text(
                date.day.toString(),
                textAlign: TextAlign.center,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: isToday ? FontWeight.w600 : FontWeight.w400,
                  color: isCurrentMonth
                      ? (isToday ? colorScheme.primary : colorScheme.onSurface)
                      : colorScheme.onSurface.withValues(alpha: 0.4),
                ),
              ),
            ),

            // Posts
            Expanded(
              child: dayPosts.isEmpty
                  ? _buildAddPostIndicator(context)
                  : _buildPostsList(context, dayPosts),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeekDayColumn(BuildContext context, DateTime date,
      List<Map<String, dynamic>> dayPosts) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isToday = _isSameDay(date, DateTime.now());

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.2),
          width: 0.5,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          // Date header
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 1.h),
            decoration: BoxDecoration(
              color: isToday
                  ? colorScheme.primary.withValues(alpha: 0.1)
                  : Colors.transparent,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(8)),
            ),
            child: Text(
              date.day.toString(),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: isToday ? FontWeight.w600 : FontWeight.w500,
                color: isToday ? colorScheme.primary : colorScheme.onSurface,
              ),
            ),
          ),

          // Posts
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(1.w),
              child: dayPosts.isEmpty
                  ? _buildAddPostIndicator(context)
                  : _buildPostsList(context, dayPosts),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddPostIndicator(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Container(
        width: 6.w,
        height: 6.w,
        decoration: BoxDecoration(
          color: colorScheme.outline.withValues(alpha: 0.2),
          shape: BoxShape.circle,
        ),
        child: CustomIconWidget(
          iconName: 'add',
          color: colorScheme.onSurface.withValues(alpha: 0.5),
          size: 16,
        ),
      ),
    );
  }

  Widget _buildPostsList(
      BuildContext context, List<Map<String, dynamic>> dayPosts) {
    return ListView.builder(
      itemCount: dayPosts.length > 3 ? 3 : dayPosts.length,
      itemBuilder: (context, index) {
        if (index == 2 && dayPosts.length > 3) {
          return _buildMorePostsIndicator(context, dayPosts.length - 2);
        }
        return _buildPostCard(context, dayPosts[index]);
      },
    );
  }

  Widget _buildPostCard(BuildContext context, Map<String, dynamic> post) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final platform = post['platform'] as String;
    final platformColor = _getPlatformColor(platform);

    return Draggable<Map<String, dynamic>>(
      data: post,
      feedback: Material(
        elevation: 4,
        borderRadius: BorderRadius.circular(4),
        child: Container(
          width: 20.w,
          height: 4.h,
          decoration: BoxDecoration(
            color: platformColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: platformColor, width: 1),
          ),
          child: Center(
            child: Text(
              post['title'] as String,
              style: theme.textTheme.labelSmall?.copyWith(
                color: platformColor,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
      childWhenDragging: Container(
        margin: EdgeInsets.only(bottom: 0.5.h),
        height: 3.h,
        decoration: BoxDecoration(
          color: colorScheme.outline.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      child: GestureDetector(
        onTap: () => onPostTap(post),
        child: Container(
          margin: EdgeInsets.only(bottom: 0.5.h),
          padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 0.5.h),
          decoration: BoxDecoration(
            color: platformColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: platformColor, width: 1),
          ),
          child: Row(
            children: [
              // Platform badge
              Container(
                width: 3.w,
                height: 3.w,
                decoration: BoxDecoration(
                  color: platformColor,
                  shape: BoxShape.circle,
                ),
                child: CustomIconWidget(
                  iconName: _getPlatformIcon(platform),
                  color: Colors.white,
                  size: 8,
                ),
              ),

              SizedBox(width: 1.w),

              // Post title and time
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      post['title'] as String,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w500,
                        color: colorScheme.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      _formatTime(post['scheduledTime'] as DateTime),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.6),
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMorePostsIndicator(BuildContext context, int count) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: EdgeInsets.only(bottom: 0.5.h),
      padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 0.5.h),
      decoration: BoxDecoration(
        color: colorScheme.outline.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Center(
        child: Text(
          '+$count more',
          style: theme.textTheme.labelSmall?.copyWith(
            color: colorScheme.onSurface.withValues(alpha: 0.7),
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _getPostsForDate(DateTime date) {
    return posts.where((post) {
      final scheduledTime = post['scheduledTime'] as DateTime;
      return _isSameDay(scheduledTime, date);
    }).toList();
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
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
        return Colors.grey;
    }
  }

  String _getPlatformIcon(String platform) {
    switch (platform.toLowerCase()) {
      case 'linkedin':
        return 'business';
      case 'facebook':
        return 'facebook';
      case 'x':
      case 'twitter':
        return 'alternate_email';
      default:
        return 'share';
    }
  }

  String _formatTime(DateTime time) {
    final hour = time.hour;
    final minute = time.minute;
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '${displayHour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $period';
  }
}
