import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The kinds of notice used across the app. Each has its own soft colour
/// and icon so people learn to recognise them at a glance.
enum NoticeKind {
  /// General "please note" information (peach).
  info,

  /// Draft / not yet reviewed by a doctor (stronger peach).
  draft,

  /// Gentle secondary information (lavender).
  calm,
}

/// One consistent rounded notice box with an icon, used on every screen.
/// The text keeps whatever style the screen gives it.
class NoticeBox extends StatelessWidget {
  final NoticeKind kind;
  final Widget child;
  final EdgeInsetsGeometry? margin;

  const NoticeBox({
    super.key,
    required this.kind,
    required this.child,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color iconColor, IconData icon) = switch (kind) {
      NoticeKind.info => (
        AppColors.noticeBg,
        AppColors.peachDeep,
        Icons.info_outline,
      ),
      NoticeKind.draft => (
        AppColors.draftBg,
        AppColors.peachDeep,
        Icons.edit_note,
      ),
      NoticeKind.calm => (
        AppColors.calmBg,
        AppColors.lavenderDeep,
        Icons.lightbulb_outline,
      ),
    };
    return Container(
      margin: margin,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(child: Icon(icon, color: iconColor, size: 20)),
          const SizedBox(width: 10),
          Expanded(
            child: DefaultTextStyle.merge(
              style: const TextStyle(color: AppColors.ink),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

/// Friendly empty state: a soft icon in a tinted circle above the text.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String text;

  const EmptyState({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 12),
      child: Column(
        children: [
          ExcludeSemantics(
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: const BoxDecoration(
                color: AppColors.sageSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 36, color: AppColors.sageDeep),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            text,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: AppColors.inkSoft),
          ),
        ],
      ),
    );
  }
}
