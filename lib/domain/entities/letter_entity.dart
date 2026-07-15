import 'package:flutter/material.dart';

// ─────────────────────────────────────────────
//  StrokePoint – a single normalized point (0-1)
// ─────────────────────────────────────────────
class StrokePoint {
  final double x; // normalized 0..1
  final double y; // normalized 0..1

  const StrokePoint(this.x, this.y);

  Offset toOffset(Size canvasSize) =>
      Offset(x * canvasSize.width, y * canvasSize.height);

  static StrokePoint fromOffset(Offset offset, Size canvasSize) => StrokePoint(
        offset.dx / canvasSize.width,
        offset.dy / canvasSize.height,
      );
}

// ─────────────────────────────────────────────
//  LetterEntity – one Tamil letter / lesson
// ─────────────────────────────────────────────
class LetterEntity {
  final String id;          // 'a', 'aa', 'i', …
  final String tamil;       // 'அ', 'ஆ', …
  final String romanized;   // 'a', 'aa', …
  final String audioAsset;  // 'assets/audio/a.mp3'
  final List<List<StrokePoint>> strokePaths; // list of strokes, each is a path
  final int moduleIndex;
  final int lessonIndex;

  const LetterEntity({
    required this.id,
    required this.tamil,
    required this.romanized,
    required this.audioAsset,
    required this.strokePaths,
    required this.moduleIndex,
    required this.lessonIndex,
  });
}
