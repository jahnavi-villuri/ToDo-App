import 'package:flutter/material.dart';
import 'package:todo/core/theme/app_colors.dart';

/// Centered loading indicator styled with the muted rose primary color.
class AppLoader extends StatelessWidget {
  const AppLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
      ),
    );
  }
}
