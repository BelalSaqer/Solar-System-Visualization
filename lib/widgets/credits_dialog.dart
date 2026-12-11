import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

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
    title: const Text('About and credits'),
    scrollable: true,
    content: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Solar System Visualization, by Belal Saqer.'),
        SizedBox(height: 12),
        Text('Sizes, distances and speeds are not to scale: at true scale most planets would be too small to see.'),
        SizedBox(height: 12),
        Text(
          'Sun, planet, Moon and asteroid images: Solar System Scope, CC BY 4.0, resized. '
          'The surfaces of Pluto and the asteroids are invented.',
        ),
        SizedBox(height: 12),
        Text(
          'Picture of the day: NASA, and the people credited with each picture. '
          'The picture shown when NASA is unavailable: "Chasing the Moon\'s Shadow", NASA.',
        ),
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
        onPressed: () => showLicensePage(context: context, applicationName: 'Solar System Visualization'),
        child: const Text('All licences'),
      ),
      TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close')),
    ],
  ),
);
