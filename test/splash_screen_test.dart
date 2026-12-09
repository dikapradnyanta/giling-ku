import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gilingku/screens/splash_screen.dart';

void main() {
  testWidgets('Splash menunggu data siap lalu menciongir akhir transisi', (
    tester,
  ) async {
    var selesai = false;

    await tester.pumpWidget(
      MaterialApp(
        home: SplashScreen(siap: false, onSelesai: () => selesai = true),
      ),
    );
    expect(find.text('Memuat data penggilingan...'), findsOneWidget);
    expect(selesai, isFalse);

    // Data siap, tapi splash minimal 1,2 detik.
    await tester.pumpWidget(
      MaterialApp(
        home: SplashScreen(siap: true, onSelesai: () => selesai = true),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1300));
    expect(selesai, isFalse);

    // Transisi tahap 2 berjalan lalu memberi tahu layar berikutnya.
    await tester.pump(const Duration(milliseconds: 1300));
    expect(selesai, isTrue);
  });
}
