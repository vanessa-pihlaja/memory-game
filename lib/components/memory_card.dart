import 'package:flutter/material.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';

class MemoryCard extends PositionComponent with TapCallbacks {
  final int pairId;
  final void Function(MemoryCard card) onTapped;

  bool faceUp = false;
  bool matched = false;

  late final TextComponent _text;

  MemoryCard({
    required this.pairId,
    required this.onTapped,
  });

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    _text = TextComponent(
      text: '$pairId',
      anchor: Anchor.center,
      position: size / 2,
      textRenderer: TextPaint(
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w800,
          color: Color(0xFF131936),
        ),
      ),
    );

    _syncLabel();
  }

  void _syncLabel() {
    if (faceUp || matched) {
      if (!children.contains(_text)) {
        add(_text);
      }
    } else {
      if (children.contains(_text)) {
        remove(_text);
      }
    }
  }

  void flipUp() {
    if (matched) return;
    faceUp = true;
    _syncLabel();
  }

  void flipDown() {
    if (matched) return;
    faceUp = false;
    _syncLabel();
  }

  void setMatched() {
    matched = true;
    faceUp = true;
    _syncLabel();
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (matched) return;
    onTapped(this);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    final rect = Rect.fromLTWH(0, 0, size.x, size.y);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(12));

    final fill = Paint()
      ..style = PaintingStyle.fill
      ..color = matched
          ? const Color(0xFF70000E) // color for matches
          : (faceUp ? const Color(0xFFFFF59D) : const Color(0xFF90CAF9)); 

    canvas.drawRRect(rrect, fill);
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _text.position = this.size / 2;
  }
}
