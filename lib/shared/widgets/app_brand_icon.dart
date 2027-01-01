import 'package:flutter/widgets.dart';

class AppBrandIcon extends StatelessWidget {
  final double size;

  const AppBrandIcon({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'branding/bewerbung_studio_icon.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      excludeFromSemantics: true,
    );
  }
}
