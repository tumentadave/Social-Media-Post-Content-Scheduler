import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class RichTextEditorWidget extends StatefulWidget {
  final TextEditingController textController;
  final Function(String) onTextChanged;
  final Function(String) onHashtagDetected;
  final Function(String) onMentionDetected;
  final bool isExpanded;
  final Function() onExpandToggle;

  const RichTextEditorWidget({
    super.key,
    required this.textController,
    required this.onTextChanged,
    required this.onHashtagDetected,
    required this.onMentionDetected,
    required this.isExpanded,
    required this.onExpandToggle,
  });

  @override
  State<RichTextEditorWidget> createState() => _RichTextEditorWidgetState();
}

class _RichTextEditorWidgetState extends State<RichTextEditorWidget> {
  bool _isBold = false;
  bool _isItalic = false;
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          _buildFormattingToolbar(context, colorScheme),
          Divider(
            height: 1,
            color: colorScheme.outline.withValues(alpha: 0.2),
          ),
          _buildTextEditor(context, colorScheme),
        ],
      ),
    );
  }

  Widget _buildFormattingToolbar(
      BuildContext context, ColorScheme colorScheme) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      child: Row(
        children: [
          _buildToolbarButton(
            context,
            'format_bold',
            _isBold,
            () => setState(() => _isBold = !_isBold),
            'Bold',
          ),
          SizedBox(width: 2.w),
          _buildToolbarButton(
            context,
            'format_italic',
            _isItalic,
            () => setState(() => _isItalic = !_isItalic),
            'Italic',
          ),
          SizedBox(width: 2.w),
          _buildToolbarButton(
            context,
            'tag',
            false,
            () => _insertText('#'),
            'Hashtag',
          ),
          SizedBox(width: 2.w),
          _buildToolbarButton(
            context,
            'alternate_email',
            false,
            () => _insertText('@'),
            'Mention',
          ),
          const Spacer(),
          GestureDetector(
            onTap: widget.onExpandToggle,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomIconWidget(
                    iconName: widget.isExpanded ? 'unfold_less' : 'unfold_more',
                    color: colorScheme.primary,
                    size: 16,
                  ),
                  SizedBox(width: 1.w),
                  Text(
                    widget.isExpanded ? 'Collapse' : 'Expand',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolbarButton(
    BuildContext context,
    String iconName,
    bool isActive,
    VoidCallback onTap,
    String tooltip,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(2.w),
          decoration: BoxDecoration(
            color: isActive
                ? colorScheme.primary.withValues(alpha: 0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
            border: isActive
                ? Border.all(color: colorScheme.primary, width: 1)
                : null,
          ),
          child: CustomIconWidget(
            iconName: iconName,
            color: isActive ? colorScheme.primary : colorScheme.onSurface,
            size: 18,
          ),
        ),
      ),
    );
  }

  Widget _buildTextEditor(BuildContext context, ColorScheme colorScheme) {
    return Container(
      constraints: BoxConstraints(
        minHeight: widget.isExpanded ? 30.h : 15.h,
        maxHeight: widget.isExpanded ? 40.h : 20.h,
      ),
      padding: EdgeInsets.all(4.w),
      child: TextField(
        controller: widget.textController,
        focusNode: _focusNode,
        maxLines: null,
        expands: true,
        textAlignVertical: TextAlignVertical.top,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: _isBold ? FontWeight.bold : FontWeight.normal,
              fontStyle: _isItalic ? FontStyle.italic : FontStyle.normal,
            ),
        decoration: InputDecoration(
          hintText: 'What\'s on your mind? Share your thoughts...',
          hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.5),
              ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: EdgeInsets.zero,
        ),
        onChanged: (text) {
          widget.onTextChanged(text);
          _detectHashtagsAndMentions(text);
        },
      ),
    );
  }

  void _insertText(String text) {
    final currentPosition = widget.textController.selection.baseOffset;
    final currentText = widget.textController.text;

    if (currentPosition >= 0) {
      final newText = currentText.substring(0, currentPosition) +
          text +
          currentText.substring(currentPosition);

      widget.textController.text = newText;
      widget.textController.selection = TextSelection.fromPosition(
        TextPosition(offset: currentPosition + text.length),
      );

      widget.onTextChanged(newText);
      _detectHashtagsAndMentions(newText);
    }
  }

  void _detectHashtagsAndMentions(String text) {
    // Detect hashtags
    final hashtagRegex = RegExp(r'#\w+');
    final hashtags = hashtagRegex.allMatches(text);
    for (final match in hashtags) {
      widget.onHashtagDetected(match.group(0) ?? '');
    }

    // Detect mentions
    final mentionRegex = RegExp(r'@\w+');
    final mentions = mentionRegex.allMatches(text);
    for (final match in mentions) {
      widget.onMentionDetected(match.group(0) ?? '');
    }
  }
}
