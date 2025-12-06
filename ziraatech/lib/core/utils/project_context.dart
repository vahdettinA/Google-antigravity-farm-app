import 'package:flutter/material.dart';

extension ProjectContext on BuildContext {
  void navigateTo(Widget page) {
    Navigator.push(this, MaterialPageRoute(builder: (_) => page));
  }

  void navigateRemoveUntil(Widget page) {
    Navigator.pushAndRemoveUntil(
      this,
      MaterialPageRoute(builder: (_) => page),
      (Route<dynamic> route) => false,
    );
  }

  void navigatePop() {
    Navigator.pop(this);
  }

  Size get size => MediaQuery.sizeOf(this);
  double get h => MediaQuery.sizeOf(this).height;
  double get w => MediaQuery.sizeOf(this).width;
}
