import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../models/apod_entry.dart';
import 'panel_parts.dart';

/// Shows the small picture, the full one if that fails, and a note if both do.
class ApodPicture extends StatelessWidget {
  final ApodEntry entry;
  final String title;
  final String alt;

  /// Whether [title] and [alt] are in English in an app that is not.
  final bool isForeign;

  const ApodPicture({super.key, required this.entry, required this.title, required this.alt, required this.isForeign});

  @override
  Widget build(BuildContext context) {
    if (entry.imageAsset case final asset?) return _image(context, AssetImage(asset));

    // The full picture can be over 10,000 pixels wide. Decoding all of it could use up a phone's memory.
    ImageProvider<Object> from(String url) => ResizeImage(NetworkImage(url), width: 1200);
    final small = entry.smallImageUrl;
    final full = from(entry.imageUrl!);
    return small == null ? _image(context, full) : _image(context, from(small), fallback: full);
  }

  Widget _image(BuildContext context, ImageProvider<Object> image, {ImageProvider<Object>? fallback}) {
    return Image(
      image: image,
      fit: BoxFit.contain,
      // The description is below: the image itself can't say what language it is in.
      excludeFromSemantics: true,
      // The same space while loading and after, so the text below doesn't jump.
      frameBuilder: (context, child, frame, _) => Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.6),
          child: AspectRatio(
            aspectRatio: 16 / 10,
            child: frame == null
                ? Center(child: CircularProgressIndicator(semanticsLabel: context.l10n.apodPictureLoading))
                : Semantics(
                    container: true,
                    image: true,
                    label: alt.isEmpty ? title : alt,
                    textDirection: isForeign ? TextDirection.ltr : null,
                    localeForSubtree: isForeign ? const Locale('en') : null,
                    child: child,
                  ),
          ),
        ),
      ),
      errorBuilder: (context, _, _) {
        if (fallback != null) return _image(context, fallback);
        return PanelNotice(
          icon: Icons.broken_image_outlined,
          text: [context.l10n.apodPictureFailed, if (alt.isNotEmpty) context.l10n.apodItShows(alt)].join('\n\n'),
        );
      },
    );
  }
}
