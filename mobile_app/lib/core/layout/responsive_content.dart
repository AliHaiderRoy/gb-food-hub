import 'package:flutter/material.dart';

class ResponsiveContent extends StatelessWidget {
  const ResponsiveContent({required this.child, this.maxWidth = 720, super.key});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

double responsiveCardWidth(BuildContext context, {double fraction = 0.78}) {
  final width = MediaQuery.sizeOf(context).width;
  if (width >= 900) return 340;
  if (width >= 600) return 300;
  return width * fraction;
}
