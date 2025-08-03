import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_bottom_bar.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/account_card_widget.dart';
import './widgets/account_details_widget.dart';
import './widgets/connection_status_widget.dart';
import './widgets/platform_connection_widget.dart';

class AccountManagement extends StatefulWidget {
  const AccountManagement({super.key});

  @override
  State<AccountManagement> createState() => _AccountManagementState();
}

class _AccountManagementState extends State<AccountManagement> {
  bool _isLoading = false;
  bool _isMultiSelectMode = false;
  final Set<String> _selectedAccounts = {};

  // Mock data for connected accounts
  final List<Map<String, dynamic>> _connectedAccounts = [
    {
      "id": "linkedin_001",
      "platform": "LinkedIn",
      "accountName": "SocialSync Pro Marketing",
      "accountId": "company-12345",
      "avatar":
          "https://images.unsplash.com/photo-1560250097-0b93528c311a?w=400&h=400&fit=crop&crop=face",
      "followerCount": 15420,
      "followingCount": 892,
      "isConnected": true,
      "connectionHealth": "Good",
      "lastSync": DateTime.now().subtract(const Duration(minutes: 15)),
      "postsPublished": 247,
      "lastPostDate": DateTime.now().subtract(const Duration(days: 2)),
      "permissions": {
        "createPosts": true,
        "schedulePosts": true,
        "uploadMedia": true,
        "accessAnalytics": true,
      },
      "apiStatus": {
        "rateLimitUsed": 45,
        "rateLimitTotal": 100,
        "monthlyUsed": 1250,
        "monthlyTotal": 5000,
        "tokenExpiry": DateTime.now().add(const Duration(days: 45)),
        "lastApiCall": DateTime.now().subtract(const Duration(minutes: 5)),
      },
    },
    {
      "id": "facebook_001",
      "platform": "Facebook",
      "accountName": "SocialSync Pro Business",
      "accountId": "page-67890",
      "avatar":
          "https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=400&h=400&fit=crop&crop=face",
      "followerCount": 8750,
      "followingCount": 0,
      "isConnected": true,
      "connectionHealth": "Good",
      "lastSync": DateTime.now().subtract(const Duration(hours: 1)),
      "postsPublished": 189,
      "lastPostDate": DateTime.now().subtract(const Duration(days: 1)),
      "permissions": {
        "createPosts": true,
        "schedulePosts": true,
        "uploadMedia": true,
        "accessAnalytics": false,
      },
      "apiStatus": {
        "rateLimitUsed": 78,
        "rateLimitTotal": 100,
        "monthlyUsed": 890,
        "monthlyTotal": 2000,
        "tokenExpiry": DateTime.now().add(const Duration(days: 30)),
        "lastApiCall": DateTime.now().subtract(const Duration(minutes: 12)),
      },
    },
    {
      "id": "twitter_001",
      "platform": "X",
      "accountName": "@socialsyncpro",
      "accountId": "user-54321",
      "avatar":
          "https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400&h=400&fit=crop&crop=face",
      "followerCount": 3240,
      "followingCount": 1205,
      "isConnected": false,
      "connectionHealth": "Token Expired",
      "lastSync": DateTime.now().subtract(const Duration(days: 3)),
      "postsPublished": 156,
      "lastPostDate": DateTime.now().subtract(const Duration(days: 5)),
      "permissions": {
        "createPosts": true,
        "schedulePosts": false,
        "uploadMedia": true,
        "accessAnalytics": true,
      },
      "apiStatus": {
        "rateLimitUsed": 95,
        "rateLimitTotal": 100,
        "monthlyUsed": 1800,
        "monthlyTotal": 2000,
        "tokenExpiry": DateTime.now().subtract(const Duration(days: 5)),
        "lastApiCall": DateTime.now().subtract(const Duration(hours: 72)),
      },
    },
  ];

  // Mock data for available platforms
  final List<Map<String, dynamic>> _availablePlatforms = [
    {
      "name": "Instagram",
      "description":
          "Connect your Instagram Business account to schedule posts and stories",
      "isAvailable": true,
    },
    {
      "name": "YouTube",
      "description":
          "Connect your YouTube channel to schedule video uploads and community posts",
      "isAvailable": true,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final connectedCount = _connectedAccounts
        .where((account) => account["isConnected"] == true)
        .length;
    final hasErrors =
        _connectedAccounts.any((account) => account["isConnected"] == false);

    return Scaffold(
        backgroundColor: colorScheme.surface,
        appBar: CustomAppBar(title: 'Account Management', customActions: [
          if (_isMultiSelectMode)
            TextButton(
                onPressed: _exitMultiSelectMode, child: const Text('Cancel'))
          else
            IconButton(
                onPressed: _addAccount,
                icon: CustomIconWidget(
                    iconName: 'add', color: colorScheme.primary, size: 24),
                tooltip: 'Add Account'),
          PopupMenuButton<String>(
              icon: CustomIconWidget(
                  iconName: 'more_vert',
                  color: colorScheme.onSurface,
                  size: 24),
              onSelected: _handleMenuAction,
              itemBuilder: (context) => [
                    const PopupMenuItem(
                        value: 'refresh_all',
                        child: Row(children: [
                          Icon(Icons.refresh, size: 20),
                          SizedBox(width: 12),
                          Text('Refresh All'),
                        ])),
                    const PopupMenuItem(
                        value: 'bulk_operations',
                        child: Row(children: [
                          Icon(Icons.select_all, size: 20),
                          SizedBox(width: 12),
                          Text('Bulk Operations'),
                        ])),
                    const PopupMenuItem(
                        value: 'audit_log',
                        child: Row(children: [
                          Icon(Icons.history, size: 20),
                          SizedBox(width: 12),
                          Text('Audit Log'),
                        ])),
                  ]),
        ]),
        body: RefreshIndicator(
            onRefresh: _refreshConnections,
            child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Connection Status Overview
                      ConnectionStatusWidget(
                          connectedCount: connectedCount,
                          totalPlatforms: _connectedAccounts.length,
                          hasErrors: hasErrors),

                      SizedBox(height: 2.h),

                      // Connected Accounts Section
                      Padding(
                          padding: EdgeInsets.symmetric(horizontal: 4.w),
                          child: Row(children: [
                            Expanded(
                                child: Text('Connected Accounts',
                                    style: theme.textTheme.titleLarge?.copyWith(
                                        fontWeight: FontWeight.w600))),
                            if (_isMultiSelectMode)
                              Text('${_selectedAccounts.length} selected',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                      color: colorScheme.primary,
                                      fontWeight: FontWeight.w500)),
                          ])),

                      SizedBox(height: 1.h),

                      // Connected Accounts List
                      if (_connectedAccounts.isEmpty)
                        Container(
                            margin: EdgeInsets.symmetric(
                                horizontal: 4.w, vertical: 4.h),
                            padding: EdgeInsets.all(8.w),
                            decoration: BoxDecoration(
                                color: colorScheme.surface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: colorScheme.outline
                                        .withValues(alpha: 0.2),
                                    width: 1)),
                            child: Column(children: [
                              CustomIconWidget(
                                  iconName: 'account_circle',
                                  color: colorScheme.onSurface
                                      .withValues(alpha: 0.4),
                                  size: 48),
                              SizedBox(height: 2.h),
                              Text('No Connected Accounts',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                      color: colorScheme.onSurface
                                          .withValues(alpha: 0.6))),
                              SizedBox(height: 1.h),
                              Text(
                                  'Connect your social media accounts to start managing your content',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                      color: colorScheme.onSurface
                                          .withValues(alpha: 0.5)),
                                  textAlign: TextAlign.center),
                            ]))
                      else
                        ..._connectedAccounts.map((account) => GestureDetector(
                            onLongPress: () =>
                                _toggleMultiSelectMode(account["id"]),
                            child: Stack(children: [
                              AccountCardWidget(
                                  account: account,
                                  onTap: _isMultiSelectMode
                                      ? () =>
                                          _toggleAccountSelection(account["id"])
                                      : () => _showAccountDetails(account),
                                  onRefresh: () =>
                                      _refreshAccount(account["id"]),
                                  onViewPermissions: () =>
                                      _viewPermissions(account),
                                  onDisconnect: () =>
                                      _disconnectAccount(account["id"])),
                              if (_isMultiSelectMode)
                                Positioned(
                                    top: 2.h,
                                    right: 6.w,
                                    child: Container(
                                        width: 6.w,
                                        height: 6.w,
                                        decoration: BoxDecoration(
                                            color: _selectedAccounts
                                                    .contains(account["id"])
                                                ? colorScheme.primary
                                                : colorScheme.surface,
                                            border: Border.all(
                                                color: colorScheme.primary,
                                                width: 2),
                                            borderRadius:
                                                BorderRadius.circular(12)),
                                        child: _selectedAccounts
                                                .contains(account["id"])
                                            ? Center(
                                                child: CustomIconWidget(
                                                    iconName: 'check',
                                                    color:
                                                        colorScheme.onPrimary,
                                                    size: 16))
                                            : null)),
                            ]))),

                      SizedBox(height: 3.h),

                      // Available Platforms Section
                      Padding(
                          padding: EdgeInsets.symmetric(horizontal: 4.w),
                          child: Text('Available Platforms',
                              style: theme.textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w600))),

                      SizedBox(height: 1.h),

                      // Available Platforms List
                      ..._availablePlatforms.map((platform) =>
                          PlatformConnectionWidget(
                              platform: platform,
                              onConnect: () =>
                                  _connectPlatform(platform["name"]))),

                      SizedBox(height: 4.h),

                      // Bulk Operations (when in multi-select mode)
                      if (_isMultiSelectMode && _selectedAccounts.isNotEmpty)
                        Container(
                            margin: EdgeInsets.symmetric(horizontal: 4.w),
                            padding: EdgeInsets.all(4.w),
                            decoration: BoxDecoration(
                                color: colorScheme.primaryContainer
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: colorScheme.primary
                                        .withValues(alpha: 0.3),
                                    width: 1)),
                            child: Row(children: [
                              Expanded(
                                  child: OutlinedButton.icon(
                                      onPressed: _bulkRefresh,
                                      icon: CustomIconWidget(
                                          iconName: 'refresh',
                                          color: colorScheme.primary,
                                          size: 20),
                                      label: const Text('Refresh Selected'))),
                              SizedBox(width: 4.w),
                              Expanded(
                                  child: ElevatedButton.icon(
                                      onPressed: _bulkDisconnect,
                                      icon: CustomIconWidget(
                                          iconName: 'link_off',
                                          color: colorScheme.onError,
                                          size: 20),
                                      label: const Text('Disconnect Selected'),
                                      style: ElevatedButton.styleFrom(
                                          backgroundColor: colorScheme.error,
                                          foregroundColor:
                                              colorScheme.onError))),
                            ])),

                      SizedBox(height: 10.h), // Bottom padding for navigation
                    ]))),
        bottomNavigationBar: CustomBottomBar(
            currentIndex: 4, // Account Management index
            onTap: _onBottomNavTap),
        floatingActionButton: _isLoading
            ? FloatingActionButton(
                onPressed: null,
                child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                            colorScheme.onPrimary))))
            : null);
  }

  void _onBottomNavTap(int index) {
    final routes = [
      '/content-dashboard',
      '/post-creation',
      '/content-calendar',
      '/post-analytics',
      '/account-management',
    ];

    if (index < routes.length && index != 4) {
      Navigator.pushNamedAndRemoveUntil(
          context, routes[index], (route) => false);
    }
  }

  void _addAccount() {
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => Container(
            height: 60.h,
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
                  child: Text('Add New Account',
                      style: Theme.of(context).textTheme.titleLarge)),
              Expanded(
                  child: ListView(
                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                      children: _availablePlatforms
                          .map((platform) => PlatformConnectionWidget(
                              platform: platform,
                              onConnect: () {
                                Navigator.pop(context);
                                _connectPlatform(platform["name"]);
                              }))
                          .toList())),
            ])));
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'refresh_all':
        _refreshConnections();
        break;
      case 'bulk_operations':
        _toggleMultiSelectMode(null);
        break;
      case 'audit_log':
        _showAuditLog();
        break;
    }
  }

  Future<void> _refreshConnections() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate API call
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isLoading = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('All connections refreshed'),
          duration: Duration(seconds: 2)));
    }
  }

  void _showAccountDetails(Map<String, dynamic> account) {
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => AccountDetailsWidget(
            account: account, onClose: () => Navigator.pop(context)));
  }

  void _refreshAccount(String accountId) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Refreshing account $accountId...'),
        duration: const Duration(seconds: 2)));
  }

  void _viewPermissions(Map<String, dynamic> account) {
    showDialog(
        context: context,
        builder: (context) => AlertDialog(
                title: Text('${account["platform"]} Permissions'),
                content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: (account["permissions"] as Map<String, dynamic>)
                        .entries
                        .map((entry) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(children: [
                              Icon(
                                  entry.value
                                      ? Icons.check_circle
                                      : Icons.cancel,
                                  color:
                                      entry.value ? Colors.green : Colors.red,
                                  size: 20),
                              const SizedBox(width: 8),
                              Text(entry.key
                                  .replaceAllMapped(RegExp(r'([A-Z])'),
                                      (match) => ' ${match.group(1)}')
                                  .trim()),
                            ])))
                        .toList()),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Close')),
                ]));
  }

  void _disconnectAccount(String accountId) {
    showDialog(
        context: context,
        builder: (context) => AlertDialog(
                title: const Text('Disconnect Account'),
                content: const Text(
                    'Are you sure you want to disconnect this account? This action cannot be undone.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel')),
                  ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        setState(() {
                          _connectedAccounts.removeWhere(
                              (account) => account["id"] == accountId);
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content:
                                    Text('Account disconnected successfully'),
                                duration: Duration(seconds: 2)));
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.error,
                          foregroundColor:
                              Theme.of(context).colorScheme.onError),
                      child: const Text('Disconnect')),
                ]));
  }

  void _connectPlatform(String platformName) {
    showDialog(
        context: context,
        builder: (context) => AlertDialog(
                title: Text('Connect $platformName'),
                content: Text(
                    'You will be redirected to $platformName to authorize SocialSync Pro. Continue?'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel')),
                  ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _initiateOAuthFlow(platformName);
                      },
                      child: const Text('Continue')),
                ]));
  }

  void _initiateOAuthFlow(String platformName) {
    // Simulate OAuth flow
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
                content: Column(mainAxisSize: MainAxisSize.min, children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text('Connecting to $platformName...'),
            ])));

    Future.delayed(const Duration(seconds: 3), () {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('$platformName connected successfully'),
          duration: const Duration(seconds: 2)));
    });
  }

  void _toggleMultiSelectMode(String? accountId) {
    setState(() {
      _isMultiSelectMode = !_isMultiSelectMode;
      _selectedAccounts.clear();
      if (accountId != null && _isMultiSelectMode) {
        _selectedAccounts.add(accountId);
      }
    });
  }

  void _exitMultiSelectMode() {
    setState(() {
      _isMultiSelectMode = false;
      _selectedAccounts.clear();
    });
  }

  void _toggleAccountSelection(String accountId) {
    setState(() {
      if (_selectedAccounts.contains(accountId)) {
        _selectedAccounts.remove(accountId);
      } else {
        _selectedAccounts.add(accountId);
      }
    });
  }

  void _bulkRefresh() {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Refreshing ${_selectedAccounts.length} accounts...'),
        duration: const Duration(seconds: 2)));
    _exitMultiSelectMode();
  }

  void _bulkDisconnect() {
    showDialog(
        context: context,
        builder: (context) => AlertDialog(
                title: const Text('Disconnect Accounts'),
                content: Text(
                    'Are you sure you want to disconnect ${_selectedAccounts.length} accounts? This action cannot be undone.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel')),
                  ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        setState(() {
                          _connectedAccounts.removeWhere((account) =>
                              _selectedAccounts.contains(account["id"]));
                        });
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(
                                '${_selectedAccounts.length} accounts disconnected'),
                            duration: const Duration(seconds: 2)));
                        _exitMultiSelectMode();
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.error,
                          foregroundColor:
                              Theme.of(context).colorScheme.onError),
                      child: const Text('Disconnect')),
                ]));
  }

  void _showAuditLog() {
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => Container(
            height: 70.h,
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
                  child: Text('Audit Log',
                      style: Theme.of(context).textTheme.titleLarge)),
              const Expanded(
                  child: Center(
                      child: Text('Audit log entries will be displayed here'))),
            ])));
  }
}
