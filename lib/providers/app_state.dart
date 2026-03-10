import 'package:flutter/material.dart';

class AppState extends ChangeNotifier {
  // Simple app state that can be expanded later
  int _selectedIndex = 0;

  int get selectedIndex => _selectedIndex;

  void setIndex(int index) {
    _selectedIndex = index;
    notifyListeners();
  }
}