import 'package:flutter/material.dart';

/// مفتاح ثابت حتى لا يُعاد بناء الـ Navigator عند تغيير الثيم.
class AppNavigator {
  AppNavigator._();

  static final GlobalKey<NavigatorState> key = GlobalKey<NavigatorState>();

  static void popToRoot() {
    key.currentState?.popUntil((route) => route.isFirst);
  }
}
