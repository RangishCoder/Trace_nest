import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_sizes.dart';
import '../../providers/progress_provider.dart';
import '../../widgets/kids_button.dart';
import '../../widgets/kids_widgets.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    final notifier = ref.read(progressProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.bgSettings,
      appBar: AppBar(
        backgroundColor: AppColors.bgSettings,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.goNamed('home'),
        ),
        title: const Text(
          AppStrings.settingsTitle,
          style: TextStyle(
              fontFamily: 'Nunito',
              fontWeight: FontWeight.w900,
              fontSize: AppSizes.fontLg),
        ),
      ),
      body: KidsBackground(
        bgColor: AppColors.bgSettings,
        shapeColor: AppColors.btnWarning,
        child: ListView(
          padding: const EdgeInsets.all(AppSizes.md),
          children: [
            _SettingsTile(
              emoji: '🔊',
              label: AppStrings.sound,
              value: progress.soundEnabled,
              onChanged: (_) => notifier.toggleSound(),
              borderColor: AppColors.borderBlue,
            ),

            const SizedBox(height: AppSizes.sm),

            _SettingsTile(
              emoji: '✨',
              label: AppStrings.animations,
              value: progress.animationsEnabled,
              onChanged: (_) => notifier.toggleAnimations(),
              borderColor: AppColors.borderPurple,
            ),

            const SizedBox(height: AppSizes.sm),

            _SettingsTile(
              emoji: '🔤',
              label: AppStrings.largeFont,
              value: progress.largeFontEnabled,
              onChanged: (_) => notifier.toggleLargeFont(),
              borderColor: AppColors.borderGreen,
            ),

            const SizedBox(height: AppSizes.xl),

            KidsButton(
              label: AppStrings.resetProgress,
              icon: Icons.delete_forever_rounded,
              onTap: () => _confirmReset(context, notifier),
              color: AppColors.btnPrimary,
              shadowColor: AppColors.borderRed,
              width: double.infinity,
            ),

            const SizedBox(height: AppSizes.md),

            const Center(
              child: Text(
                'TraceNest v1.0.0\nMade with ❤️ for kids learning Tamil',
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: AppSizes.fontXs,
                  color: AppColors.textLight,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmReset(
      BuildContext context, ProgressNotifier notifier) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusMd)),
        title: const Text(
          '😮 Reset Progress?',
          style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800),
        ),
        content: const Text(
          AppStrings.resetConfirm,
          style: TextStyle(fontFamily: 'Nunito'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(AppStrings.cancel,
                style: TextStyle(fontFamily: 'Nunito')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style:
                ElevatedButton.styleFrom(backgroundColor: AppColors.btnPrimary),
            child: const Text(AppStrings.confirm,
                style: TextStyle(fontFamily: 'Nunito')),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await notifier.resetProgress();
    }
  }
}

class _SettingsTile extends StatelessWidget {
  final String emoji;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color borderColor;

  const _SettingsTile({
    required this.emoji,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return KidsCard(
      borderColor: borderColor,
      bgColor: AppColors.cardWhite,
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 32)),
          const SizedBox(width: AppSizes.md),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontSize: AppSizes.fontMd,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.btnPrimary,
            activeTrackColor: AppColors.btnPrimary.withValues(alpha: 0.5),
          ),
        ],
      ),
    );
  }
}
