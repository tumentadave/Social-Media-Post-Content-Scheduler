import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

/// Widget for displaying authentication errors and retry options
class AuthenticationErrorWidget extends StatelessWidget {
  final String errorType;
  final String errorMessage;
  final VoidCallback? onRetry;
  final VoidCallback? onContactSupport;
  final int? attemptsRemaining;
  final String? lockoutTimeRemaining;

  const AuthenticationErrorWidget({
    super.key,
    required this.errorType,
    required this.errorMessage,
    this.onRetry,
    this.onContactSupport,
    this.attemptsRemaining,
    this.lockoutTimeRemaining,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 6.w),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.error.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Error icon
          Container(
            width: 12.w,
            height: 12.w,
            decoration: BoxDecoration(
              color: colorScheme.error.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: CustomIconWidget(
                iconName: _getErrorIcon(),
                color: colorScheme.error,
                size: 6.w,
              ),
            ),
          ),

          SizedBox(height: 2.h),

          // Error title
          Text(
            _getErrorTitle(),
            style: theme.textTheme.titleMedium?.copyWith(
              color: colorScheme.error,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),

          SizedBox(height: 1.h),

          // Error message
          Text(
            errorMessage,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.7),
            ),
            textAlign: TextAlign.center,
          ),

          // Additional info based on error type
          if (attemptsRemaining != null && attemptsRemaining! > 0) ...[
            SizedBox(height: 1.h),
            Text(
              'Attempts remaining: $attemptsRemaining',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.error,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],

          if (lockoutTimeRemaining != null) ...[
            SizedBox(height: 1.h),
            Text(
              'Try again in $lockoutTimeRemaining',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.error,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],

          SizedBox(height: 3.h),

          // Action buttons
          Row(
            children: [
              if (onRetry != null && lockoutTimeRemaining == null) ...[
                Expanded(
                  child: OutlinedButton(
                    onPressed: onRetry,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: colorScheme.error,
                        width: 1,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'Try Again',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                if (onContactSupport != null) SizedBox(width: 3.w),
              ],
              if (onContactSupport != null)
                Expanded(
                  child: ElevatedButton(
                    onPressed: onContactSupport,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorScheme.error,
                      foregroundColor: colorScheme.onError,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'Contact IT Support',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.onError,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _getErrorIcon() {
    switch (errorType.toLowerCase()) {
      case 'biometric_lockout':
        return 'lock_clock';
      case 'biometric_unavailable':
        return 'fingerprint_off';
      case 'sso_timeout':
        return 'wifi_off';
      case 'certificate_error':
        return 'security';
      case 'biometric_failure':
        return 'error_outline';
      default:
        return 'warning';
    }
  }

  String _getErrorTitle() {
    switch (errorType.toLowerCase()) {
      case 'biometric_lockout':
        return 'Biometric Authentication Locked';
      case 'biometric_unavailable':
        return 'Biometric Authentication Unavailable';
      case 'sso_timeout':
        return 'Connection Timeout';
      case 'certificate_error':
        return 'Security Certificate Error';
      case 'biometric_failure':
        return 'Authentication Failed';
      default:
        return 'Authentication Error';
    }
  }
}
