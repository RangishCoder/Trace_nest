import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_sizes.dart';
import '../../providers/progress_provider.dart';
import '../../widgets/kids_widgets.dart';

class ModuleSelectScreen extends ConsumerWidget {
  const ModuleSelectScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modules = ref.watch(modulesProvider);

    return Scaffold(
      backgroundColor: AppColors.bgModules,
      appBar: AppBar(
        backgroundColor: AppColors.bgModules,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.goNamed('home'),
        ),
        title: const Text(
          AppStrings.chooseModule,
          style: TextStyle(
              fontFamily: 'Nunito',
              fontWeight: FontWeight.w900,
              fontSize: AppSizes.fontLg),
        ),
      ),
      body: KidsBackground(
        bgColor: AppColors.bgModules,
        shapeColor: AppColors.btnSecondary,
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.md),
          child: ListView.separated(
            itemCount: modules.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSizes.md),
            itemBuilder: (context, i) {
              final module = modules[i];
              final color =
                  AppColors.moduleColors[i % AppColors.moduleColors.length];
              final border =
                  AppColors.moduleBorders[i % AppColors.moduleBorders.length];
              final isLocked = !module.isImplemented;

              return KidsCard(
                borderColor: isLocked ? AppColors.locked : border,
                bgColor: isLocked ? AppColors.lockedBg : AppColors.cardWhite,
                onTap: isLocked
                    ? null
                    : () => context.goNamed(
                          'lessons',
                          pathParameters: {'moduleId': module.id},
                        ),
                child: Row(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: isLocked ? AppColors.locked : color,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          isLocked ? '🔒' : module.emoji,
                          style: const TextStyle(fontSize: 30),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSizes.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            module.name,
                            style: TextStyle(
                              fontFamily: 'HindMadurai',
                              fontSize: AppSizes.fontLg,
                              fontWeight: FontWeight.w700,
                              color: isLocked
                                  ? AppColors.locked
                                  : AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            isLocked ? AppStrings.comingSoon : module.subtitle,
                            style: TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: AppSizes.fontSm,
                              fontWeight: FontWeight.w600,
                              color: isLocked
                                  ? AppColors.locked
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!isLocked)
                      Icon(Icons.arrow_forward_ios_rounded,
                          color: border, size: AppSizes.iconSm),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
