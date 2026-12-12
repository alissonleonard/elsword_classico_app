import 'package:flutter/animation.dart';

double faseAbertura(double progresso, double inicio, double fim, [Curve curva = Curves.linear]) {
  return curva.transform(((progresso - inicio) / (fim - inicio)).clamp(0.0, 1.0));
}
