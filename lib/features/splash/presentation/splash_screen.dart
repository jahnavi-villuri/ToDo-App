import 'package:flutter/material.dart';
import 'package:todo/core/constants/app_constants.dart';
import 'package:todo/core/theme/app_colors.dart';
import 'package:todo/core/theme/app_text_styles.dart';
import 'package:todo/shared/widgets/app_loader.dart';

/// Initial launch screen displayed while observing authentication state.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.spacingXl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(AppConstants.radiusLg),
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 40,
                    color: AppColors.onPrimary,
                  ),
                ),
                const SizedBox(height: AppConstants.spacingLg),
                const Text(
                  AppConstants.appName,
                  style: AppTextStyles.screenHeading,
                ),
                const SizedBox(height: AppConstants.spacingSm),
                const Text(
                  AppConstants.appTagline,
                  style: AppTextStyles.metadata,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppConstants.spacingXl),
                const AppLoader(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
