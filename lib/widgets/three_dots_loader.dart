import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class ThreeDotsLoader extends StatelessWidget {
  final Color color;
  final double size;

  const ThreeDotsLoader({
    super.key,
    required this.color,
    this.size = 8.0,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: List.generate(3, (index) {
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ).animate(onPlay: (controller) => controller.repeat())
           .slideY(
              begin: 0.25,
              end: -0.25,
              duration: 300.ms,
              curve: Curves.easeInOutSine,
              delay: (index * 150).ms,
           )
           .then()
           .slideY(
              begin: -0.25,
              end: 0.25,
              duration: 300.ms,
              curve: Curves.easeInOutSine,
           );
        }),
      ),
    );
  }
}
