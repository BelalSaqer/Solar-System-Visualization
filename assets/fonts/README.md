# The Arabic font

IBM Plex Sans Arabic in three weights, from Google Fonts, under the SIL Open Font License ([OFL.txt](OFL.txt)).

The files are plain assets and not in the `fonts` section of `pubspec.yaml`: the web app downloads every font listed
there at each start, in every language. `lib/theme/arabic_font.dart` loads these only for Arabic.
