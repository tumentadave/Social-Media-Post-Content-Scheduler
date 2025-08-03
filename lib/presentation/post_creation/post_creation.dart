import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/draft_status_widget.dart';
import './widgets/hashtag_suggestions_widget.dart';
import './widgets/media_attachment_widget.dart';
import './widgets/platform_preview_widget.dart';
import './widgets/platform_selector_widget.dart';
import './widgets/rich_text_editor_widget.dart';

class PostCreation extends StatefulWidget {
  const PostCreation({super.key});

  @override
  State<PostCreation> createState() => _PostCreationState();
}

class _PostCreationState extends State<PostCreation>
    with TickerProviderStateMixin {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // Platform selection state
  Map<String, bool> _selectedPlatforms = {
    'linkedin': true,
    'facebook': false,
    'twitter': false,
  };

  // Content state
  String _currentText = '';
  List<Map<String, dynamic>> _attachments = [];
  List<String> _hashtagSuggestions = [];
  bool _isEditorExpanded = false;
  bool _showHashtagSuggestions = false;
  bool _showPlatformPreviews = false;

  // Draft and collaboration state
  DateTime? _lastSaved;
  bool _isSaving = false;
  bool _isOnline = true;
  int _collaboratorCount = 0;

  // Character limits for platforms
  final Map<String, int> _characterLimits = {
    'linkedin': 3000,
    'facebook': 63206,
    'twitter': 280,
  };

  @override
  void initState() {
    super.initState();
    _initializeMockData();
    _simulateCollaboration();
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _initializeMockData() {
    _hashtagSuggestions = [
      '#DigitalMarketing',
      '#ContentStrategy',
      '#SocialMedia',
      '#MarketingTech',
      '#BusinessGrowth',
      '#MarketingTips',
      '#ContentCreation',
      '#SocialMediaTips',
      '#EnterpriseMarketing',
      '#MarketingAutomation',
    ];
  }

  void _simulateCollaboration() {
    // Simulate real-time collaboration
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _collaboratorCount = 2;
        });
      }
    });

    Future.delayed(const Duration(seconds: 8), () {
      if (mounted) {
        setState(() {
          _collaboratorCount = 1;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: _buildAppBar(context, colorScheme),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: EdgeInsets.all(4.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Platform Selector
                    PlatformSelectorWidget(
                      selectedPlatforms: _selectedPlatforms,
                      onPlatformToggle: _handlePlatformToggle,
                      characterCounts: _characterLimits,
                      currentTextLength: _currentText.length,
                    ),

                    SizedBox(height: 3.h),

                    // Rich Text Editor
                    RichTextEditorWidget(
                      textController: _textController,
                      onTextChanged: _handleTextChanged,
                      onHashtagDetected: _handleHashtagDetected,
                      onMentionDetected: _handleMentionDetected,
                      isExpanded: _isEditorExpanded,
                      onExpandToggle: () => setState(() {
                        _isEditorExpanded = !_isEditorExpanded;
                      }),
                    ),

                    // Hashtag Suggestions
                    HashtagSuggestionsWidget(
                      suggestions: _hashtagSuggestions,
                      onHashtagSelected: _handleHashtagSelected,
                      isVisible: _showHashtagSuggestions,
                    ),

                    SizedBox(height: 3.h),

                    // Media Attachments
                    MediaAttachmentWidget(
                      attachments: _attachments,
                      onMediaAdded: _handleMediaAdded,
                      onMediaRemoved: _handleMediaRemoved,
                    ),

                    SizedBox(height: 3.h),

                    // Platform Previews
                    PlatformPreviewWidget(
                      content: _currentText,
                      attachments: _attachments,
                      selectedPlatforms: _selectedPlatforms,
                      isVisible: _showPlatformPreviews,
                    ),

                    SizedBox(height: 3.h),

                    // Draft Status
                    DraftStatusWidget(
                      lastSaved: _lastSaved,
                      isSaving: _isSaving,
                      isOnline: _isOnline,
                      collaboratorCount: _collaboratorCount,
                      onSaveDraft: _handleSaveDraft,
                    ),

                    SizedBox(height: 10.h), // Bottom padding for FAB
                  ],
                ),
              ),
            ),

            // Bottom Action Bar
            _buildBottomActionBar(context, colorScheme),
          ],
        ),
      ),
      floatingActionButton: _buildPreviewToggleFAB(context, colorScheme),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  PreferredSizeWidget _buildAppBar(
      BuildContext context, ColorScheme colorScheme) {
    return AppBar(
      title: Text(
        'Create Post',
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
      ),
      leading: IconButton(
        onPressed: () => _handleCancel(context),
        icon: CustomIconWidget(
          iconName: 'close',
          color: colorScheme.onSurface,
          size: 24,
        ),
        tooltip: 'Cancel',
      ),
      actions: [
        TextButton(
          onPressed: _canProceedToNext() ? () => _handleNext(context) : null,
          child: Text(
            'Next',
            style: TextStyle(
              color: _canProceedToNext()
                  ? colorScheme.primary
                  : colorScheme.onSurface.withValues(alpha: 0.4),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        SizedBox(width: 2.w),
      ],
      backgroundColor: colorScheme.surface,
      elevation: 1,
    );
  }

  Widget _buildBottomActionBar(BuildContext context, ColorScheme colorScheme) {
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
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _handleSaveDraft,
                icon: CustomIconWidget(
                  iconName: 'save',
                  color: colorScheme.primary,
                  size: 20,
                ),
                label: const Text('Save Draft'),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 2.h),
                ),
              ),
            ),
            SizedBox(width: 4.w),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _canSchedulePost() ? _handleSchedulePost : null,
                icon: CustomIconWidget(
                  iconName: 'schedule',
                  color: _canSchedulePost()
                      ? colorScheme.onPrimary
                      : colorScheme.onSurface.withValues(alpha: 0.4),
                  size: 20,
                ),
                label: const Text('Schedule Post'),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 2.h),
                  backgroundColor: _canSchedulePost()
                      ? colorScheme.primary
                      : colorScheme.outline.withValues(alpha: 0.2),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewToggleFAB(BuildContext context, ColorScheme colorScheme) {
    return FloatingActionButton.extended(
      onPressed: () => setState(() {
        _showPlatformPreviews = !_showPlatformPreviews;
      }),
      icon: CustomIconWidget(
        iconName: _showPlatformPreviews ? 'visibility_off' : 'visibility',
        color: colorScheme.onPrimary,
        size: 20,
      ),
      label: Text(_showPlatformPreviews ? 'Hide Preview' : 'Show Preview'),
      backgroundColor: colorScheme.primary,
      foregroundColor: colorScheme.onPrimary,
    );
  }

  void _handlePlatformToggle(String platform, bool isSelected) {
    setState(() {
      _selectedPlatforms[platform] = isSelected;
    });

    // Auto-save when platform selection changes
    _autoSave();
  }

  void _handleTextChanged(String text) {
    setState(() {
      _currentText = text;
      _showHashtagSuggestions = text.contains('#') && text.length > 1;
    });

    // Auto-save after text changes
    _autoSave();
  }

  void _handleHashtagDetected(String hashtag) {
    // Update hashtag suggestions based on detected hashtags
    if (hashtag.isNotEmpty && !_hashtagSuggestions.contains(hashtag)) {
      setState(() {
        _hashtagSuggestions.insert(0, hashtag);
      });
    }
  }

  void _handleMentionDetected(String mention) {
    // Handle mention detection for user lookup
    debugPrint('Mention detected: $mention');
  }

  void _handleHashtagSelected(String hashtag) {
    final currentPosition = _textController.selection.baseOffset;
    final currentText = _textController.text;

    // Find the last # position before cursor
    int hashPosition = currentText.lastIndexOf('#', currentPosition - 1);

    if (hashPosition != -1) {
      final beforeHash = currentText.substring(0, hashPosition);
      final afterCursor = currentText.substring(currentPosition);
      final newText = beforeHash + hashtag + ' ' + afterCursor;

      _textController.text = newText;
      _textController.selection = TextSelection.fromPosition(
        TextPosition(offset: hashPosition + hashtag.length + 1),
      );

      _handleTextChanged(newText);
    }
  }

  void _handleMediaAdded(Map<String, dynamic> media) {
    setState(() {
      _attachments.add(media);
    });

    _autoSave();
  }

  void _handleMediaRemoved(int index) {
    setState(() {
      _attachments.removeAt(index);
    });

    _autoSave();
  }

  void _handleSaveDraft() {
    setState(() {
      _isSaving = true;
    });

    // Simulate save operation
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _lastSaved = DateTime.now();
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Draft saved successfully'),
            backgroundColor: Theme.of(context).colorScheme.tertiary,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    });
  }

  void _autoSave() {
    // Auto-save after 3 seconds of inactivity
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && !_isSaving) {
        _handleSaveDraft();
      }
    });
  }

  void _handleSchedulePost() {
    Navigator.pushNamed(context, '/content-calendar');
  }

  void _handleCancel(BuildContext context) {
    if (_currentText.isNotEmpty || _attachments.isNotEmpty) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Discard Changes?'),
          content: const Text(
              'You have unsaved changes. Are you sure you want to discard them?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Keep Editing'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: Text(
                'Discard',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ],
        ),
      );
    } else {
      Navigator.pop(context);
    }
  }

  void _handleNext(BuildContext context) {
    // Navigate to content calendar for scheduling
    Navigator.pushNamed(context, '/content-calendar');
  }

  bool _canProceedToNext() {
    return _currentText.trim().isNotEmpty &&
        _selectedPlatforms.values.any((selected) => selected);
  }

  bool _canSchedulePost() {
    return _canProceedToNext() && !_hasCharacterLimitExceeded();
  }

  bool _hasCharacterLimitExceeded() {
    for (final entry in _selectedPlatforms.entries) {
      if (entry.value && _currentText.length > _characterLimits[entry.key]!) {
        return true;
      }
    }
    return false;
  }
}
