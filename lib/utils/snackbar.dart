import 'package:flutter/material.dart';

void showCustomSnackBar(BuildContext context, String message) {
  if (!context.mounted) return;

  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    backgroundColor: const Color.fromARGB(255, 136, 119, 12),
    behavior: SnackBarBehavior.floating,
    content: Text(message),
  ));
}
