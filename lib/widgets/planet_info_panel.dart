import 'package:material_ui/material_ui.dart';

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
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        PanelTitle(planet.name),
        const SizedBox(height: 16),
        const SectionTitle('Quick Facts'),
        const SizedBox(height: 12),
        _FactGrid([
          ('Distance from Sun', '${planet.distanceFromSunKm} km'),
          ('Orbital period', '${formatNumber(planet.orbitalPeriod)} Earth days'),
          (planet.hasSurface ? 'Surface temperature' : 'Average temperature', '${planet.averageTemp}°C'),
          ('Diameter', '${formatNumber(planet.diameter)} km'),
        ]),
        const Divider(height: 40, color: Colors.white24),
        const SectionTitle('Description'),
        const SizedBox(height: 12),
        Text(planet.description, style: _bodyStyle),
        const Divider(height: 40, color: Colors.white24),
        const SectionTitle('Fun Facts'),
        const SizedBox(height: 12),
        for (final fact in planet.funFacts)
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
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: () => openExternalUrl(context, planet.wikipediaUrl),
            icon: const Icon(Icons.open_in_new, size: 18),
            label: const Text('Learn More on Wikipedia'),
          ),
        ),
      ],
    );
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
