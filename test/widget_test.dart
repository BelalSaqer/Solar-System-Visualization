import 'package:flutter_test/flutter_test.dart';
import 'package:solar_system_flutter/main.dart';
import 'package:solar_system_flutter/services/service_exception.dart';

import 'support/fakes.dart';

void main() {
  testWidgets('the home screen shows its controls', (tester) async {
    await tester.pumpWidget(
      SolarSystemApp(
        apodService: FakeApodService(() => throw const ServiceException('offline')),
        chatService: FakeChatService(),
        preferences: FakePreferences(),
      ),
    );
    await tester.pump();

    expect(find.text('Pause'), findsOneWidget);
    expect(find.text('Planet Info'), findsOneWidget);
    expect(find.text('Timeline'), findsOneWidget);
    expect(find.text('Quiz'), findsOneWidget);
  });

  testWidgets('the credits name the textures and their licence', (tester) async {
    await tester.pumpWidget(
      SolarSystemApp(
        apodService: FakeApodService(() => throw const ServiceException('offline')),
        chatService: FakeChatService(),
        preferences: FakePreferences(),
      ),
    );
    await tester.tap(find.byTooltip('About and credits'));
    await tester.pump(const Duration(seconds: 1));

    expect(find.textContaining('Solar System Scope, CC BY 4.0'), findsOneWidget);
  });
}
