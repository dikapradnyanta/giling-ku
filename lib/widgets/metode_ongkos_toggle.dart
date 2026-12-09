import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Pemilih metode ongkos giling (Uang / Natura) — dua tombol bergaya segmented.
class MetodeOngkosToggle extends StatelessWidget {
  const MetodeOngkosToggle({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final int value;
  final ValueChanged<int> onChanged;

  static const _items = [
    (label: 'Bayar Uang', sub: 'Rp 500 / kg'),
    (label: 'Bayar Natura', sub: '10% Beras'),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < _items.length; i++) ...[
          Expanded(
            child: InkWell(
              onTap: () => onChanged(i),
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: Container(
                constraints: const BoxConstraints(minHeight: AppSizes.minTap),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: value == i ? AppColors.primary : AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: value == i ? AppColors.primary : AppColors.border,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _items[i].label,
                      style: AppText.caption.copyWith(
                        color: value == i
                            ? AppColors.onPrimary
                            : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      _items[i].sub,
                      style: AppText.caption.copyWith(
                        color: value == i
                            ? AppColors.onPrimary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (i < _items.length - 1) const SizedBox(width: AppSpacing.sm),
        ],
      ],
    );
  }
}
