import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vale_helper/blocks/item_picture.dart';
import 'package:vale_helper/blocks/item_sheet.dart';
import 'package:vale_helper/blocks/symbol_text.dart';

import '../helpers.dart';

/// Every piece of plain text in the RichText that holds [needle].
String plainOf(WidgetTester tester, Finder f) => tester.widget<RichText>(f).text.toPlainText();

void main() {
  testWidgets(':symbol: in item text becomes the symbol picture, sized to the line and centred', (tester) async {
    await pumpModules(tester);
    await tester.tap(find.bySemanticsLabel('Imp'));
    await tester.pumpAndSettle();
    final effect = find.byWidgetPredicate((w) => w is SymbolText && w.text.contains(':stone_red:'));
    // The marker itself is never shown; unknown names stay as written.
    expect(find.textContaining(':stone_red:', findRichText: true), findsNothing);
    expect(find.textContaining(':unknown:', findRichText: true), findsOneWidget);
    final icon = find.descendant(of: effect, matching: find.byType(SymbolImage));
    expect(icon, findsOneWidget);
    expect(tester.widget<SymbolImage>(icon).name, 'stone_red');
    // As tall as one line of the text around it (the wiki's look): font size x line height.
    final style = tester.widget<SymbolText>(effect).style!;
    expect(tester.widget<SymbolImage>(icon).size, closeTo(style.fontSize! * (style.height ?? 1.2), 0.5));
    final span =
        tester.widget<RichText>(find.descendant(of: effect, matching: find.byType(RichText)).first).text as TextSpan;
    final widgetSpans = <WidgetSpan>[];
    span.visitChildren((s) {
      if (s is WidgetSpan) widgetSpans.add(s);
      return true;
    });
    expect(widgetSpans.single.alignment, PlaceholderAlignment.middle);
  });

  testWidgets('board mini cards and flow checklists show the icons too', (tester) async {
    await pumpModules(tester, tab: 'Board', prefs: {'app.lastGame': 'mini', 'mod.mini.zones': '{"imp":"a"}'});
    expect(find.descendant(of: find.byType(SymbolText), matching: find.byType(SymbolImage)), findsWidgets);
    expect(find.textContaining(':stone_red:', findRichText: true), findsNothing);
  });

  test('adjacent markers become adjacent icons', () {
    expect(parseSymbols('Earn :stone_red::stone_red:.', {'stone_red'}), ['Earn ', #stone_red, #stone_red, '.']);
  });

  testWidgets('icons side by side keep a small gap, like the printed card', (tester) async {
    await pumpModules(
      tester,
      edit: (m) {
        final items = m['collections']['items'] as Map;
        items['sheet']['secondary'] = 'Pay :stone_red::stone_red:';
      },
    );
    await tester.tap(find.bySemanticsLabel('Imp'));
    await tester.pumpAndSettle();
    final line = find.byWidgetPredicate((w) => w is SymbolText && w.text == 'Pay :stone_red::stone_red:');
    expect(line, findsOneWidget, reason: 'the secondary line shows icons too');
    final icons = find.descendant(of: line, matching: find.byType(SymbolImage));
    expect(icons, findsNWidgets(2));
    final a = tester.getRect(icons.first), b = tester.getRect(icons.last);
    final gap = b.left - a.right;
    expect(gap, inInclusiveRange(1.5, 4), reason: 'a hairline gap, not touching and not a full space');
  });

  test('parseSymbols splits text and known symbol names', () {
    final parts = parseSymbols('Value of your :stone_blue: counts as :stone_purple:.', {'stone_blue', 'stone_purple'});
    expect(parts, ['Value of your ', #stone_blue, ' counts as ', #stone_purple, '.']);
    expect(parseSymbols('Time: 3:00 :nope:', {'stone_blue'}), ['Time: 3:00 :nope:']);
  });

  test('*text* becomes an italic part; a lone asterisk stays text', () {
    expect(parseSymbols('Gain *+1 Clank!* now', {}), [
      'Gain ',
      Emph(['+1 Clank!']),
      ' now',
    ]);
    expect(parseSymbols('*-2 :clank: here*', {'clank'}), [
      Emph(['-2 ', #clank, ' here']),
    ]);
    expect(parseSymbols('2 * 3 = 6', {}), ['2 * 3 = 6']);
    expect(parseSymbols('** nothing', {}), ['** nothing']);
  });

  test('**text** becomes a bold part (3.4.0), symbols inside it kept', () {
    expect(parseSymbols('**Attack:** lose HP', {}), [
      Strong(['Attack:']),
      ' lose HP',
    ]);
    expect(parseSymbols('**Block :block::** negates', {'block'}), [
      Strong(['Block ', #block, ':']),
      ' negates',
    ]);
    expect(parseSymbols('a *b* and **c**', {}), [
      'a ',
      Emph(['b']),
      ' and ',
      Strong(['c']),
    ]);
  });

  test('~~text~~ becomes a small part (3.5.0): a translation under its line', () {
    expect(parseSymbols('Merlin\n~~梅林~~', {}), ['Merlin\n', Small(['梅林'])]);
    // Bold, italics and symbols inside the small run are kept.
    expect(parseSymbols('~~**通过：** 继续 :leader:~~', {'leader'}), [
      Small([Strong(['通过：']), ' 继续 ', #leader]),
    ]);
    // Bold outside, small on its own line: each line keeps its own style.
    expect(parseSymbols('**Approved:** go\n~~**通过：** 继续~~', {}), [
      Strong(['Approved:']),
      ' go\n',
      Small([Strong(['通过：']), ' 继续']),
    ]);
    // Lone, empty or line-spanning tildes stay as written.
    expect(parseSymbols('about ~5 s', {}), ['about ~5 s']);
    expect(parseSymbols('a ~~~~ b', {}), ['a ~~~~ b']);
    expect(parseSymbols('~~one\ntwo~~', {}), ['~~one\ntwo~~']);
  });

  test('a small run is smaller, regular weight and muted against its line', () {
    const line = TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700, color: Color(0xFF2A2118));
    final s = SymbolText.smallStyle(line);
    expect(s.fontSize, closeTo(16.5 * kSmallScale, 0.001));
    expect(s.fontWeight, FontWeight.w400);
    expect(s.color!.a, closeTo(kSmallAlpha, 0.01));
    expect(s.color!.r, closeTo(line.color!.r, 0.001));
  });

  testWidgets('*text* in item text is drawn in italics, the stars hidden', (tester) async {
    await pumpModules(
      tester,
      edit: (m) {
        final items = m['collections']['items'] as Map;
        items['sheet']['secondary'] = 'Then *+1 Clank!* for you';
      },
    );
    await tester.tap(find.bySemanticsLabel('Imp'));
    await tester.pumpAndSettle();
    final line = find.byWidgetPredicate((w) => w is SymbolText && w.text == 'Then *+1 Clank!* for you');
    expect(line, findsOneWidget);
    expect(find.textContaining('*', findRichText: true), findsNothing);
    final span = tester.widget<RichText>(find.descendant(of: line, matching: find.byType(RichText)).first).text;
    final italics = <String>[];
    span.visitChildren((s) {
      if (s is TextSpan && s.style?.fontStyle == FontStyle.italic) italics.add(s.text ?? '');
      return true;
    });
    expect(italics, ['+1 Clank!']);
    expect(span.toPlainText(), 'Then +1 Clank! for you');
  });

  test(':name#3: is the symbol with a number; an unknown base stays text', () {
    expect(parseSymbols('Pay :stone_red#3: now', {'stone_red'}), ['Pay ', Symbol('stone_red#3'), ' now']);
    expect(parseSymbols('Pay :stone_red#?:', {'stone_red'}), ['Pay ', Symbol('stone_red#?')]);
    expect(parseSymbols('Pay :nope#3: now', {'stone_red'}), ['Pay :nope#3: now']);
    expect(parseSymbols('Pay :stone_red#: now', {'stone_red'}), ['Pay :stone_red#: now']);
  });

  testWidgets(':name#3: draws the number centred on the symbol picture', (tester) async {
    await pumpModules(
      tester,
      edit: (m) {
        final items = m['collections']['items'] as Map;
        items['sheet']['secondary'] = 'Pay :stone_red#3: now';
      },
    );
    await tester.tap(find.bySemanticsLabel('Imp'));
    await tester.pumpAndSettle();
    final line = find.byWidgetPredicate((w) => w is SymbolText && w.text == 'Pay :stone_red#3: now');
    expect(line, findsOneWidget);
    final icon = find.descendant(of: line, matching: find.byType(SymbolImage));
    expect(icon, findsOneWidget);
    expect(tester.widget<SymbolImage>(icon).name, 'stone_red#3');
    final number = find.descendant(of: icon, matching: find.text('3'));
    expect(number, findsOneWidget);
    expect(tester.getCenter(number).dx, closeTo(tester.getCenter(icon).dx, 1));
    expect(tester.getCenter(number).dy, closeTo(tester.getCenter(icon).dy, 1));
    expect(find.textContaining('#', findRichText: true), findsNothing);
  });
}
