import 'package:material_ui/material_ui.dart';

import 'app_localizations.dart';
import 'app_localizations_ar.dart';

export '../data/content_ar.dart';

// Everything that only Arabic needs. l10n.dart loads this file when Arabic is
// shown, so import it nowhere else: on the web, that would put it in the part
// that everyone downloads.

final AppLocalizations texts = AppLocalizationsAr();

/// Flutter's own texts, such as the names of its buttons, in all its languages.
const List<LocalizationsDelegate<Object?>> flutterDelegates = GlobalMaterialLocalizations.delegates;
