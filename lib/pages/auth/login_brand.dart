import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

/// The company logo and name beside the sign-in form.
class LoginBrand extends StatelessWidget {
  const LoginBrand({super.key, this.logoSize = 300});

  final double logoSize;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        Image.asset(
          'assets/logo_mark.png',
          width: logoSize,
          height: logoSize,
          filterQuality: FilterQuality.medium,
        ),
        const Text(
          'شركة إياد إنجنير للمقاولات والتوريدات',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppColors.goldLight,
          ),
        ),
      ],
    );
  }
}
