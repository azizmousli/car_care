import 'package:flutter/material.dart';

class PhoneFrame extends StatelessWidget {
  const PhoneFrame({
    super.key,
    required this.child,
    required this.width,
    this.expandChild = false,
  });

  final Widget child;
  final double width;
  final bool expandChild;

  @override
  Widget build(BuildContext context) {
    final radius = width * 0.16;
    final screen = expandChild
        ? Expanded(child: child)
        : Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.topCenter,
              child: SizedBox(width: 150, child: child),
            ),
          );

    return Container(
      width: width,
      height: width * 1.78,
      padding: EdgeInsets.all(width * 0.045),
      decoration: BoxDecoration(
        color: const Color(0xFF16325F),
        borderRadius: BorderRadius.circular(radius),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2A143A73),
            blurRadius: 26,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius * 0.72),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius * 0.72),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              width * 0.055,
              width * 0.045,
              width * 0.055,
              width * 0.05,
            ),
            child: Column(
              children: [
                Container(
                  width: width * 0.28,
                  height: width * 0.034,
                  decoration: BoxDecoration(
                    color: const Color(0xFF16325F),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                SizedBox(height: width * 0.035),
                screen,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
