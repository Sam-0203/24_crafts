import 'package:flutter/material.dart';

class AppLoadbar extends StatelessWidget {
  late final double strokeWidth;
  late final Color backgroundColor;
  late final Color? color;
  late final double size;

  const AppProgress({
    super.key,
    this.strokeWidth = 8.0,
    this.backgroundColor = Colors.amber,
    this.color,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        height: size,
        width: size,
        child: CircularProgressIndicator(
          strokeWidth: strokeWidth,
          backgroundColor: backgroundColor,
          color: color,
        ),
      ),
    );
  }
}
