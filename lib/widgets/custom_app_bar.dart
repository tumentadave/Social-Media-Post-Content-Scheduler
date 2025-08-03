import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// App bar variant types
enum AppBarVariant {
  /// Standard app bar with title and basic actions
  standard,
  /// Dashboard app bar with profile and notifications
  dashboard,
  /// Content creation app bar with save/publish actions
  creation,
  /// Analytics app bar with filter and export actions
  analytics,
  /// Settings app bar with minimal design
  settings,
}

/// Custom app bar widget for enterprise social media management
/// Implements Professional Minimalism design with contextual actions
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// App bar title text
  final String title;
  
  /// App bar variant type
  final AppBarVariant variant;
  
  /// Whether to show back button (optional)
  final bool showBackButton;
  
  /// Custom leading widget (optional)
  final Widget? leading;
  
  /// Custom actions list (optional)
  final List<Widget>? customActions;
  
  /// Callback for back button press (optional)
  final VoidCallback? onBackPressed;
  
  /// Whether app bar is elevated
  final bool isElevated;

  const CustomAppBar({
    super.key,
    required this.title,
    this.variant = AppBarVariant.standard,
    this.showBackButton = true,
    this.leading,
    this.customActions,
    this.onBackPressed,
    this.isElevated = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return AppBar(
      title: Text(
        title,
        style: GoogleFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface,
          letterSpacing: -0.02,
        ),
      ),
      leading: _buildLeading(context),
      actions: customActions ?? _buildActions(context),
      backgroundColor: colorScheme.surface,
      foregroundColor: colorScheme.onSurface,
      elevation: isElevated ? 1.0 : 0.0,
      shadowColor: colorScheme.shadow,
      surfaceTintColor: colorScheme.surface,
      centerTitle: false,
      titleSpacing: showBackButton || leading != null ? 0 : 16,
    );
  }

  /// Build leading widget based on configuration
  Widget? _buildLeading(BuildContext context) {
    if (leading != null) return leading;
    
    if (showBackButton && Navigator.of(context).canPop()) {
      return IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, size: 20),
        onPressed: onBackPressed ?? () => Navigator.of(context).pop(),
        tooltip: 'Back',
      );
    }
    
    return null;
  }

  /// Build actions based on variant type
  List<Widget> _buildActions(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    switch (variant) {
      case AppBarVariant.dashboard:
        return [
          // Search action
          IconButton(
            icon: const Icon(Icons.search, size: 24),
            onPressed: () => _navigateToSearch(context),
            tooltip: 'Search content',
          ),
          // Notifications action
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined, size: 24),
                onPressed: () => _showNotifications(context),
                tooltip: 'Notifications',
              ),
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: colorScheme.error,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
          // Profile action
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: IconButton(
              icon: CircleAvatar(
                radius: 16,
                backgroundColor: colorScheme.primary.withValues(alpha: 0.1),
                child: Icon(
                  Icons.person_outline,
                  size: 20,
                  color: colorScheme.primary,
                ),
              ),
              onPressed: () => Navigator.pushNamed(context, '/account-management'),
              tooltip: 'Profile',
            ),
          ),
        ];
        
      case AppBarVariant.creation:
        return [
          // Save draft action
          TextButton.icon(
            icon: const Icon(Icons.save_outlined, size: 20),
            label: const Text('Save'),
            onPressed: () => _saveDraft(context),
            style: TextButton.styleFrom(
              foregroundColor: colorScheme.onSurface,
            ),
          ),
          const SizedBox(width: 8),
          // Publish action
          ElevatedButton.icon(
            icon: const Icon(Icons.publish, size: 20),
            label: const Text('Publish'),
            onPressed: () => _publishContent(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
          ),
          const SizedBox(width: 16),
        ];
        
      case AppBarVariant.analytics:
        return [
          // Filter action
          IconButton(
            icon: const Icon(Icons.filter_list, size: 24),
            onPressed: () => _showFilters(context),
            tooltip: 'Filter data',
          ),
          // Export action
          IconButton(
            icon: const Icon(Icons.file_download_outlined, size: 24),
            onPressed: () => _exportData(context),
            tooltip: 'Export data',
          ),
          // More options
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, size: 24),
            onSelected: (value) => _handleMenuAction(context, value),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'refresh',
                child: Row(
                  children: [
                    Icon(Icons.refresh, size: 20),
                    SizedBox(width: 12),
                    Text('Refresh'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'settings',
                child: Row(
                  children: [
                    Icon(Icons.settings_outlined, size: 20),
                    SizedBox(width: 12),
                    Text('Settings'),
                  ],
                ),
              ),
            ],
          ),
        ];
        
      case AppBarVariant.settings:
        return [
          // Help action
          IconButton(
            icon: const Icon(Icons.help_outline, size: 24),
            onPressed: () => _showHelp(context),
            tooltip: 'Help',
          ),
        ];
        
      case AppBarVariant.standard:
      default:
        return [
          // More options menu
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, size: 24),
            onSelected: (value) => _handleMenuAction(context, value),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'refresh',
                child: Row(
                  children: [
                    Icon(Icons.refresh, size: 20),
                    SizedBox(width: 12),
                    Text('Refresh'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'help',
                child: Row(
                  children: [
                    Icon(Icons.help_outline, size: 20),
                    SizedBox(width: 12),
                    Text('Help'),
                  ],
                ),
              ),
            ],
          ),
        ];
    }
  }

  /// Navigate to search functionality
  void _navigateToSearch(BuildContext context) {
    // Implement search navigation
    showSearch(
      context: context,
      delegate: _ContentSearchDelegate(),
    );
  }

  /// Show notifications bottom sheet
  void _showNotifications(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.outline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Notifications',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            const Expanded(
              child: Center(
                child: Text('No new notifications'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Save draft functionality
  void _saveDraft(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Draft saved successfully'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  /// Publish content functionality
  void _publishContent(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Publish Content'),
        content: const Text('Are you sure you want to publish this content?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Content published successfully'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: const Text('Publish'),
          ),
        ],
      ),
    );
  }

  /// Show filters bottom sheet
  void _showFilters(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.6,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.outline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Filter Options',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            const Expanded(
              child: Center(
                child: Text('Filter options will be displayed here'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Export data functionality
  void _exportData(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Exporting data...'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  /// Show help information
  void _showHelp(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Help'),
        content: const Text('Help information will be displayed here.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  /// Handle menu actions
  void _handleMenuAction(BuildContext context, String action) {
    switch (action) {
      case 'refresh':
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Refreshing...'),
            duration: Duration(seconds: 1),
          ),
        );
        break;
      case 'settings':
        // Navigate to settings if not already there
        break;
      case 'help':
        _showHelp(context);
        break;
    }
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

/// Custom search delegate for content search
class _ContentSearchDelegate extends SearchDelegate<String> {
  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () => query = '',
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, ''),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return Center(
      child: Text('Search results for: $query'),
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return const Center(
      child: Text('Enter search terms'),
    );
  }
}