/// One Astronomy Picture of the Day.
class ApodEntry {
  final String title;

  /// The day NASA published it for, without a time.
  final DateTime date;

  /// Plain text, with a blank line between paragraphs.
  final String explanation;

  /// The picture in full size, often several megabytes. For a video, a still from it.
  /// Null when NASA has no picture for this entry.
  final String? imageUrl;

  /// A picture that comes with the app, used instead of [imageUrl].
  final String? imageAsset;

  /// Describes the picture for people who can't see it. Empty when NASA gives no description.
  final String alt;

  final String? credit;

  /// Only set when NASA names someone else than in [credit].
  final String? copyright;

  final bool isVideo;

  /// The entry's page on NASA's site.
  final String pageUrl;

  const ApodEntry({
    required this.title,
    required this.date,
    required this.explanation,
    required this.pageUrl,
    this.imageUrl,
    this.imageAsset,
    this.alt = '',
    this.credit,
    this.copyright,
    this.isVideo = false,
  });

  /// Reads an entry of NASA's `apod-basic` list. Throws a [FormatException] if
  /// a part the app can't do without is missing.
  factory ApodEntry.fromJson(Map<String, Object?> json, {String? imageAsset}) {
    final date = DateTime.tryParse(_text(json, 'date'));
    final title = plainTextFromHtml(_text(json, 'title'));
    final explanation = cleanExplanation(_text(json, 'explanation'));
    final pageUrl = _httpsUrl(json, 'permalink') ?? _httpsUrl(json, 'url');
    if (date == null || title.isEmpty || explanation.isEmpty || pageUrl == null) {
      throw const FormatException('The entry has no date, title, explanation or page');
    }

    final credit = _creditLine(json, 'credit');
    final copyright = _creditLine(json, 'copyright');
    final imageUrl = _httpsUrl(json, 'hdurl');
    return ApodEntry(
      title: title,
      date: DateTime(date.year, date.month, date.day),
      explanation: explanation,
      pageUrl: pageUrl,
      imageUrl: imageUrl == null || imageUrl.endsWith(_placeholderImage) ? null : imageUrl,
      imageAsset: imageAsset,
      alt: _altText(json),
      credit: credit,
      copyright: copyright == credit ? null : copyright,
      isVideo: json['media_type'] == 'video',
    );
  }

  /// NASA's logo, which some older entries have in place of a picture.
  static const _placeholderImage = '/news-thumbnail.png';

  /// The picture scaled to 1200 pixels wide by NASA's image service, or null if
  /// [imageUrl] is not a file that service knows. Usually less than 500 KB.
  String? get smallImageUrl {
    const original = 'https://assets.science.nasa.gov/content/dam/';
    const scaled = 'https://assets.science.nasa.gov/dynamicimage/assets/';
    final url = imageUrl;
    if (url == null || !url.startsWith(original)) return null;
    return '$scaled${url.substring(original.length)}?w=1200';
  }

  static String _text(Map<String, Object?> json, String key) => switch (json[key]) {
    final String text => text.trim(),
    _ => '',
  };

  /// Many entries only say "See Explanation. Clicking on the picture will download...",
  /// which describes nothing.
  static String _altText(Map<String, Object?> json) {
    final alt = plainTextFromHtml(_text(json, 'alt'));
    return alt.startsWith('See Explanation') ? '' : alt;
  }

  static String? _httpsUrl(Map<String, Object?> json, String key) {
    final uri = Uri.tryParse(_text(json, key));
    return uri != null && uri.isScheme('https') && uri.host.isNotEmpty ? uri.toString() : null;
  }

  static String? _creditLine(Map<String, Object?> json, String key) {
    // Some entries start with the label that the app adds itself.
    final text = plainTextFromHtml(_text(json, key)).replaceFirst(RegExp(r'^Credit:\s*'), '');
    return text.isEmpty ? null : text;
  }
}

/// The text of NASA's explanation without its "Explanation:" label and without
/// the lines that announce tomorrow's picture or the move of the site.
String cleanExplanation(String html) {
  return plainTextFromHtml(html)
      .replaceFirst(RegExp(r'^Explanation:\s*'), '')
      .replaceAll(RegExp(r"^Tomorrow(['’]s \w+)?\s*:.*$", multiLine: true), '')
      .replaceAll(RegExp(r"^APOD['’]s main NASA site\b.*$", multiLine: true), '')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();
}

/// Removes the tags from [html] and decodes its entities. Line breaks and
/// paragraphs are kept, with at most one blank line in a row.
String plainTextFromHtml(String html) {
  final withoutTags = html
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAll(RegExp(r'<br\b[^>]*>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'</?(p|div|ul|ol)\b[^>]*>', caseSensitive: false), '\n\n')
      .replaceAll(RegExp(r'</li>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'</?[a-z][^>]*>|<!--.*?-->', caseSensitive: false), '');
  // Decoded last, so an escaped "&lt;b&gt;" stays text instead of becoming a tag.
  return _decodeEntities(withoutTags)
      .replaceAll(RegExp(' {2,}'), ' ')
      .replaceAll(RegExp(r' ?\n ?'), '\n')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();
}

/// The named entities that appear in running text. NASA sends other characters as they are.
const _namedEntities = {
  'amp': '&',
  'lt': '<',
  'gt': '>',
  'quot': '"',
  'apos': "'",
  'nbsp': ' ',
  'lsquo': '‘',
  'rsquo': '’',
  'ldquo': '“',
  'rdquo': '”',
  'ndash': '–',
  'mdash': '—',
  'hellip': '…',
  'deg': '°',
  'times': '×',
  'copy': '©',
};

/// Leaves anything it doesn't know unchanged.
String _decodeEntities(String text) {
  return text.replaceAllMapped(RegExp(r'&(?:#x([0-9a-f]{1,6})|#([0-9]{1,7})|([a-z]+));', caseSensitive: false), (
    match,
  ) {
    final name = match[3];
    if (name != null) return _namedEntities[name] ?? match[0]!;

    final hex = match[1];
    final code = hex != null ? int.parse(hex, radix: 16) : int.parse(match[2]!);
    if (code == 0xA0) return ' ';
    final isCharacter = code >= 0x20 && code <= 0x10FFFF && (code < 0xD800 || code > 0xDFFF);
    return isCharacter ? String.fromCharCode(code) : match[0]!;
  });
}
