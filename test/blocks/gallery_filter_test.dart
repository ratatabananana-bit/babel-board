import 'package:flutter_test/flutter_test.dart';
import 'package:vale_helper/modules/module_state.dart';

import '../helpers.dart';

/// The mini gallery with a fixed `filter` that keeps the items tracked in Lane A, and an
/// `emptyText` for the time nothing is tracked yet.
Future<void> pumpFiltered(WidgetTester tester) => pumpModules(
  tester,
  edit: (m) {
    final g = (m['tabs'] as List)[0]['block'] as Map;
    g['filter'] = {'zone': 'a'};
    g['emptyText'] = 'Track something in Lane A first.';
    g.remove('filters');
    g.remove('sections');
  },
);

void main() {
  testWidgets('a fixed filter follows the zones; emptyText shows while nothing passes', (tester) async {
    await pumpFiltered(tester);
    expect(find.text('Track something in Lane A first.'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^Imp')), findsNothing);

    scoped<ZoneState>(tester).put('imp', 'a');
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp('^Imp')), findsOneWidget, reason: 'Imp is now in Lane A');
    expect(find.bySemanticsLabel('Nessie'), findsNothing, reason: 'Nessie is untracked');
    expect(find.text('Track something in Lane A first.'), findsNothing);

    scoped<ZoneState>(tester).put('imp', 'b');
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp('^Imp')), findsNothing, reason: 'moved to Lane B, out of the filter');
    expect(find.text('Track something in Lane A first.'), findsOneWidget);
  });
}
