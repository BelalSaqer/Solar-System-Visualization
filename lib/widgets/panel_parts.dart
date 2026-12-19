import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/app_theme.dart';

/// The heading at the top of a panel.
class PanelTitle extends StatelessWidget {
  final String text;

  const PanelTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        text,
        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.accent),
      ),
    );
  }
}

/// The heading of a part of a panel.
class SectionTitle extends StatelessWidget {
  final String text;

  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        text,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.text),
      ),
    );
  }
}

/// Shown when something failed to load: what happened, and a way to try again.
class RetryMessage extends StatelessWidget {
  final IconData icon;
  final String message;
  final VoidCallback onRetry;

  const RetryMessage({super.key, required this.icon, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.mutedText, size: 40),
          const SizedBox(height: 16),
          Semantics(
            liveRegion: true,
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.bodyText),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: onRetry,
            style: OutlinedButton.styleFrom(minimumSize: const Size(88, 48)),
            child: Text(context.l10n.retry),
          ),
        ],
      ),
    );
  }
}

/// A short message in a frame, with an icon.
class PanelNotice extends StatelessWidget {
  final IconData icon;
  final String text;

  const PanelNotice({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border.all(color: Colors.white24),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Icon(icon, color: AppColors.accent),
          Expanded(
            child: Text(text, style: const TextStyle(color: AppColors.bodyText, height: 1.4)),
          ),
        ],
      ),
    );
  }
}
