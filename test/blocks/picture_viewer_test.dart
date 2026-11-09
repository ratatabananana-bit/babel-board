import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vale_helper/blocks/item_sheet.dart';
import 'package:vale_helper/blocks/picture_viewer.dart';

import '../helpers.dart';

/// The mini gallery with `opens: picture`: a tile goes straight to the full-screen viewer.
Future<void> pumpPictureGallery(WidgetTester tester) => pumpModules(
  tester,
  edit: (m) {
    final g = (m['tabs'] as List)[0]['block'] as Map;
    g['opens'] = 'picture';
    g.remove('filters');
    g.remove('sections');
  },
);

void main() {
  testWidgets('opens: picture shows the viewer on the tapped item; swipes page through the grid; ✕ closes',
      (tester) async {
    await pumpPictureGallery(tester);
    await tester.tap(find.bySemanticsLabel('Imp'));
    await tester.pumpAndSettle();
    expect(find.byType(PictureViewer), findsOneWidget);
    expect(find.byType(ItemSheet), findsNothing, reason: 'no sheet in between');
    expect(find.text('Imp  ·  1 of 4'), findsOneWidget);

    // The tab bar is a PageView too: fling the viewer's own.
    final pages = find.descendant(of: find.byType(PictureViewer), matching: find.byType(PageView));
    await tester.fling(pages, const Offset(-400, 0), 1200);
    await tester.pumpAndSettle();
    expect(find.textContaining('2 of 4'), findsOneWidget);

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(PictureViewer), findsNothing);
  });

  testWidgets('the sheet picture opens the same viewer, on that one item', (tester) async {
    await pumpModules(tester);
    await tester.tap(find.bySemanticsLabel('Imp'));
    await tester.pumpAndSettle();
    expect(find.byType(ItemSheet), findsOneWidget);
    await tester.tap(find.byIcon(Icons.open_in_full_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(PictureViewer), findsOneWidget);
    expect(find.byType(InteractiveViewer), findsOneWidget, reason: 'pinch to zoom');
    expect(find.textContaining(' of '), findsNothing, reason: 'a single picture has no page count');
  });
}
