import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Avatar operator: foto dari Stitch (assets/images/avatar_operator.jpg).
class OperatorAvatar extends StatelessWidget {
  const OperatorAvatar({super.key, this.size = AppSizes.avatar});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.border),
      ),
      child: Image.asset(
        'assets/images/avatar_operator.jpg',
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) => Container(
          color: AppColors.primarySoft,
          alignment: Alignment.center,
          child: Icon(
            Icons.person_rounded,
            color: AppColors.primary,
            size: size * 0.55,
          ),
        ),
      ),
    );
  }
}
