import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class FilterBottomSheet extends StatefulWidget {
  final List<String> selectedPlatforms;
  final List<String> selectedStatuses;
  final List<String> selectedTeamMembers;
  final Function(List<String>, List<String>, List<String>) onApplyFilters;
  final VoidCallback onClearFilters;

  const FilterBottomSheet({
    super.key,
    required this.selectedPlatforms,
    required this.selectedStatuses,
    required this.selectedTeamMembers,
    required this.onApplyFilters,
    required this.onClearFilters,
  });

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  late List<String> _selectedPlatforms;
  late List<String> _selectedStatuses;
  late List<String> _selectedTeamMembers;

  final List<Map<String, dynamic>> _platforms = [
    {'name': 'LinkedIn', 'icon': 'business', 'color': Color(0xFF0077B5)},
    {'name': 'Facebook', 'icon': 'facebook', 'color': Color(0xFF1877F2)},
    {
      'name': 'X (Twitter)',
      'icon': 'alternate_email',
      'color': Color(0xFF000000)
    },
  ];

  final List<Map<String, dynamic>> _statuses = [
    {'name': 'Draft', 'color': Colors.grey},
    {'name': 'Scheduled', 'color': Colors.orange},
    {'name': 'Published', 'color': Colors.green},
    {'name': 'Failed', 'color': Colors.red},
  ];

  final List<String> _teamMembers = [
    'Sarah Johnson',
    'Michael Chen',
    'Emily Rodriguez',
    'David Kim',
    'Jessica Taylor',
  ];

  @override
  void initState() {
    super.initState();
    _selectedPlatforms = List.from(widget.selectedPlatforms);
    _selectedStatuses = List.from(widget.selectedStatuses);
    _selectedTeamMembers = List.from(widget.selectedTeamMembers);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      height: 80.h,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            width: 10.w,
            height: 0.5.h,
            margin: EdgeInsets.symmetric(vertical: 1.5.h),
            decoration: BoxDecoration(
              color: colorScheme.outline,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filter Posts',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _selectedPlatforms.clear();
                      _selectedStatuses.clear();
                      _selectedTeamMembers.clear();
                    });
                    widget.onClearFilters();
                  },
                  child: Text(
                    'Clear All',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Divider(
            color: colorScheme.outline.withValues(alpha: 0.2),
            height: 1,
          ),

          // Filter content
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Platform filters
                  _buildPlatformFilters(context),

                  SizedBox(height: 4.h),

                  // Status filters
                  _buildStatusFilters(context),

                  SizedBox(height: 4.h),

                  // Team member filters
                  _buildTeamMemberFilters(context),
                ],
              ),
            ),
          ),

          // Action buttons
          _buildActionButtons(context),
        ],
      ),
    );
  }

  Widget _buildPlatformFilters(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Platforms',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface,
          ),
        ),
        SizedBox(height: 2.h),
        Wrap(
          spacing: 3.w,
          runSpacing: 2.h,
          children: _platforms.map((platform) {
            final isSelected = _selectedPlatforms.contains(platform['name']);
            final platformColor = platform['color'] as Color;

            return GestureDetector(
              onTap: () {
                setState(() {
                  if (isSelected) {
                    _selectedPlatforms.remove(platform['name']);
                  } else {
                    _selectedPlatforms.add(platform['name'] as String);
                  }
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
                decoration: BoxDecoration(
                  color: isSelected
                      ? platformColor.withValues(alpha: 0.1)
                      : colorScheme.surface,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: isSelected ? platformColor : colorScheme.outline,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomIconWidget(
                      iconName: platform['icon'] as String,
                      color: isSelected ? platformColor : colorScheme.onSurface,
                      size: 20,
                    ),
                    SizedBox(width: 2.w),
                    Text(
                      platform['name'] as String,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w400,
                        color:
                            isSelected ? platformColor : colorScheme.onSurface,
                      ),
                    ),
                    if (isSelected) ...[
                      SizedBox(width: 2.w),
                      CustomIconWidget(
                        iconName: 'check_circle',
                        color: platformColor,
                        size: 16,
                      ),
                    ],
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildStatusFilters(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Status',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface,
          ),
        ),
        SizedBox(height: 2.h),
        Wrap(
          spacing: 3.w,
          runSpacing: 2.h,
          children: _statuses.map((status) {
            final isSelected = _selectedStatuses.contains(status['name']);
            final statusColor = status['color'] as Color;

            return GestureDetector(
              onTap: () {
                setState(() {
                  if (isSelected) {
                    _selectedStatuses.remove(status['name']);
                  } else {
                    _selectedStatuses.add(status['name'] as String);
                  }
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
                decoration: BoxDecoration(
                  color: isSelected
                      ? statusColor.withValues(alpha: 0.1)
                      : colorScheme.surface,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: isSelected ? statusColor : colorScheme.outline,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 3.w,
                      height: 3.w,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 2.w),
                    Text(
                      status['name'] as String,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w400,
                        color: isSelected ? statusColor : colorScheme.onSurface,
                      ),
                    ),
                    if (isSelected) ...[
                      SizedBox(width: 2.w),
                      CustomIconWidget(
                        iconName: 'check_circle',
                        color: statusColor,
                        size: 16,
                      ),
                    ],
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildTeamMemberFilters(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Team Members',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface,
          ),
        ),
        SizedBox(height: 2.h),
        Column(
          children: _teamMembers.map((member) {
            final isSelected = _selectedTeamMembers.contains(member);

            return CheckboxListTile(
              value: isSelected,
              onChanged: (value) {
                setState(() {
                  if (value == true) {
                    _selectedTeamMembers.add(member);
                  } else {
                    _selectedTeamMembers.remove(member);
                  }
                });
              },
              title: Text(
                member,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
                  color: colorScheme.onSurface,
                ),
              ),
              secondary: CircleAvatar(
                radius: 20,
                backgroundColor: colorScheme.primary.withValues(alpha: 0.1),
                child: Text(
                  member.split(' ').map((name) => name[0]).join(''),
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.primary,
                  ),
                ),
              ),
              controlAffinity: ListTileControlAffinity.trailing,
              contentPadding: EdgeInsets.zero,
              activeColor: colorScheme.primary,
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasFilters = _selectedPlatforms.isNotEmpty ||
        _selectedStatuses.isNotEmpty ||
        _selectedTeamMembers.isNotEmpty;

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: colorScheme.outline.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Cancel button
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: OutlinedButton.styleFrom(
                foregroundColor: colorScheme.onSurface,
                side: BorderSide(color: colorScheme.outline, width: 1),
                padding: EdgeInsets.symmetric(vertical: 1.5.h),
              ),
              child: const Text('Cancel'),
            ),
          ),

          SizedBox(width: 4.w),

          // Apply button
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: hasFilters
                  ? () {
                      widget.onApplyFilters(
                        _selectedPlatforms,
                        _selectedStatuses,
                        _selectedTeamMembers,
                      );
                      Navigator.of(context).pop();
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    hasFilters ? colorScheme.primary : colorScheme.outline,
                foregroundColor:
                    hasFilters ? colorScheme.onPrimary : colorScheme.onSurface,
                elevation: 0,
                padding: EdgeInsets.symmetric(vertical: 1.5.h),
              ),
              child: Text(
                hasFilters ? 'Apply Filters' : 'No Filters Selected',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
