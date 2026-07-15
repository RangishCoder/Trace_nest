import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:confetti/confetti.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../domain/entities/letter_entity.dart';
import '../../providers/progress_provider.dart';
import '../../widgets/kids_button.dart';
import '../../widgets/kids_widgets.dart';
import '../../../services/audio_service.dart';
import '../../../services/sync_service.dart';

class ResultScreen extends ConsumerStatefulWidget {
  final String lessonId;
  final double accuracy;

  const ResultScreen({
    super.key,
    required this.lessonId,
    required this.accuracy,
  });

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen> {
  late ConfettiController _confettiController;
  double _evaluatedAccuracy = 0;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 4));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _evaluate();
    }
  }

  Future<void> _evaluate() async {
    final extra = GoRouterState.of(context).extra as Map<String, dynamic>?;
    final strokes = extra?['strokes'] as List<List<Offset>>?;
    final letter = extra?['letter'] as LetterEntity?;

    double accuracy = widget.accuracy;

    if (strokes != null && letter != null && strokes.isNotEmpty) {
      accuracy = _computeAccuracy(strokes, letter);
    }

    setState(() => _evaluatedAccuracy = accuracy);

    await ref
        .read(progressProvider.notifier)
        .completeLesson(widget.lessonId, accuracy);

    // Fire-and-forget sync to Java backend (non-blocking)
    SyncService.syncSession(
      lessonId: widget.lessonId,
      accuracy: accuracy,
      durationSeconds: 0, // tracing screen doesn't track time yet
      completed: accuracy >= 60,
    );

    if (accuracy >= 75) {
      _confettiController.play();
      await AudioService.playCelebration();
    } else {
      await AudioService.playSuccess();
    }
  }

  // ── Hausdorff-based accuracy (0–100) ──────────

  double _computeAccuracy(List<List<Offset>> userStrokes, LetterEntity letter) {
    final userPoints = _samplePoints(userStrokes, 100);
    if (userPoints.isEmpty) return 0;

    double minX = double.infinity,
        minY = double.infinity,
        maxX = -double.infinity,
        maxY = -double.infinity;
    for (final p in userPoints) {
      minX = min(minX, p.dx);
      minY = min(minY, p.dy);
      maxX = max(maxX, p.dx);
      maxY = max(maxY, p.dy);
    }
    final rangeX = (maxX - minX) == 0 ? 1.0 : maxX - minX;
    final rangeY = (maxY - minY) == 0 ? 1.0 : maxY - minY;

    final normalizedUser = userPoints
        .map((p) =>
            Offset((p.dx - minX) / rangeX, (p.dy - minY) / rangeY))
        .toList();

    final refPoints = _sampleNormalizedPoints(letter, 100);

    final hd = _hausdorff(normalizedUser, refPoints);
    final maxHd = sqrt(2.0);
    return ((1.0 - (hd / maxHd)) * 100).clamp(0.0, 100.0);
  }

  List<Offset> _samplePoints(List<List<Offset>> strokes, int count) {
    final all = strokes.expand((s) => s).toList();
    if (all.isEmpty) return [];
    final step = max(1, (all.length / count).ceil());
    return [for (int i = 0; i < all.length; i += step) all[i]];
  }

  List<Offset> _sampleNormalizedPoints(LetterEntity letter, int count) {
    final all = letter.strokePaths
        .expand((s) => s)
        .map((sp) => Offset(sp.x, sp.y))
        .toList();
    if (all.isEmpty) return [];
    final step = max(1, (all.length / count).ceil());
    return [for (int i = 0; i < all.length; i += step) all[i]];
  }

  double _hausdorff(List<Offset> a, List<Offset> b) {
    if (a.isEmpty || b.isEmpty) return sqrt(2.0);

    double directed(List<Offset> from, List<Offset> to) {
      double maxMin = 0;
      for (final p in from) {
        double minDist = double.infinity;
        for (final q in to) {
          final d = (p - q).distance;
          if (d < minDist) minDist = d;
        }
        if (minDist > maxMin) maxMin = minDist;
      }
      return maxMin;
    }

    return max(directed(a, b), directed(b, a));
  }

  String get _rating {
    if (_evaluatedAccuracy >= 90) return AppStrings.excellent;
    if (_evaluatedAccuracy >= 75) return AppStrings.veryGood;
    if (_evaluatedAccuracy >= 60) return AppStrings.goodTry;
    return AppStrings.keepPracticing;
  }

  int get _stars {
    if (_evaluatedAccuracy >= 90) return 3;
    if (_evaluatedAccuracy >= 75) return 2;
    if (_evaluatedAccuracy >= 60) return 1;
    return 0;
  }

  Color get _ratingColor {
    if (_evaluatedAccuracy >= 90) return AppColors.accentStar;
    if (_evaluatedAccuracy >= 75) return AppColors.btnSecondary;
    if (_evaluatedAccuracy >= 60) return AppColors.btnSuccess;
    return AppColors.accentCoral;
  }

  Color get _ratingBorder {
    if (_evaluatedAccuracy >= 90) return AppColors.borderAmber;
    if (_evaluatedAccuracy >= 75) return AppColors.borderBlue;
    if (_evaluatedAccuracy >= 60) return AppColors.borderGreen;
    return AppColors.borderRed;
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final letter = ref.watch(letterProvider(widget.lessonId));

    return Scaffold(
      backgroundColor: AppColors.bgResult,
      body: KidsBackground(
        bgColor: AppColors.bgResult,
        shapeColor: AppColors.accentCoral,
        child: SafeArea(
          child: Stack(
            children: [
              SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: MediaQuery.of(context).size.height -
                        MediaQuery.of(context).padding.top -
                        MediaQuery.of(context).padding.bottom,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSizes.lg),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: AppSizes.md),
                        const Text(
                          AppStrings.stage4Title,
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: AppSizes.fontXl,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                          ),
                        ).animate().fadeIn(duration: 400.ms),

                        const SizedBox(height: AppSizes.lg),

                        // Result card
                        KidsCard(
                          borderColor: _ratingBorder,
                          bgColor: AppColors.cardWhite,
                          child: Column(
                            children: [
                              Text(
                                letter?.tamil ?? '',
                                style: const TextStyle(
                                  fontFamily: 'HindMadurai',
                                  fontSize: AppSizes.letterLg,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: AppSizes.sm),
                              StarDisplay(stars: _stars, size: AppSizes.starLg)
                                  .animate()
                                  .scale(
                                    begin: const Offset(0, 0),
                                    end: const Offset(1, 1),
                                    delay: 300.ms,
                                    duration: 600.ms,
                                    curve: Curves.elasticOut,
                                  ),
                              const SizedBox(height: AppSizes.md),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: AppSizes.md,
                                    vertical: AppSizes.sm),
                                decoration: BoxDecoration(
                                  color: _ratingColor.withValues(alpha: 0.15),
                                  borderRadius:
                                      BorderRadius.circular(AppSizes.radiusPill),
                                  border: Border.all(
                                      color: _ratingBorder, width: 2.5),
                                ),
                                child: Text(
                                  _rating,
                                  style: TextStyle(
                                    fontFamily: 'Nunito',
                                    fontSize: AppSizes.fontLg,
                                    fontWeight: FontWeight.w800,
                                    color: _ratingBorder,
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSizes.sm),
                              Text(
                                'Accuracy: ${_evaluatedAccuracy.round()}%',
                                style: const TextStyle(
                                  fontFamily: 'Nunito',
                                  fontSize: AppSizes.fontMd,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        )
                            .animate()
                            .scale(
                              begin: const Offset(0.7, 0.7),
                              end: const Offset(1, 1),
                              duration: 500.ms,
                              curve: Curves.elasticOut,
                            )
                            .fadeIn(),

                        const SizedBox(height: AppSizes.lg),

                        _buildNextButton(letter),
                        const SizedBox(height: AppSizes.sm),
                        KidsButton(
                          label: AppStrings.tryAgainBtn,
                          icon: Icons.replay_rounded,
                          onTap: () => context.goNamed(
                            'intro',
                            pathParameters: {'lessonId': widget.lessonId},
                          ),
                          color: AppColors.btnSecondary,
                          shadowColor: AppColors.borderBlue,
                          width: double.infinity,
                        ),
                        const SizedBox(height: AppSizes.sm),
                        KidsButton(
                          label: AppStrings.backHome,
                          icon: Icons.home_rounded,
                          onTap: () => context.goNamed('home'),
                          color: AppColors.btnSuccess,
                          shadowColor: AppColors.borderGreen,
                          width: double.infinity,
                        ),
                        const SizedBox(height: AppSizes.md),
                      ],
                    ),
                  ),
                ),
              ),

              // Confetti
              Align(
                alignment: Alignment.topCenter,
                child: ConfettiWidget(
                  confettiController: _confettiController,
                  blastDirectionality: BlastDirectionality.explosive,
                  numberOfParticles: 60,
                  colors: const [
                    AppColors.btnPrimary,
                    AppColors.btnSecondary,
                    AppColors.accentStar,
                    AppColors.btnSuccess,
                    AppColors.accentPurple,
                  ],
                  gravity: 0.25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNextButton(LetterEntity? letter) {
    if (letter == null) return const SizedBox.shrink();
    final moduleId = letter.moduleIndex == 0 ? 'uyir' : 'mei';
    final letters = ref.read(moduleLettersProvider(moduleId));
    final idx = letters.indexWhere((l) => l.id == letter.id);
    final hasNext = idx >= 0 && idx + 1 < letters.length;

    if (!hasNext) {
      return KidsButton(
        label: '🎉 Module Complete!',
        onTap: () => context.goNamed('modules'),
        color: AppColors.accentStar,
        shadowColor: AppColors.borderAmber,
        textColor: AppColors.textPrimary,
        width: double.infinity,
      );
    }

    final nextLetter = letters[idx + 1];
    return KidsButton(
      label: '${AppStrings.nextLetter}  ${nextLetter.tamil}',
      icon: Icons.arrow_forward_rounded,
      onTap: () => context.goNamed(
        'intro',
        pathParameters: {'lessonId': nextLetter.id},
      ),
      color: AppColors.btnPrimary,
      shadowColor: AppColors.borderRed,
      width: double.infinity,
    );
  }
}
