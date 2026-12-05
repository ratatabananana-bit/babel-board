import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vale_helper/blocks/item_picture.dart';
import 'package:vale_helper/blocks/item_sheet.dart';
import 'package:vale_helper/module_format/validator.dart';
import 'package:vale_helper/modules/loaded_module.dart';
import 'package:vale_helper/modules/module_files.dart';
import 'package:vale_helper/modules/module_state.dart';

import '../helpers.dart';

/// The mini module with its manifest and its items edited in memory.
Map<String, Uint8List> miniWith({void Function(Map<String, dynamic>)? manifest, void Function(List items)? items}) {
  final files = withManifest(miniFiles(), manifest);
  if (items == null) return files;
  final j = jsonDecode(utf8.decode(files['data/items.json']!)) as Map<String, dynamic>;
  items(j['items'] as List);
  return {...files, 'data/items.json': Uint8List.fromList(utf8.encode(jsonEncode(j)))};
}

Future<void> pumpMini(
  WidgetTester tester, {
  void Function(Map<String, dynamic>)? manifest,
  void Function(List items)? items,
  String? tab,
}) => pumpModules(
  tester,
  tab: tab,
  load: () async => [await loadModule(MemoryModuleFiles(miniWith(manifest: manifest, items: items)))],
);

Map<String, dynamic> gallery(Map<String, dynamic> m) => (m['tabs'] as List)[0]['block'] as Map<String, dynamic>;

/// A third zone, "In game", that the gallery's tiles toggle (the Mindbug module's set picker).
void toggling(Map<String, dynamic> m) {
  (m['zones'] as List).add({'id': 'g', 'label': 'In game', 'icon': 'star', 'accent': 'mint'});
  gallery(m)
    ..['opens'] = 'toggle'
    ..['toggleZone'] = 'g'
    ..remove('filters')
    ..remove('sections');
}

Finder navBadge(String text) => find.descendant(of: find.byType(NavigationBar), matching: find.text(text));

void main() {
  testWidgets('opens: toggle: a tap puts the item in the zone and takes it out; long-press opens the sheet', (
    tester,
  ) async {
    await pumpMini(tester, manifest: toggling);
    final zones = scoped<ZoneState>(tester);

    await tester.tap(find.bySemanticsLabel('Imp'));
    await tester.pumpAndSettle();
    expect(zones.zoneOf('imp'), 'g');
    expect(find.byType(ItemSheet), findsNothing, reason: 'a toggling tile opens no sheet');

    await tester.tap(find.bySemanticsLabel(RegExp('^Imp')));
    await tester.pumpAndSettle();
    expect(zones.zoneOf('imp'), isNull);

    await tester.longPress(find.bySemanticsLabel('Imp'));
    await tester.pumpAndSettle();
    expect(find.byType(ItemSheet), findsOneWidget);
  });

  testWidgets('a board tab\'s zoneCount badge counts only its own lanes', (tester) async {
    await pumpMini(tester, manifest: toggling);
    final zones = scoped<ZoneState>(tester);
    zones.put('imp', 'g');
    await tester.pumpAndSettle();
    expect(navBadge('1'), findsNothing, reason: 'the ticked item is not on the board');

    zones.put('nessie', 'a');
    await tester.pumpAndSettle();
    expect(navBadge('1'), findsOneWidget);
  });

  testWidgets('sheet.stages: the switcher shows any stage; tracked, that stage takes its place', (tester) async {
    await pumpMini(
      tester,
      manifest: (m) =>
          ((m['collections'] as Map)['items'] as Map)['sheet']['stages'] = {'path': 'stages', 'label': 'Evolution'},
      items: (items) {
        for (final it in items.take(3)) {
          (it as Map)['stages'] = ['imp', 'nessie', 'undine'];
        }
      },
    );
    final zones = scoped<ZoneState>(tester);
    Finder onSheet(String t) => find.descendant(of: find.byType(ItemSheet), matching: find.text(t));

    // Untracked: jump straight to stage III to look at it, and back to stage I.
    await tester.tap(find.bySemanticsLabel('Imp'));
    await tester.pumpAndSettle();
    expect(find.byType(StageSwitcher), findsOneWidget);
    expect(find.text('EVOLUTION'), findsOneWidget);
    expect(find.text('III'), findsOneWidget, reason: 'Roman marks by position');
    await tester.tap(find.byKey(const Key('stage:undine')));
    await tester.pumpAndSettle();
    expect(onSheet('Undine'), findsWidgets);
    expect(zones.zoneOf('undine'), isNull, reason: 'looking is not tracking');
    await tester.tap(find.byKey(const Key('stage:imp')));
    await tester.pumpAndSettle();
    expect(onSheet('Imp'), findsWidgets);

    // Tracked: the picked stage takes Imp's place in its lane; stage I again puts Imp back.
    zones
      ..put('imp', 'a')
      ..put('ghost', 'a');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('stage:undine')));
    await tester.pumpAndSettle();
    expect(zones.idsIn('a'), ['undine', 'ghost'], reason: 'in the place Imp had, before the Ghost');
    await tester.tap(find.byKey(const Key('stage:imp')));
    await tester.pumpAndSettle();
    expect(zones.idsIn('a'), ['imp', 'ghost']);

    // Ghost is no stage of anything: no switcher.
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(RegExp('^Ghost')));
    await tester.pumpAndSettle();
    expect(find.byType(StageSwitcher), findsNothing);
  });

  testWidgets('sections.otherLabel: items with no value form the last section, under that label', (tester) async {
    await pumpMini(
      tester,
      manifest: (m) => gallery(m)
        ..['sections'] = {'path': 'cost', 'label': 'COST {value}', 'otherLabel': 'No cost', 'rail': true}
        ..remove('filters'),
      items: (items) => (items.first as Map).remove('cost'),
    );
    expect(find.text('No cost'), findsOneWidget);
    expect(find.text('COST'), findsNothing, reason: 'not the bare template');
    final noCost = tester.getTopLeft(find.text('No cost')).dy;
    final firstCost = tester.getTopLeft(find.textContaining('COST ').first).dy;
    expect(noCost, greaterThan(firstCost), reason: 'the no-value section comes last');
  });

  testWidgets('a one-step flow has no step bar; a card checklist row with no picture has no thumbnail', (tester) async {
    await pumpMini(
      tester,
      tab: 'Flow',
      manifest: (m) {
        final flow = (m['tabs'] as List)[2]['block'] as Map<String, dynamic>;
        flow['children'] = [
          {
            'type': 'step',
            'id': 'only',
            'title': 'The only step',
            'short': 'Only',
            'summary': 'Everything at once.',
            'cardChecklist': {'collection': 'items'},
          },
        ];
      },
      items: (items) => (items.first as Map).remove('image'),
    );
    expect(find.text('The only step'), findsOneWidget);
    expect(find.text('Only'), findsNothing, reason: 'no step bar for a single step');
    final impRow = find.ancestor(of: find.text('Imp'), matching: find.byType(Row)).first;
    expect(find.descendant(of: impRow, matching: find.byType(ItemPicture)), findsNothing);
    final nessieRow = find.ancestor(of: find.text('Nessie'), matching: find.byType(Row)).first;
    expect(find.descendant(of: nessieRow, matching: find.byType(ItemPicture)), findsOneWidget);
  });

  testWidgets('a text paragraph written ![caption](path) is a picture with its caption', (tester) async {
    await pumpMini(
      tester,
      tab: 'Text',
      manifest: (m) => ((m['tabs'] as List)[3]['block'] as Map)['paragraphs'] = [
        'Before.',
        '![The fire symbol.](images/fire.webp)',
        'After.',
      ],
    );
    expect(find.text('Before.'), findsOneWidget);
    expect(find.text('After.'), findsOneWidget);
    expect(find.textContaining('images/fire.webp'), findsNothing, reason: 'not shown as text');
    expect(find.bySemanticsLabel('The fire symbol.'), findsWidgets);
    expect(find.text('The fire symbol.'), findsOneWidget, reason: 'the caption under it');
  });

  test('validator: opens toggle needs a declared toggleZone', () {
    List<String> issuesOf(void Function(Map<String, dynamic>) edit) {
      final files = miniWith(manifest: edit);
      final manifest = jsonDecode(utf8.decode(files['module.json']!)) as Map<String, dynamic>;
      final items = (jsonDecode(utf8.decode(files['data/items.json']!)) as Map)['items'] as List;
      return [
        for (final i in validateModule(manifest, collections: {'items': items.cast<Map<String, dynamic>>()}))
          if (i.fatal) '${i.path}: ${i.message}',
      ];
    }

    expect(issuesOf((m) => gallery(m)['opens'] = 'toggle'), [contains('toggleZone')]);
    expect(
      issuesOf(
        (m) => gallery(m)
          ..['opens'] = 'toggle'
          ..['toggleZone'] = 'nowhere',
      ),
      [contains('Unknown zone "nowhere"')],
    );
    expect(issuesOf(toggling), isEmpty);
    expect(
      issuesOf((m) => ((m['tabs'] as List)[3]['block'] as Map)['paragraphs'] = ['![x](../escape.webp)']),
      [contains('paragraphs[0]')],
      reason: 'a picture paragraph is checked like any image ref',
    );
  });
}
