import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../domain/entities/letter_entity.dart';
import '../../providers/progress_provider.dart';
import '../../widgets/kids_button.dart';
import '../../widgets/kids_widgets.dart';

class MemoryWritingScreen extends ConsumerStatefulWidget {
  final String lessonId;

  const MemoryWritingScreen({super.key, required this.lessonId});

  @override
  ConsumerState<MemoryWritingScreen> createState() =>
      _MemoryWritingScreenState();
}

class _MemoryWritingScreenState extends ConsumerState<MemoryWritingScreen> {
  final List<List<Offset>> _strokes = [];
  List<Offset> _currentStroke = [];

  void _onPanStart(DragStartDetails d) =>
      setState(() => _currentStroke = [d.localPosition]);

  void _onPanUpdate(DragUpdateDetails d) =>
      setState(() => _currentStroke.add(d.localPosition));

  void _onPanEnd(DragEndDetails _) => setState(() {
        if (_currentStroke.isNotEmpty) _strokes.add(List.from(_currentStroke));
        _currentStroke = [];
      });

  void _undo() {
    if (_strokes.isEmpty) return;
    setState(() => _strokes.removeLast());
  }

  void _clear() => setState(() {
        _strokes.clear();
        _currentStroke = [];
      });

  void _submit(LetterEntity letter) {
    if (_strokes.isEmpty) return;
    context.goNamed(
      'result',
      pathParameters: {'lessonId': widget.lessonId},
      extra: {'strokes': _strokes, 'letter': letter},
    );
  }

  @override
  Widget build(BuildContext context) {
    final letter = ref.watch(letterProvider(widget.lessonId));
    if (letter == null) {
      return const Scaffold(body: Center(child: Text('Letter not found')));
    }

    return Scaffold(
      backgroundColor: AppColors.bgWriting,
      body: KidsBackground(
        bgColor: AppColors.bgWriting,
        shapeColor: AppColors.btnSuccess,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.md),
            child: Column(
              children: [
                // Header
                Row(
                  children: [
                    IconButton(
                      onPressed: () => context.goNamed(
                        'trace',
                        pathParameters: {'lessonId': widget.lessonId},
                      ),
                      icon: const Icon(Icons.arrow_back_ios_new_rounded),
                    ),
                    const Expanded(
                      child: Text(
                        AppStrings.stage3Title,
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: AppSizes.fontLg,
                          fontWeight: FontWeight.w900,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),

                const SizedBox(height: AppSizes.sm),

                // Instruction card
                const KidsCard(
                  borderColor: AppColors.borderGreen,
                  bgColor: AppColors.cardGreen,
                  padding: EdgeInsets.symmetric(
                      horizontal: AppSizes.md, vertical: AppSizes.sm),
                  child: Column(
                    children: [
                      Text(
                        AppStrings.memoryInstruction,
                        style: TextStyle(
                          fontFamily: 'HindMadurai',
                          fontSize: AppSizes.fontSm,
                          fontWeight: FontWeight.w600,
                          color: AppColors.borderGreen,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      Text(
                        AppStrings.memoryInstructionEn,
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: AppSizes.fontSm,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 400.ms),

                const SizedBox(height: AppSizes.md),

                // Canvas
                Expanded(
                  child: KidsCard(
                    borderColor: AppColors.borderGreen,
                    bgColor: Colors.white,
                    padding: EdgeInsets.zero,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                      child: GestureDetector(
                        onPanStart: _onPanStart,
                        onPanUpdate: _onPanUpdate,
                        onPanEnd: _onPanEnd,
                        child: CustomPaint(
                          painter: WritingPainter(
                            strokes: _strokes,
                            currentStroke: _currentStroke,
                          ),
                          child: Container(color: Colors.transparent),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: AppSizes.md),

                // Tool bar
                Row(
                  children: [
                    Expanded(
                      child: KidsButton(
                        label: AppStrings.undoStroke,
                        icon: Icons.undo_rounded,
                        onTap: _undo,
                        color: AppColors.btnWarning,
                        shadowColor: AppColors.borderAmber,
                      ),
                    ),
                    const SizedBox(width: AppSizes.sm),
                    Expanded(
                      child: KidsButton(
                        label: AppStrings.clearCanvas,
                        icon: Icons.delete_outline_rounded,
                        onTap: _clear,
                        color: AppColors.locked,
                        shadowColor: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppSizes.sm),

                KidsButton(
                  label: AppStrings.checkWriting,
                  icon: Icons.check_circle_rounded,
                  onTap: () => _submit(letter),
                  color: AppColors.btnPrimary,
                  shadowColor: AppColors.borderRed,
                  width: double.infinity,
                ),

                const SizedBox(height: AppSizes.md),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  WritingPainter – blank canvas with guide lines
// ─────────────────────────────────────────────
class WritingPainter extends CustomPainter {
  final List<List<Offset>> strokes;
  final List<Offset> currentStroke;

  WritingPainter({required this.strokes, required this.currentStroke});

  @override
  void paint(Canvas canvas, Size size) {
    // Lined paper guide lines
    final linePaint = Paint()
      ..color = AppColors.traceDot.withValues(alpha: 0.5)
      ..strokeWidth = 1;
    const lineSpacing = 50.0;
    for (double y = lineSpacing; y < size.height; y += lineSpacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }

    // Centre crosshair
    final guidePaint = Paint()
      ..color = AppColors.traceGuide.withValues(alpha: 0.2)
      ..strokeWidth = 1.5;
    canvas.drawLine(Offset(size.width / 2, 0),
        Offset(size.width / 2, size.height), guidePaint);
    canvas.drawLine(Offset(0, size.height / 2),
        Offset(size.width, size.height / 2), guidePaint);

    final paint = Paint()
      ..color = AppColors.traceFinger
      ..strokeWidth = AppSizes.traceStrokeWidth + 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (final stroke in strokes) {
      _drawStroke(canvas, stroke, paint);
    }
    if (currentStroke.length > 1) {
      _drawStroke(canvas, currentStroke, paint);
    }
  }

  void _drawStroke(Canvas canvas, List<Offset> points, Paint paint) {
    if (points.length < 2) return;
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(WritingPainter old) => true;
}
