import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../data/mcp_photos.dart';
import '../l10n/app_localizations.dart';
import '../widgets/notice_box.dart';

/// Returns the path of a new picture, or null if the user cancelled.
/// [camera] is true for the camera, false for the gallery.
typedef PhotoSource = Future<String?> Function(bool camera);

Future<String?> _pickWithPhone(bool camera) async {
  final file = await ImagePicker().pickImage(
    source: camera ? ImageSource.camera : ImageSource.gallery,
    // Big enough to read the card, small enough to keep storage low.
    maxWidth: 2000,
    imageQuality: 85,
    requestFullMetadata: false,
  );
  return file?.path;
}

/// Photos of the Mother and Child Protection card, kept on this phone.
class McpCardScreen extends StatefulWidget {
  final PhotoSource pickPhoto;
  const McpCardScreen({super.key, this.pickPhoto = _pickWithPhone});

  @override
  State<McpCardScreen> createState() => _McpCardScreenState();
}

class _McpCardScreenState extends State<McpCardScreen> {
  late AppLocalizations t;
  List<File>? _photos;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    t = AppLocalizations.of(context);
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    List<File> photos;
    try {
      photos = await McpPhotoStore.list();
    } catch (_) {
      photos = [];
    }
    if (!mounted) return;
    setState(() => _photos = photos);
  }

  void _toast(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _add(bool camera) async {
    try {
      final path = await widget.pickPhoto(camera);
      if (path == null) return;
      await McpPhotoStore.add(path);
      // A camera picture is a temporary copy in the app's cache: remove it
      // so only the private saved copy remains (gallery originals are the
      // user's own and are never touched).
      if (camera) {
        try {
          final temp = File(path);
          if (temp.existsSync()) temp.deleteSync();
        } catch (_) {}
      }
      await _load();
      _toast(t.mcpAdded);
    } catch (_) {
      _toast(t.mcpAddFailed);
    }
  }

  /// Asks first. Returns true if the photo was deleted.
  Future<bool> _delete(File photo) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(t.mcpDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(t.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(t.mcpDelete),
          ),
        ],
      ),
    );
    if (ok != true) return false;
    try {
      await McpPhotoStore.delete(photo);
    } catch (_) {
      _toast(t.mcpDeleteFailed);
      return false;
    }
    await _load();
    return true;
  }

  void _view(File photo, int number) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (viewer) => Scaffold(
          appBar: AppBar(
            title: Text(t.mcpPhotoNumber(number)),
            actions: [
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: t.mcpDelete,
                onPressed: () async {
                  final deleted = await _delete(photo);
                  if (deleted && viewer.mounted) Navigator.of(viewer).pop();
                },
              ),
            ],
          ),
          body: InteractiveViewer(
            maxScale: 5,
            child: Center(
              child: Semantics(
                label: t.mcpPhotoNumber(number),
                image: true,
                child: Image.file(photo),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final photos = _photos;
    return Scaffold(
      appBar: AppBar(title: Text(t.mcpTitle)),
      body: photos == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(t.mcpIntro, style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 8),
                NoticeBox(
                  kind: NoticeKind.calm,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Text(t.mcpPrivacy),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: () => _add(true),
                      icon: const Icon(Icons.photo_camera),
                      label: Text(t.mcpTakePhoto),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _add(false),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: Text(t.mcpFromGallery),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (photos.isEmpty) Text(t.mcpNone),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  children: [
                    for (var i = 0; i < photos.length; i++)
                      Semantics(
                        button: true,
                        label: t.mcpPhotoNumber(i + 1),
                        child: InkWell(
                          onTap: () => _view(photos[i], i + 1),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(
                              photos[i],
                              fit: BoxFit.cover,
                              cacheWidth: 400,
                              errorBuilder: (_, _, _) =>
                                  const Icon(Icons.broken_image_outlined),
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
}
