import 'package:flutter/material.dart';

import 'package:projet_flutter/core/theme/app_colors.dart';

class PageDots extends StatelessWidget {
  const PageDots({
    super.key,
    required this.count,
    required this.index,
    required this.onDark,
    this.onSelect,
  });

  final int count;
  final int index;
  final bool onDark;
  final ValueChanged<int>? onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final active = i == index;
        return GestureDetector(
          onTap: onSelect == null ? null : () => onSelect!(i),
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              width: active ? 22 : 7,
              height: 7,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: active
                    ? (onDark ? const Color(0xFF6AABFF) : AppColors.blue)
                    : (onDark
                          ? Colors.white.withValues(alpha: 0.28)
                          : const Color(0xFFD3E0EE)),
              ),
            ),
          ),
        );
      }),
    );
  }
}
