// lib/state/home_tabs.dart
// Indeks tab aktif untuk 4 layar utama (dipakai HomeShell).
import 'package:flutter/foundation.dart';

class HomeTabs extends ChangeNotifier {
  int _index = 0;

  int get index => _index;

  void goto(int i) {
    if (i == _index) return;
    _index = i;
    notifyListeners();
  }
}
