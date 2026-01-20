import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../components/memory_card.dart';
import 'game_result.dart';
import 'level_config.dart';

class MemoryFlameGame extends FlameGame with TapCallbacks {
  final LevelConfig config;
  final void Function(GameResult result) onGameEnd;

  final ValueNotifier<int> movesUsed = ValueNotifier<int>(0);

  MemoryFlameGame({
    required this.config,
    required this.onGameEnd,
  });

  final _rng = Random();

  bool _inputLocked = false;
  MemoryCard? _first;
  MemoryCard? _second;

  int _matchedPairs = 0;

  bool _boardBuilt = false;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    camera = CameraComponent();
    add(camera);
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (_boardBuilt) {
      children.whereType<MemoryCard>().forEach((card) => card.removeFromParent());
      _boardBuilt = false;
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    if (!_boardBuilt && size.x > 0 && size.y > 0) {
      _buildBoard();
      _boardBuilt = true;
    }
  }

  void _buildBoard() {
    final totalCards = config.cardCount;
    final pairs = config.pairs;

    final ids = <int>[];
    for (int i = 1; i <= pairs; i++) {
      ids.add(i);
      ids.add(i);
    }
    ids.shuffle(_rng);

    final worldW = size.x > 0 ? size.x : 400.0;
    final worldH = size.y > 0 ? size.y : 600.0;
    
    // determine sizes 
    final isMobile = worldW < 600 || worldH < 800;
    final isVerySmall = worldW < 400 || worldH < 600;
    
    double padding, gap;
    
    if (isVerySmall) {
      padding = worldW * 0.05; 
      gap = worldW * 0.01;
    } else if (isMobile) {
      padding = worldW * 0.06; 
      gap = worldW * 0.012;
    } else {
      padding = worldW * 0.08; 
      gap = worldW * 0.015; 
    }
    
    padding = padding.clamp(10.0, 60.0);
    gap = gap.clamp(4.0, 20.0);

    final boardW = worldW - padding * 2;
    final boardH = worldH - padding * 2;

    // card dimensions with spacing
    final cardW = (boardW - gap * (config.columns - 1)) / config.columns;
    final cardH = (boardH - gap * (config.rows - 1)) / config.rows;

    // cards to square-ish 
    final maxCardSize = isMobile ? 100.0 : 150.0;
    final minCardSize = isVerySmall ? 30.0 : 40.0;
    
    final minDimension = (cardW < cardH ? cardW : cardH).clamp(minCardSize, maxCardSize);
    final cardSize = minDimension;
    
    // gaps if cards do not fit the space
    final totalBoardW = config.columns * cardSize + gap * (config.columns - 1);
    final totalBoardH = config.rows * cardSize + gap * (config.rows - 1);
    
    double actualGapH = gap;
    double actualGapV = gap;
    
    if (totalBoardW < boardW && config.columns > 1) {
      actualGapH = gap + (boardW - totalBoardW) / (config.columns - 1);
    }
    
    if (totalBoardH < boardH && config.rows > 1) {
      actualGapV = gap + (boardH - totalBoardH) / (config.rows - 1);
    }
    
    final maxGap = cardSize * 0.3; // max gap 
    actualGapH = actualGapH.clamp(gap, maxGap);
    actualGapV = actualGapV.clamp(gap, maxGap);
    
    final finalTotalBoardW = config.columns * cardSize + actualGapH * (config.columns - 1);
    final finalTotalBoardH = config.rows * cardSize + actualGapV * (config.rows - 1);
    
    final startX = (worldW - finalTotalBoardW) / 2;
    final startY = (worldH - finalTotalBoardH) / 2;

    // creates cards
    for (int r = 0; r < config.rows; r++) {
      for (int c = 0; c < config.columns; c++) {
        final idx = r * config.columns + c;
        final id = ids[idx];

        final x = startX + c * (cardSize + actualGapH);
        final y = startY + r * (cardSize + actualGapV);

        final card = MemoryCard(
          pairId: id,
          onTapped: _handleTap,
        )
          ..position = Vector2(x, y)
          ..size = Vector2(cardSize, cardSize);

        add(card);
      }
    }
  }

  void _handleTap(MemoryCard card) {
    if (_inputLocked) return;
    if (card.matched) return;
    if (card.faceUp) return;

    if (_first == null) {
      _first = card;
      card.flipUp();
      return;
    }

    if (_second == null) {
      _second = card;
      card.flipUp();

      movesUsed.value = movesUsed.value + 1;

      _resolvePair();
    }
  }

  void _resolvePair() async {
    final a = _first;
    final b = _second;
    if (a == null || b == null) return;

    _inputLocked = true;

    if (a.pairId == b.pairId) {
      a.setMatched();
      b.setMatched();
      _matchedPairs++;

      _first = null;
      _second = null;
      _inputLocked = false;

      if (_matchedPairs >= config.pairs) {
        onGameEnd(GameResult(win: true));
      }
      return;
      }

    await Future.delayed(const Duration(milliseconds: 650));
    a.flipDown();
    b.flipDown();

    _first = null;
    _second = null;
    _inputLocked = false;

    if (_matchedPairs < config.pairs && movesUsed.value >= config.moveLimit) {
      onGameEnd(GameResult(win: false));
    }
  }

  @override
  void onRemove() {
    movesUsed.dispose();
    super.onRemove();
  }
}