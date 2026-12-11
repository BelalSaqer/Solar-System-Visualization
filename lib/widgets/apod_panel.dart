import 'package:material_ui/material_ui.dart';

import '../models/apod_entry.dart';
import '../state/apod_controller.dart';
import '../theme/app_theme.dart';
import '../utils/external_link.dart';
import 'panel_parts.dart';

class ApodPanel extends StatefulWidget {
  final ApodController controller;

  /// Scrolls the panel. Passed in by a sheet that is dragged by its content.
  final ScrollController? scrollController;

  const ApodPanel({super.key, required this.controller, this.scrollController});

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
        ApodLoading() => const Center(child: CircularProgressIndicator(semanticsLabel: "Loading today's picture")),
        ApodFailed(:final message) => Center(
          child: SingleChildScrollView(
            controller: widget.scrollController,
            child: RetryMessage(icon: Icons.satellite_alt_outlined, message: message, onRetry: widget.controller.retry),
          ),
        ),
        ApodLoaded(:final entry) => _ApodContent(entry: entry, scrollController: widget.scrollController),
      },
    );
  }
}

class _ApodContent extends StatelessWidget {
  final ApodEntry entry;
  final ScrollController? scrollController;

  const _ApodContent({required this.entry, required this.scrollController});

  @override
  Widget build(BuildContext context) {
    final credit = entry.credit;
    final copyright = entry.copyright;
    const small = TextStyle(color: AppColors.mutedText, fontSize: 13);
    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
      children: [
        const PanelTitle('Astronomy Picture of the Day'),
        const SizedBox(height: 4),
        Text(readableDate(entry.date), style: small),
        const SizedBox(height: 16),
        if (entry.imageUrl != null)
          // A new entry must not show the old picture while its own loads.
          _Picture(key: ValueKey(entry.imageUrl), entry: entry)
        else if (!entry.isVideo)
          const _Notice(icon: Icons.image_not_supported_outlined, text: 'There is no picture to show here today.'),
        if (entry.isVideo) ...[
          const SizedBox(height: 12),
          const _Notice(icon: Icons.play_circle_outline, text: "Today's entry is a video: watch it on NASA's site."),
          const SizedBox(height: 12),
          _NasaButton(url: entry.pageUrl),
        ],
        const SizedBox(height: 16),
        Semantics(
          header: true,
          child: Text(
            entry.title,
            style: const TextStyle(color: AppColors.text, fontSize: 19, fontWeight: FontWeight.w600),
          ),
        ),
        if (credit != null) ...[const SizedBox(height: 4), Text('Credit: $credit', style: small)],
        if (copyright != null) ...[const SizedBox(height: 4), Text('Copyright: $copyright', style: small)],
        const SizedBox(height: 12),
        Text(entry.explanation, style: const TextStyle(color: AppColors.bodyText, fontSize: 15, height: 1.5)),
        if (!entry.isVideo) ...[const SizedBox(height: 20), _NasaButton(url: entry.pageUrl)],
      ],
    );
  }
}

/// Shows the small picture, the full one if that fails, and a note if both do.
class _Picture extends StatelessWidget {
  final ApodEntry entry;

  const _Picture({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final small = entry.smallImageUrl;
    final full = entry.imageUrl!;
    return small == null ? _image(context, full) : _image(context, small, fallback: full);
  }

  Widget _image(BuildContext context, String url, {String? fallback}) {
    return Image.network(
      url,
      fit: BoxFit.contain,
      // The full picture can be over 10,000 pixels wide. Decoding all of it could use up a phone's memory.
      cacheWidth: 1200,
      semanticLabel: entry.alt.isEmpty ? entry.title : entry.alt,
      // The same space while loading and after, so the text below doesn't jump.
      frameBuilder: (context, child, frame, _) => Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.6),
          child: AspectRatio(
            aspectRatio: 16 / 10,
            child: frame == null
                ? const Center(child: CircularProgressIndicator(semanticsLabel: 'Loading the picture'))
                : child,
          ),
        ),
      ),
      errorBuilder: (context, _, _) {
        if (fallback != null) return _image(context, fallback);
        return _Notice(
          icon: Icons.broken_image_outlined,
          text: ['The picture could not be loaded.', if (entry.alt.isNotEmpty) 'It shows: ${entry.alt}'].join('\n\n'),
        );
      },
    );
  }
}

class _Notice extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Notice({required this.icon, required this.text});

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

class _NasaButton extends StatelessWidget {
  final String url;

  const _NasaButton({required this.url});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: OutlinedButton.icon(
        onPressed: () => openExternalUrl(context, url),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.accent,
          side: const BorderSide(color: AppColors.accent),
          minimumSize: const Size(88, 48),
        ),
        icon: const Icon(Icons.open_in_new, size: 18),
        label: const Text("View on NASA's site"),
      ),
    );
  }
}

const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// For example "11 December 2026".
String readableDate(DateTime date) => '${date.day} ${_months[date.month - 1]} ${date.year}';
