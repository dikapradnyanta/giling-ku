import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Satu item key-value untuk [InfoGrid].
class InfoItem {
  const InfoItem(this.label, this.value, {this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;
}

/// Baris label kecil + nilai, untuk daftar rincian key-value.
class InfoRow extends StatelessWidget {
  const InfoRow({
    super.key,
    required this.label,
    required this.value,
    this.valueStyle,
    this.divided = false,
  });

  final String label;
  final String value;
  final TextStyle? valueStyle;
  final bool divided;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: divided
          ? const EdgeInsets.only(top: AppSpacing.sm)
          : EdgeInsets.zero,
      decoration: divided
          ? const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            )
          : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: AppText.caption)),
          const SizedBox(width: AppSpacing.md),
          Text(
            value,
            textAlign: TextAlign.right,
            style: valueStyle ?? AppText.body,
          ),
        ],
      ),
    );
  }
}

/// Dua kolom key-value (kiri label, kanan nilai rata kanan).
class InfoGrid extends StatelessWidget {
  const InfoGrid({super.key, required this.items});

  final List<InfoItem> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < items.length; i++)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text(items[i].label, style: AppText.caption)),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  items[i].value,
                  textAlign: TextAlign.right,
                  style: AppText.body.copyWith(color: items[i].valueColor),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
