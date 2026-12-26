import 'package:flutter/material.dart';
import '../theme/r7_theme.dart';

enum R7ToastTone { success, error, info }

void showR7Toast(
  BuildContext context,
  String message, {
  R7ToastTone tone = R7ToastTone.info,
}) {
  final color = switch (tone) {
    R7ToastTone.success => R7Colors.addToCartGreen,
    R7ToastTone.error => R7Colors.brandRed,
    R7ToastTone.info => R7Colors.night,
  };
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: R7Colors.pureWhite,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        duration: const Duration(milliseconds: 2600),
      ),
    );
}
