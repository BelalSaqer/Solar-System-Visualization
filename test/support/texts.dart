import 'package:material_ui/material_ui.dart';
import 'package:solar_system_flutter/l10n/l10n.dart';
import 'package:solar_system_flutter/models/app_message.dart';

final en = textsIn(const Locale('en'));

/// flutter_test_config.dart has loaded it.
final ar = textsIn(const Locale('ar'));

/// A message that says [text] in every language.
AppMessage saying(String text) => AppMessage(MessageCode.fromWorker, value: text);
