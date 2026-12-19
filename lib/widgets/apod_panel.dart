import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../models/apod_entry.dart';
import '../state/apod_controller.dart';
import '../theme/app_theme.dart';
import '../utils/external_link.dart';
import '../utils/text_direction.dart';
import 'apod_picture.dart';
import 'apod_translate_button.dart';
import 'panel_parts.dart';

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
        ApodLoading() => Center(child: CircularProgressIndicator(semanticsLabel: context.l10n.apodLoading)),
        ApodFailed(:final message) => Center(
          child: SingleChildScrollView(
            child: RetryMessage(
              icon: Icons.satellite_alt_outlined,
              message: context.l10n.messageText(message),
              onRetry: widget.controller.retry,
            ),
          ),
        ),
        ApodLoaded(:final entry) => _ApodContent(
          // A new entry starts at its top.
          key: ValueKey(entry.date),
          entry: entry,
          controller: widget.controller,
        ),
        ApodSaved(:final entry, :final retrying) => _ApodContent(
          entry: entry,
          controller: widget.controller,
          notice: _SavedNotice(retrying: retrying, onRetry: widget.controller.retry),
        ),
      },
    );
  }
}

class _ApodContent extends StatefulWidget {
  final ApodEntry entry;
  final ApodController controller;

  /// For the saved entry: that it is not today's.
  final Widget? notice;

  const _ApodContent({super.key, required this.entry, required this.controller, this.notice});

  @override
  State<_ApodContent> createState() => _ApodContentState();
}

class _ApodContentState extends State<_ApodContent> {
  /// Where NASA's text or its translation starts.
  final _textStart = GlobalKey();

  late bool _translated;

  @override
  void initState() {
    super.initState();
    _translated = widget.controller.translation != null;
  }

  /// The button is below the text, so after it switches the text, the beginning may be out of sight.
  void _showTextStart() {
    final start = _textStart.currentContext;
    if (!mounted || start == null) return;
    unawaited(
      Scrollable.ensureVisible(
        start,
        duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      ),
    );
  }

  @override
  void didUpdateWidget(_ApodContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    final translated = widget.controller.translation != null;
    if (translated == _translated) return;
    _translated = translated;
    WidgetsBinding.instance.addPostFrameCallback((_) => _showTextStart());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final _ApodContent(:entry, :controller, :notice) = widget;
    // The saved entry has been translated, NASA's own ones are in English.
    final translated = notice == null ? null : l10n.content.savedPicture;
    final isForeign = translated == null && l10n.localeName != 'en';
    final translation = isForeign ? controller.translation : null;
    Widget nasaText(Widget child) => isForeign && translation == null ? _InEnglish(child: child) : child;
    final title = translated?.title ?? entry.title;
    final credit = entry.credit;
    final copyright = entry.copyright;
    const small = TextStyle(color: AppColors.mutedText, fontSize: 13);
    // Not a ListView: that forgets the beginning of the text when it is far above.
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PanelTitle(l10n.apodTitle),
          if (notice case final notice?) ...[const SizedBox(height: 12), notice, const SizedBox(height: 12)],
          const SizedBox(height: 4),
          Text(l10n.longDate(entry.date), style: small),
          const SizedBox(height: 16),
          if (entry.imageUrl != null || entry.imageAsset != null)
            // A new entry must not show the old picture while its own loads.
            ApodPicture(
              key: ValueKey(entry.imageAsset ?? entry.imageUrl),
              entry: entry,
              title: title,
              alt: translated?.alt ?? entry.alt,
              isForeign: isForeign,
            )
          else if (!entry.isVideo)
            PanelNotice(icon: Icons.image_not_supported_outlined, text: l10n.apodNoPicture),
          if (entry.isVideo) ...[
            const SizedBox(height: 12),
            PanelNotice(icon: Icons.play_circle_outline, text: l10n.apodVideo),
            const SizedBox(height: 12),
            _NasaButton(url: entry.pageUrl),
          ],
          const SizedBox(height: 16),
          if (isForeign) ...[
            Semantics(
              key: _textStart,
              // The button below changes it.
              liveRegion: translation != null,
              child: Text(translation == null ? l10n.apodEnglishNote : l10n.apodTranslationNote, style: small),
            ),
            const SizedBox(height: 12),
          ],
          nasaText(
            Semantics(
              header: true,
              child: Text(
                translation == null ? title : isolateLatin(translation.title),
                style: const TextStyle(color: AppColors.text, fontSize: 19, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          if (credit != null) ...[const SizedBox(height: 4), Text(l10n.apodCredit(credit), style: small)],
          if (copyright != null) ...[const SizedBox(height: 4), Text(l10n.apodCopyright(copyright), style: small)],
          const SizedBox(height: 12),
          nasaText(
            Text(
              translation == null
                  ? translated?.explanation ?? entry.explanation
                  : isolateLatin(translation.explanation),
              style: const TextStyle(color: AppColors.bodyText, fontSize: 15, height: 1.5),
            ),
          ),
          if (isForeign) ...[const SizedBox(height: 20), ApodTranslateButton(controller: controller)],
          if (!entry.isVideo) ...[SizedBox(height: isForeign ? 12 : 20), _NasaButton(url: entry.pageUrl)],
        ],
      ),
    );
  }
}

/// English text in an app in another language: from left to right, and marked so
/// that a screen reader doesn't read it with the voice of the app's language.
class _InEnglish extends StatelessWidget {
  final Widget child;

  const _InEnglish({required this.child});

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    localeForSubtree: const Locale('en'),
    child: Directionality(textDirection: TextDirection.ltr, child: child),
  );
}

/// Says that this is not today's entry, and offers to ask NASA again.
class _SavedNotice extends StatelessWidget {
  final bool retrying;
  final VoidCallback onRetry;

  const _SavedNotice({required this.retrying, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Semantics(
          liveRegion: true,
          child: PanelNotice(icon: Icons.satellite_alt_outlined, text: context.l10n.apodSavedNotice),
        ),
        OutlinedButton(
          onPressed: retrying ? null : onRetry,
          style: OutlinedButton.styleFrom(minimumSize: const Size(88, 48)),
          child: Text(retrying ? context.l10n.tryingAgain : context.l10n.retry),
        ),
      ],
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
        label: Text(context.l10n.viewOnNasa),
      ),
    );
  }
}
