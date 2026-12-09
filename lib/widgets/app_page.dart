import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Kerangka halaman daftar (tab utama): header + konten bergulir.
/// Semua layar utama memakai widget ini supaya jarak dan gaya seragam.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.header,
    required this.children,
    this.controller,
  });

  /// Header layar, biasanya [AppScreenHeader].
  final Widget header;

  /// Isi halaman, sudah dibungkus jarak antar bagian.
  final List<Widget> children;

  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    return ListView(
      controller: controller,
      padding: const EdgeInsets.only(bottom: AppSizes.contentBottom),
      children: [
        header,
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.screenPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const SizedBox(height: AppSizes.sectionGap),
                children[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Jarak antar kartu di dalam satu bagian.
class CardList extends StatelessWidget {
  const CardList({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSizes.cardGap),
          children[i],
        ],
      ],
    );
  }
}
