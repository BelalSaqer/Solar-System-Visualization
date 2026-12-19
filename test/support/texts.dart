import 'package:material_ui/material_ui.dart';
import 'package:solar_system_flutter/l10n/l10n.dart';
import 'package:solar_system_flutter/models/app_message.dart';

final en = lookupAppLocalizations(const Locale('en'));
final ar = lookupAppLocalizations(const Locale('ar'));

/// A message that says [text] in every language.
AppMessage saying(String text) => AppMessage(MessageCode.fromWorker, value: text);
