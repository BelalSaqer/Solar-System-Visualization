import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../models/planet.dart';
import '../theme/app_theme.dart';
import '../utils/external_link.dart';
import '../utils/number_format.dart';
import 'panel_parts.dart';

const _bodyStyle = TextStyle(color: AppColors.bodyText, fontSize: 16, height: 1.5);

class PlanetInfoPanel extends StatelessWidget {
  final Planet planet;

  const PlanetInfoPanel({super.key, required this.planet});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = l10n.content.planets[planet.name]!;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        PanelTitle(text.name),
        const SizedBox(height: 16),
        SectionTitle(l10n.quickFacts),
        const SizedBox(height: 12),
        _FactGrid([
          (l10n.distanceFromSun, _distance(l10n)),
          (l10n.orbitalPeriod, l10n.earthDays(planet.orbitalPeriod, formatNumber(planet.orbitalPeriod))),
          (
            planet.hasSurface ? l10n.surfaceTemperature : l10n.averageTemperature,
            l10n.degreesCelsius('${planet.averageTemp}'),
          ),
          (l10n.diameter, l10n.kilometers(formatNumber(planet.diameter))),
        ]),
        const Divider(height: 40, color: Colors.white24),
        SectionTitle(l10n.planetDescription),
        const SizedBox(height: 12),
        Text(text.description, style: _bodyStyle),
        const Divider(height: 40, color: Colors.white24),
        SectionTitle(l10n.funFacts),
        const SizedBox(height: 12),
        for (final fact in text.funFacts)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ExcludeSemantics(child: Text('•  ', style: _bodyStyle)),
                Expanded(child: Text(fact, style: _bodyStyle)),
              ],
            ),
          ),
        const SizedBox(height: 16),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton.icon(
            onPressed: () => openExternalUrl(context, text.wikipediaUrl),
            icon: const Icon(Icons.open_in_new, size: 18),
            label: Text(l10n.learnMoreOnWikipedia),
          ),
        ),
      ],
    );
  }

  /// In millions or billions of kilometers: 57.9 million, 1.4 billion.
  String _distance(AppLocalizations l10n) {
    final km = planet.distanceFromSunKm;
    return km >= 1000000000
        ? l10n.billionKilometers(formatNumber(km / 1000000000))
        : l10n.millionKilometers(formatNumber(km / 1000000));
  }
}

/// Two facts beside each other, or one when there is no room for two, for
/// example because the text is enlarged.
class _FactGrid extends StatelessWidget {
  final List<(String, String)> facts;

  const _FactGrid(this.facts);

  static const double _gap = 12;

  @override
  Widget build(BuildContext context) {
    final neededWidth = MediaQuery.textScalerOf(context).scale(150);
    return LayoutBuilder(
      builder: (context, constraints) {
        final halfWidth = (constraints.maxWidth - _gap) / 2;
        return Wrap(
          spacing: _gap,
          runSpacing: 16,
          children: [
            for (final (label, value) in facts)
              SizedBox(
                width: halfWidth >= neededWidth ? halfWidth : constraints.maxWidth,
                child: MergeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Text(label, style: const TextStyle(color: AppColors.mutedText, fontSize: 14)),
                      Text(value, style: const TextStyle(color: AppColors.text, fontSize: 16)),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
