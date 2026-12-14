import 'package:flutter/material.dart';

class MainOpenImage extends StatelessWidget {
  final String imageName;
  const MainOpenImage({required this.imageName});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 44.0, bottom: 32),
      child: Image(
        height: 165,
        width: 165,
        image: AssetImage(imageName),
      ),
    );
  }
}
