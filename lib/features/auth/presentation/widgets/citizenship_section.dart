import 'dart:io';

import 'package:attendance_flutter/core/common/app_card.dart';
import 'package:attendance_flutter/core/common/app_loading_indicator.dart';
import 'package:attendance_flutter/core/common/app_theme.dart';
import 'package:attendance_flutter/core/common/app_top_bar.dart';
import 'package:attendance_flutter/features/auth/presentation/view_model/state/auth_state.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// One compact row: a thumbnail that opens full screen, the status and the
/// next action. Choosing a photo adds the upload button below it.
class CitizenshipSection extends StatefulWidget {
  const CitizenshipSection({
    required this.auth,
    required this.busy,
    required this.onChoosePhoto,
    required this.onUpload,
    required this.onRetry,
    super.key,
  });

  final AuthState auth;
  final bool busy;
  final VoidCallback onChoosePhoto;
  final VoidCallback onUpload;
  final VoidCallback onRetry;

  @override
  State<CitizenshipSection> createState() => _CitizenshipSectionState();
}

class _CitizenshipSectionState extends State<CitizenshipSection> {
  /// Tied to the link, so a newly uploaded document starts fresh.
  String? _failedUrl;

  void _retry() {
    setState(() => _failedUrl = null);
    widget.onRetry();
  }

  void _openFullScreen(ImageProvider image) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => _CitizenshipViewer(image: image),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = widget.auth;
    final path = auth.citizenshipPath;
    final url = auth.citizenshipUrl;
    final hasPhoto = path != null;
    final loading =
        !hasPhoto &&
        auth.citizenshipError == null &&
        (auth.isLoadingCitizenship || !auth.hasLoadedCitizenship);
    final error = hasPhoto || loading
        ? null
        : auth.citizenshipError ??
              (url != null && url == _failedUrl
                  ? 'The document could not be displayed.'
                  : null);
    // A plain request: the link is already signed, so no auth header is sent.
    final ImageProvider? image = hasPhoto
        ? ResizeImage(FileImage(File(path)), width: 1600)
        : url != null && !loading && error == null
        ? NetworkImage(url)
        : null;

    final (title, caption) = hasPhoto
        ? ('Ready to upload', 'Tap the image to check it is readable.')
        : loading
        ? ('Loading...', null)
        : error != null
        ? ('Unavailable', error)
        : url != null
        ? ('Uploaded', 'Tap the image to view it.')
        : ('Not uploaded yet', 'Add one image of the front and back.');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AppSectionTitle('Citizenship'),
        AppCard(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  _thumbnail(image, loading: loading),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: AppText.label),
                        if (caption != null) ...[
                          const SizedBox(height: 2),
                          Text(caption, style: AppText.caption),
                        ],
                        if (error != null)
                          TextButton(
                            onPressed: widget.busy ? null : _retry,
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              alignment: Alignment.centerLeft,
                            ),
                            child: const Text('Try again'),
                          ),
                      ],
                    ),
                  ),
                  if (!loading)
                    TextButton(
                      onPressed: widget.busy ? null : widget.onChoosePhoto,
                      child: Text(
                        hasPhoto
                            ? 'Change'
                            : url != null
                            ? 'Replace'
                            : 'Add',
                      ),
                    ),
                ],
              ),
              if (hasPhoto) ...[
                const SizedBox(height: 12),
                if (auth.isUploadingCitizenship) ...[
                  const LinearProgressIndicator(),
                  const SizedBox(height: 12),
                ],
                FilledButton(
                  onPressed: widget.busy ? null : widget.onUpload,
                  child: Text(
                    auth.isUploadingCitizenship
                        ? 'Uploading...'
                        : 'Upload citizenship',
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _thumbnail(ImageProvider? image, {required bool loading}) {
    return Semantics(
      button: image != null,
      label: image == null ? null : 'View citizenship full screen',
      child: Material(
        color: AppColors.fill,
        borderRadius: AppRadius.control,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: image == null ? null : () => _openFullScreen(image),
          child: SizedBox(
            width: 72,
            height: 56,
            child: image != null
                ? _PrivateImage(
                    image: image,
                    onError: () =>
                        setState(() => _failedUrl = widget.auth.citizenshipUrl),
                  )
                : loading
                ? const Center(
                    child: AppLoadingIndicator(size: 20, strokeWidth: 2),
                  )
                : const Icon(
                    LucideIcons.idCard,
                    size: 24,
                    color: AppColors.hint,
                  ),
          ),
        ),
      ),
    );
  }
}

class _CitizenshipViewer extends StatelessWidget {
  const _CitizenshipViewer({required this.image});

  /// Already held in memory by the thumbnail, so an expired link still opens.
  final ImageProvider image;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const AppTopBar(
      title: 'Citizenship',
      automaticallyImplyLeading: true,
    ),
    body: SafeArea(
      top: false,
      child: InteractiveViewer(
        maxScale: 5,
        child: SizedBox.expand(
          child: Image(
            image: image,
            fit: BoxFit.contain,
            semanticLabel: 'Citizenship document',
            errorBuilder: (_, _, _) => const Center(
              child: Text(
                'The document could not be displayed.',
                style: AppText.body,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Shows an ID photo and drops it from the in-memory image cache once it is no
/// longer on screen. Nothing is written to disk.
class _PrivateImage extends StatefulWidget {
  const _PrivateImage({required this.image, required this.onError});

  final ImageProvider image;
  final VoidCallback onError;

  @override
  State<_PrivateImage> createState() => _PrivateImageState();
}

class _PrivateImageState extends State<_PrivateImage> {
  /// A chosen photo that fails to decode keeps this icon instead.
  static const _fallback = Icon(
    LucideIcons.imageOff,
    size: 24,
    color: AppColors.hint,
  );

  @override
  void didUpdateWidget(_PrivateImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.image != widget.image) oldWidget.image.evict();
  }

  @override
  void dispose() {
    widget.image.evict();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Image(
    image: widget.image,
    fit: BoxFit.cover,
    excludeFromSemantics: true,
    loadingBuilder: (_, child, progress) => progress == null
        ? child
        : const Center(child: AppLoadingIndicator(size: 20, strokeWidth: 2)),
    errorBuilder: (_, _, _) {
      if (widget.image is NetworkImage) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) widget.onError();
        });
      }
      return _fallback;
    },
  );
}
