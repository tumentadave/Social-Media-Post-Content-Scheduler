import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Bottom bar variant types
enum BottomBarVariant {
  /// Standard navigation with main sections
  standard,
  /// Content-focused navigation with creation emphasis
  contentFocused,
  /// Analytics-focused navigation with data emphasis
  analyticsFocused,
}

/// Custom bottom navigation bar for enterprise social media management
/// Implements Professional Minimalism with contextual navigation
class CustomBottomBar extends StatefulWidget {
  /// Current selected index
  final int currentIndex;
  
  /// Callback when tab is selected
  final ValueChanged<int> onTap;
  
  /// Bottom bar variant type
  final BottomBarVariant variant;
  
  /// Whether to show labels
  final bool showLabels;
  
  /// Whether to enable haptic feedback
  final bool enableHapticFeedback;

  const CustomBottomBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.variant = BottomBarVariant.standard,
    this.showLabels = true,
    this.enableHapticFeedback = true,
  });

  @override
  State<CustomBottomBar> createState() => _CustomBottomBarState();
}

class _CustomBottomBarState extends State<CustomBottomBar>
    with TickerProviderStateMixin {
  late List<AnimationController> _animationControllers;
  late List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  @override
  void dispose() {
    for (final controller in _animationControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Initialize animations for each tab
  void _initializeAnimations() {
    final itemCount = _getNavigationItems().length;
    _animationControllers = List.generate(
      itemCount,
      (index) => AnimationController(
        duration: const Duration(milliseconds: 200),
        vsync: this,
      ),
    );
    
    _animations = _animationControllers.map((controller) {
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: controller, curve: Curves.easeInOut),
      );
    }).toList();
    
    // Animate current selection
    if (widget.currentIndex < _animationControllers.length) {
      _animationControllers[widget.currentIndex].forward();
    }
  }

  @override
  void didUpdateWidget(CustomBottomBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Update animations when selection changes
    if (oldWidget.currentIndex != widget.currentIndex) {
      if (oldWidget.currentIndex < _animationControllers.length) {
        _animationControllers[oldWidget.currentIndex].reverse();
      }
      if (widget.currentIndex < _animationControllers.length) {
        _animationControllers[widget.currentIndex].forward();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final navigationItems = _getNavigationItems();

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Container(
          height: 80,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(
              navigationItems.length,
              (index) => _buildNavigationItem(
                context,
                navigationItems[index],
                index,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Build individual navigation item
  Widget _buildNavigationItem(
    BuildContext context,
    _NavigationItem item,
    int index,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isSelected = widget.currentIndex == index;
    
    return Expanded(
      child: GestureDetector(
        onTap: () => _handleTap(index, item.route),
        child: AnimatedBuilder(
          animation: _animations[index],
          builder: (context, child) {
            final animationValue = _animations[index].value;
            
            return Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Icon with animation
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? colorScheme.primary.withValues(alpha: 0.1)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: AnimatedScale(
                      scale: isSelected ? 1.0 + (animationValue * 0.1) : 1.0,
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        isSelected ? item.selectedIcon : item.icon,
                        size: 24,
                        color: isSelected
                            ? colorScheme.primary
                            : colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 4),
                  
                  // Label with animation
                  if (widget.showLabels)
                    AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                        color: isSelected
                            ? colorScheme.primary
                            : colorScheme.onSurface.withValues(alpha: 0.6),
                        letterSpacing: 0.4,
                      ),
                      child: Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  
                  // Selection indicator
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: isSelected ? 20 : 0,
                    height: 2,
                    margin: const EdgeInsets.only(top: 2),
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// Handle tab selection
  void _handleTap(int index, String route) {
    if (widget.enableHapticFeedback) {
      // Add haptic feedback
      // HapticFeedback.selectionClick();
    }
    
    widget.onTap(index);
    
    // Navigate to route if different from current
    if (widget.currentIndex != index) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        route,
        (route) => false,
      );
    }
  }

  /// Get navigation items based on variant
  List<_NavigationItem> _getNavigationItems() {
    switch (widget.variant) {
      case BottomBarVariant.contentFocused:
        return [
          _NavigationItem(
            icon: Icons.dashboard_outlined,
            selectedIcon: Icons.dashboard,
            label: 'Dashboard',
            route: '/content-dashboard',
          ),
          _NavigationItem(
            icon: Icons.add_circle_outline,
            selectedIcon: Icons.add_circle,
            label: 'Create',
            route: '/post-creation',
          ),
          _NavigationItem(
            icon: Icons.calendar_today_outlined,
            selectedIcon: Icons.calendar_today,
            label: 'Calendar',
            route: '/content-calendar',
          ),
          _NavigationItem(
            icon: Icons.person_outline,
            selectedIcon: Icons.person,
            label: 'Account',
            route: '/account-management',
          ),
        ];
        
      case BottomBarVariant.analyticsFocused:
        return [
          _NavigationItem(
            icon: Icons.dashboard_outlined,
            selectedIcon: Icons.dashboard,
            label: 'Dashboard',
            route: '/content-dashboard',
          ),
          _NavigationItem(
            icon: Icons.analytics_outlined,
            selectedIcon: Icons.analytics,
            label: 'Analytics',
            route: '/post-analytics',
          ),
          _NavigationItem(
            icon: Icons.calendar_today_outlined,
            selectedIcon: Icons.calendar_today,
            label: 'Calendar',
            route: '/content-calendar',
          ),
          _NavigationItem(
            icon: Icons.person_outline,
            selectedIcon: Icons.person,
            label: 'Account',
            route: '/account-management',
          ),
        ];
        
      case BottomBarVariant.standard:
      default:
        return [
          _NavigationItem(
            icon: Icons.dashboard_outlined,
            selectedIcon: Icons.dashboard,
            label: 'Dashboard',
            route: '/content-dashboard',
          ),
          _NavigationItem(
            icon: Icons.add_circle_outline,
            selectedIcon: Icons.add_circle,
            label: 'Create',
            route: '/post-creation',
          ),
          _NavigationItem(
            icon: Icons.calendar_today_outlined,
            selectedIcon: Icons.calendar_today,
            label: 'Calendar',
            route: '/content-calendar',
          ),
          _NavigationItem(
            icon: Icons.analytics_outlined,
            selectedIcon: Icons.analytics,
            label: 'Analytics',
            route: '/post-analytics',
          ),
          _NavigationItem(
            icon: Icons.person_outline,
            selectedIcon: Icons.person,
            label: 'Account',
            route: '/account-management',
          ),
        ];
    }
  }
}

/// Navigation item data class
class _NavigationItem {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final String route;

  const _NavigationItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.route,
  });
}