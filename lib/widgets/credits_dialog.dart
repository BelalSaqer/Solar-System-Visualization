import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/app_theme.dart';
import '../utils/external_link.dart';

/// The textures' licence, for the licence page that Flutter builds.
void registerTextureLicence() {
  LicenseRegistry.addLicense(() async* {
    yield const LicenseEntryWithLineBreaks(
      ['Solar System Scope textures'],
      'Images of the Sun, planets, Moon, rings and asteroids by Solar System Scope '
      '(https://www.solarsystemscope.com/textures/), used under the Creative Commons '
      'Attribution 4.0 International licence (https://creativecommons.org/licenses/by/4.0/).',
    );
  });
}

Future<void> showCredits(BuildContext context) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    backgroundColor: AppColors.surface,
    title: Text(context.l10n.aboutAndCredits),
    scrollable: true,
    content: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.l10n.creditsAuthor),
        const SizedBox(height: 12),
        Text(context.l10n.creditsScale),
        const SizedBox(height: 12),
        Text(context.l10n.creditsTextures),
        const SizedBox(height: 12),
        Text(context.l10n.creditsNasa),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => openExternalUrl(context, 'https://www.solarsystemscope.com/textures/'),
        child: const Text('Solar System Scope'),
      ),
      TextButton(
        onPressed: () => openExternalUrl(context, 'https://creativecommons.org/licenses/by/4.0/'),
        child: const Text('CC BY 4.0'),
      ),
      TextButton(
        onPressed: () => showLicensePage(context: context, applicationName: context.l10n.appName),
        child: Text(context.l10n.allLicences),
      ),
      TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(context.l10n.close)),
    ],
  ),
);
