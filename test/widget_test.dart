import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fyp_management_system/themes/app_theme.dart';

void main() {
  test('App theme builds without error', () {
    expect(AppTheme.light.useMaterial3, isTrue);
    expect(AppTheme.dark.brightness, Brightness.dark);
  });
}
