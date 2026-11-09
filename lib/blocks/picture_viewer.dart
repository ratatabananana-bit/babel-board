import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/settings.dart';
import '../core/theme.dart';
import '../core/widgets/flip_card.dart';
import '../modules/loaded_module.dart';
import 'item_picture.dart';

/// Opens [items] full screen on the one at [index]: swipe left or right for the next or
/// previous picture, pinch (or double-tap) to zoom, a flip button when the collection has a
/// back picture, the name and "n of m" below. Tap the picture or the ✕ to close. Since 3.4.0.
Future<void> showPictureViewer(
  BuildContext context, {
  required List<Item> items,
  required CollectionSpec collection,
  int index = 0,
  bool back = false,
}) {
  final settings = context.read<Settings>();
  return Navigator.of(context).push<void>(
    PageRouteBuilder(
      opaque: false,
      barrierColor: Colors.black,
      transitionDuration: settings.anim(const Duration(milliseconds: 220)),
      reverseTransitionDuration: settings.anim(const Duration(milliseconds: 180)),
      pageBuilder: (_, a, _) => FadeTransition(
        opacity: a,
        child: PictureViewer(items: items, collection: collection, index: index, back: back),
      ),
    ),
  );
}

class PictureViewer extends StatefulWidget {
  const PictureViewer({
    super.key,
    required this.items,
    required this.collection,
    this.index = 0,
    this.back = false,
  });

  final List<Item> items;
  final CollectionSpec collection;
  final int index;
  final bool back;

  @override
  State<PictureViewer> createState() => _PictureViewerState();
}

class _PictureViewerState extends State<PictureViewer> {
  late final PageController _pages = PageController(initialPage: widget.index);
  late int _index = widget.index;
  late bool _back = widget.back;

  /// While a page is zoomed in, a horizontal drag pans the picture instead of turning the page.
  bool _zoomed = false;

  bool get _flips => widget.collection.backImageField != null;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    final item = items[_index];
    final title = item.title(widget.collection);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Stack(
          children: [
            PageView.builder(
              controller: _pages,
              physics: _zoomed ? const NeverScrollableScrollPhysics() : const PageScrollPhysics(),
              itemCount: items.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) => _ZoomPage(
                key: ValueKey(items[i].id),
                item: items[i],
                collection: widget.collection,
                back: _back,
                flips: _flips,
                onZoom: (z) {
                  if (z != _zoomed) setState(() => _zoomed = z);
                },
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: IconButton(
                tooltip: 'Close',
                icon: const Icon(Icons.close_rounded, color: Colors.white, size: 28),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 8,
              child: IgnorePointer(
                ignoring: !_flips,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_flips)
                      Semantics(
                        container: true,
                        button: true,
                        label: 'Flip card',
                        excludeSemantics: true,
                        child: IconButton.filledTonal(
                          onPressed: () => setState(() => _back = !_back),
                          icon: const Icon(Icons.flip_rounded),
                          iconSize: 26,
                        ),
                      ),
                    const SizedBox(height: 6),
                    Text(
                      items.length > 1 ? '$title  ·  ${_index + 1} of ${items.length}' : title,
                      style: T.caption.copyWith(color: Colors.white70),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One page: the picture fitted to the screen inside a pinch-zoom viewer. A double tap zooms
/// in on that spot (or back out); zooming in hands horizontal drags to the picture.
class _ZoomPage extends StatefulWidget {
  const _ZoomPage({
    super.key,
    required this.item,
    required this.collection,
    required this.back,
    required this.flips,
    required this.onZoom,
    required this.onTap,
  });

  final Item item;
  final CollectionSpec collection;
  final bool back;
  final bool flips;
  final ValueChanged<bool> onZoom;
  final VoidCallback onTap;

  @override
  State<_ZoomPage> createState() => _ZoomPageState();
}

class _ZoomPageState extends State<_ZoomPage> {
  final _transform = TransformationController();
  TapDownDetails? _lastTap;

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  void _report() => widget.onZoom(_transform.value.getMaxScaleOnAxis() > 1.05);

  void _doubleTap() {
    if (_transform.value.getMaxScaleOnAxis() > 1.05) {
      _transform.value = Matrix4.identity();
    } else {
      final at = _lastTap?.localPosition ?? Offset.zero;
      const scale = 2.5;
      _transform.value = Matrix4.identity()
        ..translateByDouble(-at.dx * (scale - 1), -at.dy * (scale - 1), 0, 1)
        ..scaleByDouble(scale, scale, 1, 1);
    }
    _report();
  }

  @override
  Widget build(BuildContext context) {
    final picture = widget.flips
        ? FlipCard(
            showBack: widget.back,
            duration: context.watch<Settings>().anim(const Duration(milliseconds: 360)),
            front: ItemPicture(widget.item, widget.collection, radius: 10),
            back: ItemPicture(widget.item, widget.collection, radius: 10, back: true),
          )
        : ItemPicture(widget.item, widget.collection, radius: 10);
    return GestureDetector(
      onTap: widget.onTap,
      onDoubleTapDown: (d) => _lastTap = d,
      onDoubleTap: _doubleTap,
      child: InteractiveViewer(
        transformationController: _transform,
        minScale: 1,
        maxScale: 6,
        onInteractionEnd: (_) => _report(),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 44, 8, 72),
          child: Center(child: picture),
        ),
      ),
    );
  }
}
