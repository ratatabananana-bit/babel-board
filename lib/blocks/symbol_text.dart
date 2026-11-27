import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../modules/loaded_module.dart';
import 'item_picture.dart';

/// `~~text~~` (small and muted, 3.5.0: a translation under its line), `**text**` (bold,
/// 3.4.0), `*text*` (italics; none of them spans a line break), `:name:` (a symbol) or
/// `:name#3:` (a symbol with a number drawn on it).
final _marker = RegExp(r'~~([^~\n]+)~~|\*\*([^*\n]+)\*\*|\*([^*\n]+)\*|:([A-Za-z0-9_-]+)(#[^:\s#]+)?:');

/// Size of a `~~small~~` run against the text around it, and the share of its colour kept.
const kSmallScale = 0.86;
const kSmallAlpha = 0.72;

/// A run of parts drawn smaller, in regular weight and a muted colour: `~~梅林~~`, a
/// translation set under the line it translates. Since 3.5.0.
@immutable
class Small {
  const Small(this.parts);
  final List<Object> parts;

  @override
  bool operator ==(Object other) => other is Small && listEquals(other.parts, parts);
  @override
  int get hashCode => Object.hashAll(parts);
  @override
  String toString() => 'Small($parts)';
}

/// A run of parts drawn in bold: `**Attack:**`. Since 3.4.0.
@immutable
class Strong {
  const Strong(this.parts);
  final List<Object> parts;

  @override
  bool operator ==(Object other) => other is Strong && listEquals(other.parts, parts);
  @override
  int get hashCode => Object.hashAll(parts);
  @override
  String toString() => 'Strong($parts)';
}

/// A run of parts drawn in italics: `*+1 Clank!*`. Since 3.3.3.
@immutable
class Emph {
  const Emph(this.parts);
  final List<Object> parts;

  @override
  bool operator ==(Object other) => other is Emph && listEquals(other.parts, parts);
  @override
  int get hashCode => Object.hashAll(parts);
  @override
  String toString() => 'Emph($parts)';
}

/// Splits [text] at `:name:` markers whose name is in [known] and at `~~…~~`, `**…**` and
/// `*…*` runs: plain text stays a [String], each marker becomes a [Symbol] of its name
/// (`name#3` keeps the number), each run a [Small], [Strong] or [Emph] holding its own parts.
/// Unknown names, and lone or empty markers, are left as written.
List<Object> parseSymbols(String text, Set<String> known) {
  final out = <Object>[];
  var last = 0;
  for (final m in _marker.allMatches(text)) {
    final Object part;
    if (m.group(4) != null) {
      if (!known.contains(m.group(4))) continue;
      part = Symbol(m.group(4)! + (m.group(5) ?? ''));
    } else if (m.group(1) != null) {
      part = Small(parseSymbols(m.group(1)!, known));
    } else if (m.group(2) != null) {
      part = Strong(parseSymbols(m.group(2)!, known));
    } else {
      part = Emph(parseSymbols(m.group(3)!, known));
    }
    if (m.start > last) out.add(text.substring(last, m.start));
    out.add(part);
    last = m.end;
  }
  if (last < text.length) out.add(text.substring(last));
  return out;
}

String _nameOf(Symbol s) {
  final t = s.toString(); // Symbol("name")
  return t.substring(8, t.length - 2);
}

/// Module text with inline symbol pictures: `Earn 2 :stone_red:` shows the red stone.
/// Like the fan wiki, each picture is as tall as one line of the text around it and sits on
/// the line's middle, with the text's own spaces around it, so lines don't spread apart.
/// `*…*` draws its run in italics (a printed "+1 Clank!"); `**…**` in bold (a keyword);
/// `~~…~~` smaller, regular weight and muted (a translation on the line below its original).
class SymbolText extends StatelessWidget {
  const SymbolText(this.text, {super.key, this.style, this.maxLines, this.overflow, this.textAlign});

  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final known = context.read<LoadedModule>().manifest.symbols.keys.toSet();
    final parts = parseSymbols(text, known);
    if (parts.every((p) => p is String)) {
      return Text(text, style: style, maxLines: maxLines, overflow: overflow, textAlign: textAlign);
    }
    final effective = DefaultTextStyle.of(context).style.merge(style);
    final size = (effective.fontSize ?? 14) * (effective.height ?? 1.2);
    return Text.rich(
      TextSpan(children: _spans(parts, size, effective)),
      style: style,
      maxLines: maxLines,
      overflow: overflow,
      textAlign: textAlign,
    );
  }

  /// A styled run: plain text when it holds only text, nested spans when symbols sit inside.
  TextSpan _run(List<Object> parts, TextStyle style, double size, TextStyle effective) =>
      parts.every((q) => q is String)
      ? TextSpan(text: parts.join(), style: style)
      : TextSpan(style: style, children: _spans(parts, size, effective.merge(style)));

  /// The style of a `~~small~~` run inside text drawn in [effective].
  static TextStyle smallStyle(TextStyle effective) {
    final color = effective.color;
    return TextStyle(
      fontSize: (effective.fontSize ?? 14) * kSmallScale,
      fontWeight: FontWeight.w400,
      fontStyle: FontStyle.normal,
      decoration: TextDecoration.none,
      color: color?.withValues(alpha: color.a * kSmallAlpha),
    );
  }

  List<InlineSpan> _spans(List<Object> parts, double size, TextStyle effective) => [
    for (final p in parts)
      if (p is Symbol)
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          // A hairline either side: icons in a row (like a printed cost) don't touch.
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1),
            child: SymbolImage(_nameOf(p), size: size),
          ),
        )
      else if (p is Small)
        _run(p.parts, smallStyle(effective), size * kSmallScale, effective)
      else if (p is Emph)
        _run(p.parts, const TextStyle(fontStyle: FontStyle.italic), size, effective)
      else if (p is Strong)
        _run(p.parts, const TextStyle(fontWeight: FontWeight.w700), size, effective)
      else
        TextSpan(text: p as String),
  ];
}
