import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/game_switcher.dart';
import 'symbol_text.dart';
import '../core/theme.dart';
import '../module_format/block_specs.dart';
import '../modules/loaded_module.dart';

/// Settings: `{title?, paragraphs?: [String], bullets?: [String]}`.
class TextBlock extends StatelessWidget {
  const TextBlock({super.key, required this.spec});
  final TextSpec spec;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final title = spec.title;
    final paragraphs = spec.paragraphs;
    final bullets = spec.bullets;
    // A titleless page opened from a menu (back arrow above it) needs no row of its own.
    final header = title != null || !Navigator.of(context).canPop();
    return Column(
      children: [
        if (header)
          SizedBox(
            height: 60,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
              child: Row(
                children: [
                  const GameSwitcherButton(),
                  const SizedBox(width: 10),
                  if (title != null) Expanded(child: Text(title, style: T.title)),
                ],
              ),
            ),
          ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            children: [
              for (final t in paragraphs)
                if (TextSpec.pictureOf(t) case final pic?)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: _Picture(ref: pic.ref, caption: pic.caption),
                  )
                else
                  Padding(
                    // 3.4.0: wider gaps, so a reader can tell where one point ends.
                    padding: const EdgeInsets.only(bottom: 20),
                    child: SymbolText(t, style: T.body.copyWith(color: p.text, height: 1.45)),
                  ),
              for (final b in bullets)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 8, right: 10),
                        child: Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(color: p.text2, shape: BoxShape.circle),
                        ),
                      ),
                      Expanded(
                        child: SymbolText(b, style: T.body.copyWith(color: p.text, height: 1.45)),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// 3.7.0: a picture paragraph: the module picture full width with rounded corners, its caption
/// under it in small muted text. A tap opens it full screen to zoom (diagrams have small print).
class _Picture extends StatelessWidget {
  const _Picture({required this.ref, required this.caption});
  final String ref;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final img = context.read<LoadedModule>().files.image(ref);
    if (img == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => showDialog<void>(
            context: context,
            barrierColor: Colors.black.withValues(alpha: 0.9),
            builder: (ctx) => GestureDetector(
              onTap: () => Navigator.of(ctx).pop(),
              child: InteractiveViewer(
                maxScale: 5,
                child: Center(child: Image(image: img)),
              ),
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image(image: img, width: double.infinity, fit: BoxFit.fitWidth, semanticLabel: caption),
          ),
        ),
        if (caption.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: SymbolText(caption, style: T.caption.copyWith(color: p.text2, height: 1.35)),
          ),
      ],
    );
  }
}
