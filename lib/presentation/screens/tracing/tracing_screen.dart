// lib/presentation/screens/tracing/tracing_screen.dart

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:confetti/confetti.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../domain/entities/letter_entity.dart';
import '../../providers/progress_provider.dart';

// ─── TracingScreen ────────────────────────────────────────────────────────────

class TracingScreen extends ConsumerStatefulWidget {
  final String lessonId;
  const TracingScreen({super.key, required this.lessonId});

  @override
  ConsumerState<TracingScreen> createState() => _TracingScreenState();
}

class _TracingScreenState extends ConsumerState<TracingScreen>
    with TickerProviderStateMixin {
  final List<List<Offset>> _drawnStrokes = [];
  List<Offset> _currentStroke = [];

  int _activeStrokeIndex = 0;
  final Map<int, Set<int>> _coveredByStroke = {};

  double _overallProgress = 0.0;

  late AnimationController _guideController;
  late Animation<double> _guideAnimation;
  bool _guideFinished = false;

  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();

    _confettiController =
        ConfettiController(duration: const Duration(seconds: 2));

    _guideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );
    _guideAnimation = CurvedAnimation(
      parent: _guideController,
      curve: Curves.easeInOut,
    );

    _guideController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() => _guideFinished = true);
      }
    });

    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _guideController.forward();
    });
  }

  @override
  void dispose() {
    _guideController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  LetterEntity get _letter => ref.read(letterProvider(widget.lessonId))!;

  int get _totalWaypoints =>
      _letter.strokePaths.fold(0, (sum, s) => sum + s.length);

  int get _totalCovered =>
      _coveredByStroke.values.fold(0, (sum, s) => sum + s.length);

  double get _activeStrokeCoverage {
    final stroke = _letter.strokePaths[_activeStrokeIndex];
    if (stroke.isEmpty) return 0;
    final covered = _coveredByStroke[_activeStrokeIndex]?.length ?? 0;
    return covered / stroke.length;
  }

  /// Returns the (tx, ty) centering offset applied to the canvas in TracingPainter.
  /// The finger position must be shifted by (-tx, -ty) before comparing to waypoints.
  Offset _centerOffset(Size canvasSize) {
    var minX = 1.0, minY = 1.0, maxX = 0.0, maxY = 0.0;
    for (final stroke in _letter.strokePaths) {
      for (final pt in stroke) {
        if (pt.x < minX) minX = pt.x;
        if (pt.y < minY) minY = pt.y;
        if (pt.x > maxX) maxX = pt.x;
        if (pt.y > maxY) maxY = pt.y;
      }
    }
    final cx = (minX + maxX) / 2.0;
    final cy = (minY + maxY) / 2.0;
    return Offset((0.5 - cx) * canvasSize.width, (0.5 - cy) * canvasSize.height);
  }

  void _onPanStart(DragStartDetails details, Size canvasSize) {
    if (!_guideFinished) return;
    setState(() => _currentStroke = [details.localPosition]);
  }

  void _onPanUpdate(DragUpdateDetails details, Size canvasSize) {
    if (!_guideFinished) return;
    final pos = details.localPosition;
    final tolerance = canvasSize.width * 0.04;

    setState(() => _currentStroke.add(pos));

    // Adjust finger position for the centering transform applied in the painter.
    final offset = _centerOffset(canvasSize);
    final adjustedPos = pos - offset;

    final activeWaypoints = _letter.strokePaths[_activeStrokeIndex];
    final covered = _coveredByStroke[_activeStrokeIndex] ?? <int>{};
    bool newHit = false;

    for (int i = 0; i < activeWaypoints.length; i++) {
      if (covered.contains(i)) continue;
      final wp = activeWaypoints[i].toOffset(canvasSize);
      if ((adjustedPos - wp).distance < tolerance) {
        covered.add(i);
        newHit = true;
      }
    }

    if (newHit) {
      HapticFeedback.lightImpact();
      _coveredByStroke[_activeStrokeIndex] = covered;
      _overallProgress = _totalCovered / _totalWaypoints;

      if (_activeStrokeCoverage >= 0.80 &&
          _activeStrokeIndex < _letter.strokePaths.length - 1) {
        _activeStrokeIndex++;
        HapticFeedback.mediumImpact();
      }

      setState(() {});
    }
  }

  void _onPanEnd(DragEndDetails _) {
    if (_currentStroke.isNotEmpty) {
      setState(() {
        _drawnStrokes.add(List.from(_currentStroke));
        _currentStroke = [];
      });
    }
  }

  void _goToResult() {
    HapticFeedback.heavyImpact();
    final accuracy = (_overallProgress * 100).clamp(0.0, 100.0);
    ref
        .read(progressProvider.notifier)
        .completeLesson(widget.lessonId, accuracy);
    context.goNamed(
      'result',
      pathParameters: {'lessonId': widget.lessonId},
      extra: {
        'accuracy': accuracy,
        'strokes': _drawnStrokes,
        'letter': _letter,
      },
    );
  }

  void _reset() {
    setState(() {
      _drawnStrokes.clear();
      _currentStroke = [];
      _activeStrokeIndex = 0;
      _coveredByStroke.clear();
      _overallProgress = 0;
      _guideFinished = false;
    });
    _guideController.reset();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _guideController.forward();
    });
  }

  @override
  Widget build(BuildContext context) {
    final letter = ref.watch(letterProvider(widget.lessonId));

    if (letter == null) {
      return const Scaffold(body: Center(child: Text('Letter not found')));
    }

    return Scaffold(
      backgroundColor: AppColors.bgTracing,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _buildHeader(),
                const SizedBox(height: 8),
                _buildProgressRow(letter),
                const SizedBox(height: 4),
                Expanded(child: _buildCanvas(letter)),
                _buildHintBar(),
                _buildNextButton(),
                const SizedBox(height: 20),
              ],
            ),
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                colors: const [
                  Color(0xFF42A5F5),
                  Color(0xFF1565C0),
                  Color(0xFF4CAF50),
                  Color(0xFFFFC107),
                  Color(0xFFE91E63),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.goNamed(
                  'intro',
                  pathParameters: {'lessonId': widget.lessonId},
                );
              }
            },
            child: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          ),
          const Spacer(),
          const Text(
            AppStrings.stage2Title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: _reset,
            child: const Tooltip(
              message: 'Watch the guide again',
              child: Icon(Icons.refresh_rounded, size: 22),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressRow(LetterEntity letter) {
    final strokeCount = letter.strokePaths.length;
    final pct = (_overallProgress * 100).toInt();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: List.generate(strokeCount, (i) {
                  final done = i < _activeStrokeIndex;
                  final active = i == _activeStrokeIndex;
                  return Container(
                    margin: const EdgeInsets.only(right: 4),
                    width: active ? 16 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: done
                          ? Colors.green
                          : active
                              ? AppColors.traceCompleted
                              : Colors.grey.shade300,
                    ),
                  );
                }),
              ),
              Text(
                '$pct%',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: _overallProgress,
              minHeight: 7,
              backgroundColor: AppColors.traceDot,
              valueColor: AlwaysStoppedAnimation<Color>(
                _overallProgress >= 0.75
                    ? Colors.green.shade400
                    : AppColors.traceCompleted,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCanvas(LetterEntity letter) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.traceCanvas,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final size = Size(constraints.maxWidth, constraints.maxHeight);
                return GestureDetector(
                  onPanStart: (d) => _onPanStart(d, size),
                  onPanUpdate: (d) => _onPanUpdate(d, size),
                  onPanEnd: _onPanEnd,
                  child: AnimatedBuilder(
                    animation: _guideAnimation,
                    builder: (_, __) => CustomPaint(
                      size: size,
                      painter: TracingPainter(
                        letter: letter,
                        drawnStrokes: _drawnStrokes,
                        currentStroke: _currentStroke,
                        coveredByStroke: Map.from(_coveredByStroke),
                        activeStrokeIndex: _activeStrokeIndex,
                        guideProgress: _guideAnimation.value,
                        guideFinished: _guideFinished,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHintBar() {
    final text =
        !_guideFinished ? 'Watch carefully…' : AppStrings.tracingInstruction;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 15, color: Colors.grey.shade600),
      ),
    );
  }

  Widget _buildNextButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: GestureDetector(
        onTap: _goToResult,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.btnSecondary,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Next  →  Evaluate',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── TracingPainter ───────────────────────────────────────────────────────────

class TracingPainter extends CustomPainter {
  final LetterEntity letter;
  final List<List<Offset>> drawnStrokes;
  final List<Offset> currentStroke;
  final Map<int, Set<int>> coveredByStroke;
  final int activeStrokeIndex;
  final double guideProgress;
  final bool guideFinished;

  const TracingPainter({
    required this.letter,
    required this.drawnStrokes,
    required this.currentStroke,
    required this.coveredByStroke,
    required this.activeStrokeIndex,
    required this.guideProgress,
    required this.guideFinished,
  });

  static final _userInkPaint = Paint()
    ..color = AppColors.traceFinger
    ..strokeWidth = 22
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..style = PaintingStyle.stroke;

  @override
  void paint(Canvas canvas, Size size) {
    // ── Centering transform ──────────────────────────────────────────────
    // Compute the bounding box of all stroke waypoints and shift the canvas
    // so the letter's visual centre lands at (size.width/2, size.height/2).
    // This corrects off-centre consonants without touching coordinate data.
    var minX = 1.0, minY = 1.0, maxX = 0.0, maxY = 0.0;
    for (final stroke in letter.strokePaths) {
      for (final pt in stroke) {
        if (pt.x < minX) minX = pt.x;
        if (pt.y < minY) minY = pt.y;
        if (pt.x > maxX) maxX = pt.x;
        if (pt.y > maxY) maxY = pt.y;
      }
    }
    final cx = (minX + maxX) / 2.0;
    final cy = (minY + maxY) / 2.0;
    final tx = (0.5 - cx) * size.width;
    final ty = (0.5 - cy) * size.height;

    canvas.save();
    canvas.translate(tx, ty);

    _drawGhostLetter(canvas, size);
    _drawAllGuideWaypoints(canvas, size);
    if (!guideFinished) _drawAnimatedGuideDot(canvas, size);

    canvas.restore();

    // User ink is drawn WITHOUT the centering transform so finger position
    // matches the screen exactly — but we shift the hit-test in the State.
    _drawUserStrokes(canvas);
  }

  void _drawGhostLetter(Canvas canvas, Size size) {
    // Use saveLayer so overlapping strokes don't compound their alpha
    // (fixes the dark intersection issue on ஈ and similar letters).
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.saveLayer(rect, Paint());

    final ghostPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.10)
      ..strokeWidth = size.width * 0.08   // reduced from 0.12 → thinner body (ஊ/ஔ fix)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final pulliPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.13)
      ..style = PaintingStyle.fill;

    for (final stroke in letter.strokePaths) {
      if (stroke.length == 1) {
        final pt = stroke.first.toOffset(size);
        canvas.drawCircle(pt, size.width * 0.06, pulliPaint);
      } else if (stroke.length >= 2) {
        final path = Path();
        final first = stroke.first.toOffset(size);
        path.moveTo(first.dx, first.dy);
        for (int i = 1; i < stroke.length; i++) {
          final pt = stroke[i].toOffset(size);
          path.lineTo(pt.dx, pt.dy);
        }
        canvas.drawPath(path, ghostPaint);
      }
    }

    canvas.restore(); // restore the saveLayer
  }


  void _drawAllGuideWaypoints(Canvas canvas, Size size) {
    for (int si = 0; si < letter.strokePaths.length; si++) {
      final waypoints = letter.strokePaths[si];
      final covered = coveredByStroke[si] ?? const <int>{};
      final isLocked = si > activeStrokeIndex;
      final opacity = isLocked ? 0.25 : 1.0;

      // ── Single-point stroke (e.g. pulli / halant dot) ──
      if (waypoints.length == 1) {
        final isCovered = covered.contains(0);
        // Draw a larger, clearly-visible filled dot
        canvas.drawCircle(
          waypoints.first.toOffset(size),
          isCovered ? 10.0 : 8.0,
          Paint()
            ..color = (isCovered ? AppColors.traceCompleted : const Color(0xFF4A4A6A))
                .withValues(alpha: opacity)
            ..style = PaintingStyle.fill,
        );
        // White inner ring to make it look like a target
        if (!isCovered) {
          canvas.drawCircle(
            waypoints.first.toOffset(size),
            4.0,
            Paint()
              ..color = Colors.white.withValues(alpha: opacity)
              ..style = PaintingStyle.fill,
          );
        }
        continue;
      }

      // ── Normal multi-point stroke ──
      for (int i = 0; i < waypoints.length; i++) {
        final offset = waypoints[i].toOffset(size);

        if (i < waypoints.length - 1) {
          final next = waypoints[i + 1].toOffset(size);
          _drawDashedLine(
            canvas,
            offset,
            next,
            Paint()
              ..color = (covered.contains(i)
                      ? AppColors.traceCompleted
                      : AppColors.traceGuide)
                  .withValues(alpha: opacity)
              ..strokeWidth = 1.5
              ..style = PaintingStyle.stroke,
          );
        }

        canvas.drawCircle(
          offset,
          covered.contains(i) ? 5.5 : 4.0,
          Paint()
            ..color = (covered.contains(i)
                    ? AppColors.traceCompleted
                    : AppColors.traceGuide)
                .withValues(alpha: opacity)
            ..style = PaintingStyle.fill,
        );
      }

      if (si == activeStrokeIndex &&
          waypoints.isNotEmpty &&
          !(coveredByStroke[si]?.contains(0) ?? false)) {
        _drawStartMarker(canvas, waypoints.first.toOffset(size));
      }
    }
  }

  void _drawStartMarker(Canvas canvas, Offset center) {
    canvas.drawCircle(
      center,
      14,
      Paint()
        ..color = AppColors.traceCompleted.withValues(alpha: 0.22)
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      center,
      8,
      Paint()
        ..color = AppColors.traceCompleted
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      center,
      4,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill,
    );
  }

  void _drawAnimatedGuideDot(Canvas canvas, Size size) {
    final allPoints = letter.strokePaths
        .expand((s) => s)
        .map((p) => p.toOffset(size))
        .toList();

    final total = allPoints.length;
    if (total < 2) return;

    final segments = total - 1;
    final scaled = guideProgress * segments;
    final idx = scaled.floor().clamp(0, segments - 1);
    final t = scaled - idx;
    final pos = Offset.lerp(allPoints[idx], allPoints[idx + 1], t)!;

    canvas.drawCircle(
        pos, 20, Paint()..color = const Color(0xFF1565C0).withValues(alpha: 0.15));
    canvas.drawCircle(
        pos, 12, Paint()..color = const Color(0xFF1565C0).withValues(alpha: 0.90));
    canvas.drawCircle(pos, 5, Paint()..color = Colors.white);

    if (idx < segments) {
      final dir = allPoints[idx + 1] - allPoints[idx];
      if (dir.distance > 0) _drawArrowHead(canvas, pos, dir / dir.distance);
    }
  }

  void _drawArrowHead(Canvas canvas, Offset tip, Offset dir) {
    const len = 8.0;
    const half = 5.0;
    final perp = Offset(-dir.dy, dir.dx);
    final base = tip - dir * len;
    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(base.dx + perp.dx * half, base.dy + perp.dy * half)
      ..lineTo(base.dx - perp.dx * half, base.dy - perp.dy * half)
      ..close();
    canvas.drawPath(path, Paint()..color = Colors.white.withValues(alpha: 0.85));
  }

  void _drawUserStrokes(Canvas canvas) {
    for (final stroke in drawnStrokes) {
      _strokePath(canvas, stroke);
    }
    if (currentStroke.isNotEmpty) {
      _strokePath(canvas, currentStroke);
    }
  }

  void _strokePath(Canvas canvas, List<Offset> pts) {
    if (pts.length < 2) return;
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      path.lineTo(pts[i].dx, pts[i].dy);
    }
    canvas.drawPath(path, _userInkPaint);
  }

  void _drawDashedLine(Canvas canvas, Offset from, Offset to, Paint paint) {
    const dashLen = 4.0;
    const gapLen = 4.0;
    final dx = to.dx - from.dx;
    final dy = to.dy - from.dy;
    final total = sqrt(dx * dx + dy * dy);
    if (total == 0) return;
    final nx = dx / total;
    final ny = dy / total;
    var drawn = 0.0;
    var drawing = true;
    while (drawn < total) {
      final seg = drawing ? dashLen : gapLen;
      final end = (drawn + seg).clamp(0.0, total);
      if (drawing) {
        canvas.drawLine(
          Offset(from.dx + nx * drawn, from.dy + ny * drawn),
          Offset(from.dx + nx * end, from.dy + ny * end),
          paint,
        );
      }
      drawn += seg;
      drawing = !drawing;
    }
  }

  @override
  bool shouldRepaint(TracingPainter old) =>
      old.guideProgress != guideProgress ||
      old.guideFinished != guideFinished ||
      old.activeStrokeIndex != activeStrokeIndex ||
      old.coveredByStroke != coveredByStroke ||
      old.currentStroke != currentStroke ||
      old.drawnStrokes != drawnStrokes;
}
