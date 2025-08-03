import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Tab bar variant types
enum TabBarVariant {
  /// Standard tabs with equal spacing
  standard,
  /// Scrollable tabs for many options
  scrollable,
  /// Segmented control style
  segmented,
  /// Pills style with rounded backgrounds
  pills,
}

/// Custom tab bar widget for enterprise social media management
/// Implements Professional Minimalism with contextual tab organization
class CustomTabBar extends StatefulWidget implements PreferredSizeWidget {
  /// List of tab labels
  final List<String> tabs;
  
  /// Current selected index
  final int currentIndex;
  
  /// Callback when tab is selected
  final ValueChanged<int> onTap;
  
  /// Tab bar variant type
  final TabBarVariant variant;
  
  /// Whether tabs are scrollable
  final bool isScrollable;
  
  /// Custom tab controller (optional)
  final TabController? controller;
  
  /// Whether to show indicator
  final bool showIndicator;
  
  /// Custom indicator color (optional)
  final Color? indicatorColor;
  
  /// Custom label color (optional)
  final Color? labelColor;
  
  /// Custom unselected label color (optional)
  final Color? unselectedLabelColor;

  const CustomTabBar({
    super.key,
    required this.tabs,
    required this.currentIndex,
    required this.onTap,
    this.variant = TabBarVariant.standard,
    this.isScrollable = false,
    this.controller,
    this.showIndicator = true,
    this.indicatorColor,
    this.labelColor,
    this.unselectedLabelColor,
  });

  @override
  State<CustomTabBar> createState() => _CustomTabBarState();

  @override
  Size get preferredSize => const Size.fromHeight(48);
}

class _CustomTabBarState extends State<CustomTabBar>
    with TickerProviderStateMixin {
  late TabController _tabController;
  bool _isControllerInternal = false;

  @override
  void initState() {
    super.initState();
    _initializeController();
  }

  @override
  void dispose() {
    if (_isControllerInternal) {
      _tabController.dispose();
    }
    super.dispose();
  }

  /// Initialize tab controller
  void _initializeController() {
    if (widget.controller != null) {
      _tabController = widget.controller!;
      _isControllerInternal = false;
    } else {
      _tabController = TabController(
        length: widget.tabs.length,
        vsync: this,
        initialIndex: widget.currentIndex,
      );
      _isControllerInternal = true;
    }
    
    _tabController.addListener(_handleTabSelection);
  }

  /// Handle tab selection changes
  void _handleTabSelection() {
    if (_tabController.indexIsChanging) {
      widget.onTap(_tabController.index);
    }
  }

  @override
  void didUpdateWidget(CustomTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Update controller if needed
    if (oldWidget.currentIndex != widget.currentIndex) {
      _tabController.animateTo(widget.currentIndex);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    switch (widget.variant) {
      case TabBarVariant.segmented:
        return _buildSegmentedTabs(context, colorScheme);
      case TabBarVariant.pills:
        return _buildPillsTabs(context, colorScheme);
      case TabBarVariant.scrollable:
        return _buildScrollableTabs(context, colorScheme);
      case TabBarVariant.standard:
      default:
        return _buildStandardTabs(context, colorScheme);
    }
  }

  /// Build standard tab bar
  Widget _buildStandardTabs(BuildContext context, ColorScheme colorScheme) {
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: colorScheme.outline.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
      ),
      child: TabBar(
        controller: _tabController,
        tabs: widget.tabs.map((tab) => Tab(text: tab)).toList(),
        isScrollable: widget.isScrollable,
        labelColor: widget.labelColor ?? colorScheme.primary,
        unselectedLabelColor: widget.unselectedLabelColor ?? 
            colorScheme.onSurface.withValues(alpha: 0.6),
        indicatorColor: widget.showIndicator 
            ? (widget.indicatorColor ?? colorScheme.primary)
            : Colors.transparent,
        indicatorWeight: 2,
        indicatorSize: TabBarIndicatorSize.label,
        labelStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        ),
        unselectedLabelStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.1,
        ),
        splashFactory: NoSplash.splashFactory,
        overlayColor: WidgetStateProperty.all(Colors.transparent),
      ),
    );
  }

  /// Build scrollable tab bar
  Widget _buildScrollableTabs(BuildContext context, ColorScheme colorScheme) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: colorScheme.outline.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
      ),
      child: TabBar(
        controller: _tabController,
        tabs: widget.tabs.map((tab) => Tab(text: tab)).toList(),
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        labelColor: widget.labelColor ?? colorScheme.primary,
        unselectedLabelColor: widget.unselectedLabelColor ?? 
            colorScheme.onSurface.withValues(alpha: 0.6),
        indicatorColor: widget.showIndicator 
            ? (widget.indicatorColor ?? colorScheme.primary)
            : Colors.transparent,
        indicatorWeight: 2,
        indicatorSize: TabBarIndicatorSize.label,
        labelStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        ),
        unselectedLabelStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.1,
        ),
        labelPadding: const EdgeInsets.symmetric(horizontal: 16),
        splashFactory: NoSplash.splashFactory,
        overlayColor: WidgetStateProperty.all(Colors.transparent),
      ),
    );
  }

  /// Build segmented control style tabs
  Widget _buildSegmentedTabs(BuildContext context, ColorScheme colorScheme) {
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: colorScheme.outline.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: colorScheme.outline.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: List.generate(
            widget.tabs.length,
            (index) => Expanded(
              child: GestureDetector(
                onTap: () {
                  _tabController.animateTo(index);
                  widget.onTap(index);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: widget.currentIndex == index
                        ? colorScheme.surface
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: widget.currentIndex == index
                        ? [
                            BoxShadow(
                              color: colorScheme.shadow.withValues(alpha: 0.1),
                              blurRadius: 2,
                              offset: const Offset(0, 1),
                            ),
                          ]
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      widget.tabs[index],
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: widget.currentIndex == index
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: widget.currentIndex == index
                            ? (widget.labelColor ?? colorScheme.primary)
                            : (widget.unselectedLabelColor ?? 
                               colorScheme.onSurface.withValues(alpha: 0.6)),
                        letterSpacing: 0.1,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Build pills style tabs
  Widget _buildPillsTabs(BuildContext context, ColorScheme colorScheme) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: colorScheme.outline.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(
            widget.tabs.length,
            (index) => Padding(
              padding: EdgeInsets.only(
                right: index < widget.tabs.length - 1 ? 8 : 0,
              ),
              child: GestureDetector(
                onTap: () {
                  _tabController.animateTo(index);
                  widget.onTap(index);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: widget.currentIndex == index
                        ? (widget.labelColor ?? colorScheme.primary)
                        : colorScheme.outline.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: widget.currentIndex == index
                        ? null
                        : Border.all(
                            color: colorScheme.outline.withValues(alpha: 0.3),
                            width: 1,
                          ),
                  ),
                  child: Text(
                    widget.tabs[index],
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: widget.currentIndex == index
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: widget.currentIndex == index
                          ? colorScheme.onPrimary
                          : (widget.unselectedLabelColor ?? 
                             colorScheme.onSurface.withValues(alpha: 0.7)),
                      letterSpacing: 0.1,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Custom tab bar view for content organization
class CustomTabBarView extends StatelessWidget {
  /// List of tab content widgets
  final List<Widget> children;
  
  /// Tab controller
  final TabController controller;
  
  /// Physics for page view
  final ScrollPhysics? physics;

  const CustomTabBarView({
    super.key,
    required this.children,
    required this.controller,
    this.physics,
  });

  @override
  Widget build(BuildContext context) {
    return TabBarView(
      controller: controller,
      physics: physics ?? const ClampingScrollPhysics(),
      children: children,
    );
  }
}

/// Tab bar wrapper with controller management
class CustomTabBarWrapper extends StatefulWidget {
  /// List of tab labels
  final List<String> tabs;
  
  /// List of tab content widgets
  final List<Widget> children;
  
  /// Initial selected index
  final int initialIndex;
  
  /// Tab bar variant
  final TabBarVariant variant;
  
  /// Whether tabs are scrollable
  final bool isScrollable;
  
  /// Callback when tab changes
  final ValueChanged<int>? onTabChanged;

  const CustomTabBarWrapper({
    super.key,
    required this.tabs,
    required this.children,
    this.initialIndex = 0,
    this.variant = TabBarVariant.standard,
    this.isScrollable = false,
    this.onTabChanged,
  });

  @override
  State<CustomTabBarWrapper> createState() => _CustomTabBarWrapperState();
}

class _CustomTabBarWrapperState extends State<CustomTabBarWrapper>
    with TickerProviderStateMixin {
  late TabController _controller;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _controller = TabController(
      length: widget.tabs.length,
      vsync: this,
      initialIndex: widget.initialIndex,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTabChange(int index) {
    setState(() {
      _currentIndex = index;
    });
    widget.onTabChanged?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CustomTabBar(
          tabs: widget.tabs,
          currentIndex: _currentIndex,
          onTap: _handleTabChange,
          variant: widget.variant,
          isScrollable: widget.isScrollable,
          controller: _controller,
        ),
        Expanded(
          child: CustomTabBarView(
            controller: _controller,
            children: widget.children,
          ),
        ),
      ],
    );
  }
}