import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class MediaAttachmentWidget extends StatefulWidget {
  final List<Map<String, dynamic>> attachments;
  final Function(Map<String, dynamic>) onMediaAdded;
  final Function(int) onMediaRemoved;

  const MediaAttachmentWidget({
    super.key,
    required this.attachments,
    required this.onMediaAdded,
    required this.onMediaRemoved,
  });

  @override
  State<MediaAttachmentWidget> createState() => _MediaAttachmentWidgetState();
}

class _MediaAttachmentWidgetState extends State<MediaAttachmentWidget> {
  final ImagePicker _picker = ImagePicker();
  List<CameraDescription> _cameras = [];
  CameraController? _cameraController;
  bool _isCameraInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isNotEmpty) {
        final camera = kIsWeb 
            ? _cameras.firstWhere(
                (c) => c.lensDirection == CameraLensDirection.front,
                orElse: () => _cameras.first,
              )
            : _cameras.firstWhere(
                (c) => c.lensDirection == CameraLensDirection.back,
                orElse: () => _cameras.first,
              );
        
        _cameraController = CameraController(
          camera,
          kIsWeb ? ResolutionPreset.medium : ResolutionPreset.high,
        );
        
        await _cameraController!.initialize();
        
        if (mounted) {
          setState(() {
            _isCameraInitialized = true;
          });
        }
        
        // Apply platform-specific settings
        await _applySettings();
      }
    } catch (e) {
      debugPrint('Camera initialization failed: $e');
    }
  }

  Future<void> _applySettings() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) return;
    
    try {
      await _cameraController!.setFocusMode(FocusMode.auto);
    } catch (e) {
      debugPrint('Focus mode setting failed: $e');
    }
    
    if (!kIsWeb) {
      try {
        await _cameraController!.setFlashMode(FlashMode.auto);
      } catch (e) {
        debugPrint('Flash mode setting failed: $e');
      }
    }
  }

  Future<bool> _requestCameraPermission() async {
    if (kIsWeb) return true;
    
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Media Attachments',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
              ),
              Text(
                '${widget.attachments.length}/10',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          if (widget.attachments.isEmpty)
            _buildEmptyState(context, colorScheme)
          else
            _buildAttachmentGrid(context, colorScheme),
          SizedBox(height: 2.h),
          _buildAddMediaButton(context, colorScheme),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, ColorScheme colorScheme) {
    return Container(
      height: 20.h,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'add_photo_alternate',
              color: colorScheme.onSurface.withValues(alpha: 0.4),
              size: 48,
            ),
            SizedBox(height: 2.h),
            Text(
              'Add photos, videos, or brand assets',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttachmentGrid(BuildContext context, ColorScheme colorScheme) {
    return SizedBox(
      height: 25.h,
      child: GridView.builder(
        scrollDirection: Axis.horizontal,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 1.0,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
        ),
        itemCount: widget.attachments.length,
        itemBuilder: (context, index) {
          return _buildAttachmentThumbnail(
            context,
            widget.attachments[index],
            index,
            colorScheme,
          );
        },
      ),
    );
  }

  Widget _buildAttachmentThumbnail(
    BuildContext context,
    Map<String, dynamic> attachment,
    int index,
    ColorScheme colorScheme,
  ) {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: colorScheme.outline.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: attachment['type'] == 'image'
                ? CustomImageWidget(
                    imageUrl: attachment['url'] as String,
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                  )
                : Container(
                    width: double.infinity,
                    height: double.infinity,
                    color: colorScheme.surface,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CustomIconWidget(
                          iconName: attachment['type'] == 'video'
                              ? 'play_circle_outline'
                              : 'insert_drive_file',
                          color: colorScheme.primary,
                          size: 32,
                        ),
                        SizedBox(height: 1.h),
                        Text(
                          attachment['name'] as String? ?? 'File',
                          style: Theme.of(context).textTheme.bodySmall,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
          ),
        ),
        Positioned(
          top: 4,
          right: 4,
          child: GestureDetector(
            onTap: () => widget.onMediaRemoved(index),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: colorScheme.error,
                shape: BoxShape.circle,
              ),
              child: CustomIconWidget(
                iconName: 'close',
                color: colorScheme.onError,
                size: 16,
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 4,
          left: 4,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
            decoration: BoxDecoration(
              color: colorScheme.surface.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomIconWidget(
                  iconName: 'check_circle',
                  color: colorScheme.tertiary,
                  size: 12,
                ),
                SizedBox(width: 1.w),
                Text(
                  'Compatible',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 8.sp,
                    color: colorScheme.tertiary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAddMediaButton(BuildContext context, ColorScheme colorScheme) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () => _showMediaOptions(context),
        icon: CustomIconWidget(
          iconName: 'add',
          color: colorScheme.primary,
          size: 20,
        ),
        label: const Text('Add Media'),
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.symmetric(vertical: 2.h),
          side: BorderSide(
            color: colorScheme.primary.withValues(alpha: 0.5),
            width: 1,
          ),
        ),
      ),
    );
  }

  void _showMediaOptions(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: EdgeInsets.all(4.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: colorScheme.outline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 3.h),
            Text(
              'Add Media',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 4.h),
            _buildMediaOption(
              context,
              'Camera',
              'camera_alt',
              'Take a photo or video',
              () => _captureFromCamera(context),
            ),
            _buildMediaOption(
              context,
              'Photo Library',
              'photo_library',
              'Choose from your photos',
              () => _pickFromGallery(context, ImageSource.gallery),
            ),
            _buildMediaOption(
              context,
              'Video Library',
              'video_library',
              'Choose from your videos',
              () => _pickVideo(context),
            ),
            _buildMediaOption(
              context,
              'Brand Assets',
              'business',
              'Access SharePoint assets',
              () => _accessBrandAssets(context),
            ),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  Widget _buildMediaOption(
    BuildContext context,
    String title,
    String iconName,
    String subtitle,
    VoidCallback onTap,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      child: ListTile(
        onTap: () {
          Navigator.pop(context);
          onTap();
        },
        leading: Container(
          padding: EdgeInsets.all(3.w),
          decoration: BoxDecoration(
            color: colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: CustomIconWidget(
            iconName: iconName,
            color: colorScheme.primary,
            size: 24,
          ),
        ),
        title: Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
        trailing: CustomIconWidget(
          iconName: 'arrow_forward_ios',
          color: colorScheme.onSurface.withValues(alpha: 0.4),
          size: 16,
        ),
      ),
    );
  }

  Future<void> _captureFromCamera(BuildContext context) async {
    if (!await _requestCameraPermission()) {
      _showPermissionDeniedDialog(context, 'Camera');
      return;
    }

    if (_cameraController == null || !_isCameraInitialized) {
      await _initializeCamera();
    }

    if (_cameraController != null && _cameraController!.value.isInitialized) {
      try {
        final XFile photo = await _cameraController!.takePicture();
        
        final attachment = {
          'id': DateTime.now().millisecondsSinceEpoch.toString(),
          'type': 'image',
          'url': photo.path,
          'name': 'Camera Photo',
          'size': await photo.length(),
          'timestamp': DateTime.now(),
          'platforms': ['linkedin', 'facebook', 'twitter'],
        };
        
        widget.onMediaAdded(attachment);
      } catch (e) {
        _showErrorDialog(context, 'Failed to capture photo');
      }
    } else {
      _showErrorDialog(context, 'Camera not available');
    }
  }

  Future<void> _pickFromGallery(BuildContext context, ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(source: source);
      
      if (image != null) {
        final attachment = {
          'id': DateTime.now().millisecondsSinceEpoch.toString(),
          'type': 'image',
          'url': image.path,
          'name': image.name,
          'size': await image.length(),
          'timestamp': DateTime.now(),
          'platforms': ['linkedin', 'facebook', 'twitter'],
        };
        
        widget.onMediaAdded(attachment);
      }
    } catch (e) {
      _showErrorDialog(context, 'Failed to pick image');
    }
  }

  Future<void> _pickVideo(BuildContext context) async {
    try {
      final XFile? video = await _picker.pickVideo(source: ImageSource.gallery);
      
      if (video != null) {
        final attachment = {
          'id': DateTime.now().millisecondsSinceEpoch.toString(),
          'type': 'video',
          'url': video.path,
          'name': video.name,
          'size': await video.length(),
          'timestamp': DateTime.now(),
          'platforms': ['linkedin', 'facebook', 'twitter'],
        };
        
        widget.onMediaAdded(attachment);
      }
    } catch (e) {
      _showErrorDialog(context, 'Failed to pick video');
    }
  }

  Future<void> _accessBrandAssets(BuildContext context) async {
    // Mock brand assets from SharePoint integration
    final brandAssets = [
      {
        'id': 'brand_1',
        'type': 'image',
        'url': 'https://images.unsplash.com/photo-1560472354-b33ff0c44a43?w=500&h=500&fit=crop',
        'name': 'Company Logo',
        'size': 245760,
        'timestamp': DateTime.now(),
        'platforms': ['linkedin', 'facebook', 'twitter'],
      },
      {
        'id': 'brand_2',
        'type': 'image',
        'url': 'https://images.unsplash.com/photo-1553484771-371a605b060b?w=500&h=500&fit=crop',
        'name': 'Product Banner',
        'size': 512000,
        'timestamp': DateTime.now(),
        'platforms': ['linkedin', 'facebook', 'twitter'],
      },
    ];

    _showBrandAssetsDialog(context, brandAssets);
  }

  void _showBrandAssetsDialog(BuildContext context, List<Map<String, dynamic>> assets) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Brand Assets'),
        content: SizedBox(
          width: 80.w,
          height: 40.h,
          child: ListView.builder(
            itemCount: assets.length,
            itemBuilder: (context, index) {
              final asset = assets[index];
              return ListTile(
                leading: CustomImageWidget(
                  imageUrl: asset['url'] as String,
                  width: 50,
                  height: 50,
                  fit: BoxFit.cover,
                ),
                title: Text(asset['name'] as String),
                subtitle: Text('${((asset['size'] as int) / 1024).toStringAsFixed(1)} KB'),
                onTap: () {
                  Navigator.pop(context);
                  widget.onMediaAdded(asset);
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _showPermissionDeniedDialog(BuildContext context, String permission) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$permission Permission Required'),
        content: Text('Please grant $permission permission to use this feature.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}