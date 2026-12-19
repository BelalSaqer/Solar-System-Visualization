import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/app_theme.dart';

/// The handle, the tabs and the close button at the top of the sheet. Dragging
/// anywhere on it drags the sheet.
class SheetHeader extends StatelessWidget {
  final TabController tabs;
  final List<String> labels;
  final GestureDragUpdateCallback onDragUpdate;
  final GestureDragEndCallback onDragEnd;

  const SheetHeader({
    super.key,
    required this.tabs,
    required this.labels,
    required this.onDragUpdate,
    required this.onDragEnd,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onVerticalDragUpdate: onDragUpdate,
      onVerticalDragEnd: onDragEnd,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(top: 8),
            decoration: BoxDecoration(color: Colors.white38, borderRadius: BorderRadius.circular(2)),
          ),
          Row(
            children: [
              const SizedBox(width: 8),
              Expanded(child: _buildTabs(ownFontOf(context))),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                tooltip: context.l10n.close,
                icon: const Icon(Icons.close, color: AppColors.bodyText),
              ),
            ],
          ),
          const Divider(height: 1, color: Colors.white12),
        ],
      ),
    );
  }

  Widget _buildTabs(String? font) {
    return TabBar(
      controller: tabs,
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      dividerHeight: 0,
      indicatorColor: AppColors.accent,
      labelColor: AppColors.text,
      unselectedLabelColor: AppColors.bodyText,
      labelStyle: TextStyle(fontFamily: font, fontSize: 14, fontWeight: FontWeight.w600),
      unselectedLabelStyle: TextStyle(fontFamily: font, fontSize: 14),
      // Narrow enough for all five tabs to fit on a phone.
      labelPadding: const EdgeInsets.symmetric(horizontal: 9),
      overlayColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.focused) ? AppColors.accent.withValues(alpha: 0.3) : null,
      ),
      tabs: [
        for (final label in labels)
          Tab(
            height: 48,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 30),
              child: Text(label, textAlign: TextAlign.center),
            ),
          ),
      ],
    );
  }
}
