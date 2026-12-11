import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';

import '../models/apod_entry.dart';
import '../state/apod_controller.dart';
import '../theme/app_theme.dart';
import '../utils/external_link.dart';
import 'panel_parts.dart';

/// NASA's image host doesn't send CORS headers, which blocks Flutter Web's
/// [Image.network] (it needs to fetch raw bytes, unlike a plain `<img>`
/// tag). Route through a CORS-friendly image proxy on web only — native
/// platforms hit the original URL directly since CORS is a browser-only
/// restriction.
String _displayImageUrl(String originalUrl) {
  if (!kIsWeb) return originalUrl;
  return Uri.https('images.weserv.nl', '/', {'url': originalUrl}).toString();
}

class ApodPanel extends StatefulWidget {
  final ApodController controller;

  const ApodPanel({super.key, required this.controller});

  @override
  State<ApodPanel> createState() => _ApodPanelState();
}

class _ApodPanelState extends State<ApodPanel> {
  @override
  void initState() {
    super.initState();
    widget.controller.open();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) => switch (widget.controller.state) {
        ApodLoading() => const Center(child: CircularProgressIndicator()),
        ApodFailed(:final message) => Center(
          child: SingleChildScrollView(
            child: RetryMessage(icon: Icons.satellite_alt_outlined, message: message, onRetry: widget.controller.retry),
          ),
        ),
        ApodLoaded(:final entry) => _ApodContent(entry: entry),
      },
    );
  }
}

class _ApodContent extends StatelessWidget {
  final ApodEntry entry;

  const _ApodContent({required this.entry});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
      children: [
        const Text(
          'Astronomy Picture of the Day',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primary),
        ),
        const SizedBox(height: 4),
        Text(entry.date, style: const TextStyle(color: AppColors.mutedText, fontSize: 13)),
        const SizedBox(height: 16),
        if (entry.mediaType == 'image' && entry.imageUrl.isNotEmpty)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: 16 / 10,
              child: Image.network(
                _displayImageUrl(entry.imageUrl),
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return const Center(child: CircularProgressIndicator(color: AppColors.primary));
                },
                errorBuilder: (context, error, stack) => Container(
                  color: AppColors.surface,
                  alignment: Alignment.center,
                  child: const Icon(Icons.broken_image_outlined, color: AppColors.mutedText),
                ),
              ),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
            child: const Text(
              "Today's entry is a video — view it on NASA's site below.",
              style: TextStyle(color: AppColors.mutedText),
            ),
          ),
        const SizedBox(height: 16),
        Text(
          entry.title,
          style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w600),
        ),
        if (entry.copyright != null) ...[
          const SizedBox(height: 4),
          Text('© ${entry.copyright}', style: const TextStyle(color: AppColors.mutedText, fontSize: 12)),
        ],
        const SizedBox(height: 12),
        Text(entry.explanation, style: const TextStyle(color: AppColors.bodyText, fontSize: 15, height: 1.5)),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () => openExternalUrl(context, entry.nasaUrl),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            side: const BorderSide(color: AppColors.primary),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          icon: const Icon(Icons.open_in_new, size: 18),
          label: const Text('View on NASA.gov'),
        ),
      ],
    );
  }
}
