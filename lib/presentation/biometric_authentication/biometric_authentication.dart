import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/authentication_error_widget.dart';
import './widgets/biometric_prompt_widget.dart';
import './widgets/enterprise_logo_widget.dart';
import './widgets/sso_login_widget.dart';

/// Biometric Authentication screen for secure enterprise login
/// Supports Face ID, Touch ID, Android biometric authentication with SSO fallback
class BiometricAuthentication extends StatefulWidget {
  const BiometricAuthentication({super.key});

  @override
  State<BiometricAuthentication> createState() =>
      _BiometricAuthenticationState();
}

class _BiometricAuthenticationState extends State<BiometricAuthentication>
    with TickerProviderStateMixin {
  // Authentication state management
  bool _isBiometricLoading = false;
  bool _isSsoLoading = false;
  bool _biometricAvailable = true;
  String _biometricType = 'fingerprint';
  String? _errorType;
  String? _errorMessage;
  int _failedAttempts = 0;
  int? _attemptsRemaining;
  String? _lockoutTimeRemaining;

  // Animation controllers
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Mock authentication preferences
  bool _preferBiometric = true;

  // Mock enterprise credentials for testing
  final Map<String, String> _mockCredentials = {
    'admin': 'admin123',
    'manager': 'manager456',
    'coordinator': 'coord789',
  };

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _checkBiometricAvailability();
    _loadAuthenticationPreference();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  /// Initialize animations for smooth UI transitions
  void _initializeAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));

    // Start animations
    _fadeController.forward();
    _slideController.forward();
  }

  /// Check biometric availability and determine type
  Future<void> _checkBiometricAvailability() async {
    try {
      // Simulate biometric availability check
      await Future.delayed(const Duration(milliseconds: 500));

      // Mock biometric type detection based on platform
      setState(() {
        _biometricAvailable = true;
        _biometricType = Theme.of(context).platform == TargetPlatform.iOS
            ? 'face'
            : 'fingerprint';
      });
    } catch (e) {
      setState(() {
        _biometricAvailable = false;
        _errorType = 'biometric_unavailable';
        _errorMessage =
            'Biometric authentication is not available on this device. Please use Enterprise Login.';
      });
    }
  }

  /// Load user's authentication preference from encrypted storage
  Future<void> _loadAuthenticationPreference() async {
    try {
      // Simulate loading preference from encrypted storage
      await Future.delayed(const Duration(milliseconds: 300));
      // In real implementation, load from secure storage
      setState(() {
        _preferBiometric = true;
      });
    } catch (e) {
      // Default to biometric if preference loading fails
      setState(() {
        _preferBiometric = true;
      });
    }
  }

  /// Handle biometric authentication trigger
  Future<void> _handleBiometricAuthentication() async {
    if (!_biometricAvailable) {
      _showBiometricUnavailableError();
      return;
    }

    setState(() {
      _isBiometricLoading = true;
      _errorType = null;
      _errorMessage = null;
    });

    try {
      // Simulate biometric authentication process
      await Future.delayed(const Duration(milliseconds: 1500));

      // Mock authentication result (80% success rate for demo)
      final isSuccess = DateTime.now().millisecond % 10 < 8;

      if (isSuccess) {
        await _handleAuthenticationSuccess();
      } else {
        await _handleBiometricFailure();
      }
    } catch (e) {
      await _handleBiometricError(e.toString());
    } finally {
      if (mounted) {
        setState(() {
          _isBiometricLoading = false;
        });
      }
    }
  }

  /// Handle successful authentication
  Future<void> _handleAuthenticationSuccess() async {
    // Trigger haptic feedback
    HapticFeedback.heavyImpact();

    // Save authentication preference
    await _saveAuthenticationPreference(true);

    // Log authentication attempt for compliance
    await _logAuthenticationAttempt('biometric_success');

    // Navigate to dashboard
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/content-dashboard',
        (route) => false,
      );
    }
  }

  /// Handle biometric authentication failure
  Future<void> _handleBiometricFailure() async {
    _failedAttempts++;

    // Log failed attempt
    await _logAuthenticationAttempt('biometric_failure');

    if (_failedAttempts >= 3) {
      // Trigger biometric lockout
      setState(() {
        _errorType = 'biometric_lockout';
        _errorMessage =
            'Too many failed attempts. Biometric authentication is temporarily locked.';
        _lockoutTimeRemaining = '5 minutes';
        _attemptsRemaining = null;
      });

      // Start lockout timer
      _startLockoutTimer();
    } else {
      setState(() {
        _errorType = 'biometric_failure';
        _errorMessage = 'Biometric authentication failed. Please try again.';
        _attemptsRemaining = 3 - _failedAttempts;
        _lockoutTimeRemaining = null;
      });
    }
  }

  /// Handle biometric authentication error
  Future<void> _handleBiometricError(String error) async {
    await _logAuthenticationAttempt('biometric_error');

    setState(() {
      _errorType = 'biometric_failure';
      _errorMessage =
          'Authentication failed. Please try again or use Enterprise Login.';
      _attemptsRemaining = _failedAttempts < 3 ? 3 - _failedAttempts : null;
    });
  }

  /// Show biometric unavailable error
  void _showBiometricUnavailableError() {
    setState(() {
      _errorType = 'biometric_unavailable';
      _errorMessage =
          'Biometric authentication is not available. Please use Enterprise Login.';
    });
  }

  /// Start lockout timer
  void _startLockoutTimer() {
    // In real implementation, this would be a proper countdown timer
    Future.delayed(const Duration(seconds: 10), () {
      if (mounted) {
        setState(() {
          _errorType = null;
          _errorMessage = null;
          _lockoutTimeRemaining = null;
          _failedAttempts = 0;
        });
      }
    });
  }

  /// Handle SSO authentication
  Future<void> _handleSsoAuthentication() async {
    setState(() {
      _isSsoLoading = true;
      _errorType = null;
      _errorMessage = null;
    });

    try {
      // Simulate SSO authentication process
      await Future.delayed(const Duration(milliseconds: 2000));

      // Mock SSO validation (90% success rate for demo)
      final isSuccess = DateTime.now().millisecond % 10 < 9;

      if (isSuccess) {
        await _handleSsoSuccess();
      } else {
        await _handleSsoFailure();
      }
    } catch (e) {
      await _handleSsoError(e.toString());
    } finally {
      if (mounted) {
        setState(() {
          _isSsoLoading = false;
        });
      }
    }
  }

  /// Handle successful SSO authentication
  Future<void> _handleSsoSuccess() async {
    // Save authentication preference
    await _saveAuthenticationPreference(false);

    // Log authentication attempt
    await _logAuthenticationAttempt('sso_success');

    // Navigate to dashboard
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/content-dashboard',
        (route) => false,
      );
    }
  }

  /// Handle SSO authentication failure
  Future<void> _handleSsoFailure() async {
    await _logAuthenticationAttempt('sso_failure');

    setState(() {
      _errorType = 'sso_timeout';
      _errorMessage =
          'Connection to Enterprise Directory timed out. Please check your network connection and try again.';
    });
  }

  /// Handle SSO authentication error
  Future<void> _handleSsoError(String error) async {
    await _logAuthenticationAttempt('sso_error');

    if (error.contains('certificate')) {
      setState(() {
        _errorType = 'certificate_error';
        _errorMessage =
            'Security certificate validation failed. Please contact IT support for assistance.';
      });
    } else {
      setState(() {
        _errorType = 'sso_timeout';
        _errorMessage =
            'Unable to connect to Enterprise Directory. Please try again.';
      });
    }
  }

  /// Save authentication preference to encrypted storage
  Future<void> _saveAuthenticationPreference(bool preferBiometric) async {
    try {
      // Simulate saving to encrypted storage
      await Future.delayed(const Duration(milliseconds: 100));
      _preferBiometric = preferBiometric;
    } catch (e) {
      // Fail silently if preference saving fails
    }
  }

  /// Log authentication attempt for compliance
  Future<void> _logAuthenticationAttempt(String attemptType) async {
    try {
      // Simulate logging to audit trail
      await Future.delayed(const Duration(milliseconds: 50));

      final logEntry = {
        'timestamp': DateTime.now().toIso8601String(),
        'attempt_type': attemptType,
        'device_id': 'mock_device_id',
        'app_version': '1.0.0',
        'platform': Theme.of(context).platform.toString(),
      };

      // In real implementation, send to compliance logging service
      debugPrint('Audit Log: $logEntry');
    } catch (e) {
      // Fail silently if logging fails
    }
  }

  /// Handle retry authentication
  void _handleRetryAuthentication() {
    setState(() {
      _errorType = null;
      _errorMessage = null;
      _attemptsRemaining = null;
    });
  }

  /// Handle contact IT support
  void _handleContactSupport() {
    // In real implementation, this would open support ticket or contact form
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('IT Support Contact'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('For technical assistance, please contact:'),
            const SizedBox(height: 16),
            const Text('Email: it-support@company.com'),
            const Text('Phone: +1 (555) 123-4567'),
            const Text('Ticket Portal: support.company.com'),
            const SizedBox(height: 16),
            const Text('Reference Code: AUTH_ERROR_2025080319'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  /// Handle back gesture - exit app for security
  Future<bool> _handleBackPress() async {
    SystemNavigator.pop();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return WillPopScope(
      onWillPop: _handleBackPress,
      child: Scaffold(
        backgroundColor: colorScheme.surface,
        body: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: MediaQuery.of(context).size.height -
                        MediaQuery.of(context).padding.top -
                        MediaQuery.of(context).padding.bottom,
                  ),
                  child: Column(
                    children: [
                      SizedBox(height: 8.h),

                      // Company logo with enterprise security badge
                      const EnterpriseLogoWidget(
                        showSecurityBadge: true,
                      ),

                      SizedBox(height: 6.h),

                      // Error display
                      if (_errorType != null && _errorMessage != null)
                        Padding(
                          padding: EdgeInsets.only(bottom: 4.h),
                          child: AuthenticationErrorWidget(
                            errorType: _errorType!,
                            errorMessage: _errorMessage!,
                            onRetry: _lockoutTimeRemaining == null
                                ? _handleRetryAuthentication
                                : null,
                            onContactSupport: _errorType == 'certificate_error'
                                ? _handleContactSupport
                                : null,
                            attemptsRemaining: _attemptsRemaining,
                            lockoutTimeRemaining: _lockoutTimeRemaining,
                          ),
                        ),

                      // Biometric authentication prompt
                      if (_biometricAvailable && _lockoutTimeRemaining == null)
                        BiometricPromptWidget(
                          isLoading: _isBiometricLoading,
                          onBiometricTap: _handleBiometricAuthentication,
                          biometricType: _biometricType,
                        ),

                      SizedBox(height: 4.h),

                      // SSO login option
                      SsoLoginWidget(
                        isLoading: _isSsoLoading,
                        onSsoTap: _handleSsoAuthentication,
                        loadingMessage: 'Connecting to Enterprise Directory',
                      ),

                      SizedBox(height: 6.h),

                      // Security and compliance footer
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(horizontal: 8.w),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CustomIconWidget(
                                  iconName: 'shield',
                                  color: colorScheme.onSurface
                                      .withValues(alpha: 0.4),
                                  size: 4.w,
                                ),
                                SizedBox(width: 2.w),
                                Text(
                                  'SOC 2 Type II Compliant',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurface
                                        .withValues(alpha: 0.4),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 1.h),
                            Text(
                              'Your authentication is secured with enterprise-grade encryption and logged for compliance audit requirements.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurface
                                    .withValues(alpha: 0.4),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 4.h),
                    ],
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