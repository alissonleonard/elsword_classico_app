import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';

class CarregandoBosses extends StatelessWidget {
  const CarregandoBosses({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(color: ThemeColor.dourado),
    );
  }
}
