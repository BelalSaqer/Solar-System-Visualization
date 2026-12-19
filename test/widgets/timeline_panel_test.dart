import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solar_system_flutter/data/content_en.dart';
import 'package:solar_system_flutter/data/timeline_data.dart';
import 'package:solar_system_flutter/models/historical_event.dart';
import 'package:solar_system_flutter/widgets/timeline_panel.dart';
import 'package:solar_system_flutter/widgets/timeline_sidebar.dart';

import '../support/app.dart';

void main() {
  testWidgets('lists every event and reports the one that is tapped', (tester) async {
    useScreen(tester, const Size(390, 3000));
    final selected = <HistoricalEvent>[];
    await tester.pumpWidget(inApp(TimelinePanel(onEventSelect: selected.add)));

    for (final event in historicalEvents) {
      await tester.tap(find.text(contentEn.events[event.id]!.title));
    }
    expect(selected, historicalEvents);
  });

  testWidgets('a line joins each event to the next, but not the last one', (tester) async {
    useScreen(tester, const Size(390, 3000));
    await tester.pumpWidget(inApp(TimelinePanel(onEventSelect: (_) {})));

    final lines = find.byKey(const Key('timeline-line'));
    expect(lines, findsNWidgets(historicalEvents.length - 1));
    for (final line in lines.evaluate()) {
      expect(line.size!.height, greaterThan(40));
    }
  });

  testWidgets('the sidebar names the selected event', (tester) async {
    useScreen(tester, desktop);
    final event = historicalEvents[7];
    await tester.pumpWidget(inApp(TimelineSidebar(selectedEvent: null, onEventSelect: (_) {})));
    expect(find.text('Selected Event:'), findsNothing);

    await tester.pumpWidget(inApp(TimelineSidebar(selectedEvent: event, onEventSelect: (_) {})));
    expect(find.text('Moon Landing (1969)'), findsOneWidget);
  });
}
