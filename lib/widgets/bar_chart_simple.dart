import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Grafik batang sederhana (hasil beras 7 hari terakhir).
class BarChartSimple extends StatelessWidget {
  const BarChartSimple({super.key, required this.values});

  /// Nilai per hari, urut dari hari paling lama.
  final List<double> values;

  static const _labels = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

  @override
  Widget build(BuildContext context) {
    final maks = values.isEmpty ? 1.0 : values.reduce((a, b) => a > b ? a : b);
    final tinggiMaks = 112.0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < values.length; i++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    values[i].round().toString(),
                    style: AppText.caption.copyWith(
                      color: i == values.length - 1
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Container(
                    height: (maks == 0 ? 0 : values[i] / maks * tinggiMaks) + 8,
                    decoration: BoxDecoration(
                      color: i == values.length - 1
                          ? AppColors.primary
                          : AppColors.primarySoft,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(AppRadius.sm),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _labels[i % _labels.length],
                    style: AppText.caption.copyWith(
                      color: i == values.length - 1
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
