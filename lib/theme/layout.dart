import 'package:material_ui/material_ui.dart';

/// Too low to stack things, like a phone held sideways.
bool isShortScreen(Size screen) => screen.height < 500;

/// Whether the timeline gets its own place beside the solar system.
bool hasSidebar(Size screen) => screen.width > 900 && !isShortScreen(screen);
