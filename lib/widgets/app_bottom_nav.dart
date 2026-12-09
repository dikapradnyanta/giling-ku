import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Navigasi bawah melayang (pill). Layar form tidak menampilkannya.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const items = <({String label, IconData icon})>[
    (label: 'Beranda', icon: Icons.home_rounded),
    (label: 'Petani', icon: Icons.groups_rounded),
    (label: 'Gabah', icon: Icons.grain_rounded),
    (label: 'Laporan', icon: Icons.bar_chart_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSizes.navHeight,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.nav,
      ),
      child: Row(
        children: [
          //shortcut: tab aktif butuh ruang untuk ikon + label, tab lain cukup ikon saja.
          for (var i = 0; i < items.length; i++)
            Expanded(
              flex: i == currentIndex ? 2 : 1,
              child: _NavItem(
                label: items[i].label,
                icon: items[i].icon,
                active: i == currentIndex,
                onTap: () => onTap(i),
              ),
            ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.onPrimary : AppColors.textSecondary;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.full),
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSizes.minTap),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          decoration: BoxDecoration(
            color: active ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 22),
              if (active) ...[
                const SizedBox(width: AppSpacing.xs),
                Text(
                  label,
                  maxLines: 1,
                  style: AppText.caption.copyWith(color: color),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
