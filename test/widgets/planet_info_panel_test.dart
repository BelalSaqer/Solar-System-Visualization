import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solar_system_flutter/data/content_en.dart';
import 'package:solar_system_flutter/data/planets_data.dart';
import 'package:solar_system_flutter/widgets/planet_info_panel.dart';

import '../support/app.dart';

void main() {
  testWidgets('shows the facts of a rocky planet', (tester) async {
    useScreen(tester, const Size(390, 1200));
    await tester.pumpWidget(inApp(PlanetInfoPanel(planet: planets.first)));

    expect(find.text('Mercury'), findsOneWidget);
    expect(find.text('57.9 million km'), findsOneWidget);
    expect(find.text('88 Earth days'), findsOneWidget);
    expect(find.text('Surface temperature'), findsOneWidget);
    expect(find.text('4,879 km'), findsOneWidget);
    for (final fact in contentEn.planets['Mercury']!.funFacts) {
      expect(find.text(fact), findsOneWidget);
    }
  });

  testWidgets('does not give a giant a surface', (tester) async {
    await tester.pumpWidget(inApp(PlanetInfoPanel(planet: planets[4])));
    expect(find.text('Average temperature'), findsOneWidget);
    expect(find.text('Surface temperature'), findsNothing);
  });

  testWidgets('puts the facts under each other when the text is large', (tester) async {
    Future<double> topOf(String label, double textScale) async {
      useScreen(tester, phone, textScale: textScale);
      await tester.pumpWidget(inApp(PlanetInfoPanel(planet: planets.first)));
      return tester.getTopLeft(find.text(label)).dy;
    }

    expect(await topOf('Orbital period', 1), await topOf('Distance from Sun', 1));
    expect(await topOf('Orbital period', 2), greaterThan(await topOf('Distance from Sun', 2)));
  });
}
