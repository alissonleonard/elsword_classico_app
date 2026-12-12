import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';

class TopicoConjunto extends StatelessWidget {
  const TopicoConjunto({super.key, required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: AppSpacing.xs, right: AppSpacing.xs),
            child: Icon(Icons.circle, color: ThemeColor.dourado, size: 6),
          ),
          Expanded(
            child: Text(
              texto,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: ThemeColor.texto),
            ),
          ),
        ],
      ),
    );
  }
}
