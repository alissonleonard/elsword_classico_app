import 'dart:math' as math;

import 'package:elsword_classico_app/features/abertura/view/fase_abertura.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';

class AberturaPainter extends CustomPainter {
  AberturaPainter({required this.progresso, required this.centro});

  final double progresso;

  final Offset centro;

  static const Color _roxo = Color(0xFF3A2F86);
  static const Color _ciano = Color(0xFF7FE9FF);
  static const int _quantidadeBrasas = 36;
  static const int _quantidadeRaios = 12;

  @override
  void paint(Canvas canvas, Size size) {
    final double t = progresso;
    final double alcance = size.longestSide;

    final double aura = faseAbertura(t, 0.08, 0.5, Curves.easeOut);
    if (aura > 0) {
      final double raio = alcance * (0.3 + 0.25 * aura);
      canvas.drawCircle(
        centro,
        raio,
        Paint()
          ..shader = RadialGradient(
            colors: [_roxo.withOpacity(0.6 * aura), _roxo.withOpacity(0)],
          ).createShader(Rect.fromCircle(center: centro, radius: raio)),
      );
    }

    final double raios = faseAbertura(t, 0.15, 0.5);
    if (raios > 0) {
      final double comprimento = alcance * 0.7;
      final Paint pintura = Paint()
        ..shader = RadialGradient(
          colors: [ThemeColor.dourado.withOpacity(0.14 * raios), ThemeColor.dourado.withOpacity(0)],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: comprimento));
      canvas.save();
      canvas.translate(centro.dx, centro.dy);
      canvas.rotate(t * 0.9);
      for (int i = 0; i < _quantidadeRaios; i++) {
        final double angulo = i * 2 * math.pi / _quantidadeRaios;
        canvas.drawPath(
          Path()
            ..moveTo(0, 0)
            ..lineTo(math.cos(angulo - 0.07) * comprimento, math.sin(angulo - 0.07) * comprimento)
            ..lineTo(math.cos(angulo + 0.07) * comprimento, math.sin(angulo + 0.07) * comprimento)
            ..close(),
          pintura,
        );
      }
      canvas.restore();
    }

    final double corte = faseAbertura(t, 0, 0.16, Curves.easeOutCubic);
    final double corteSome = 1 - faseAbertura(t, 0.18, 0.32);
    if (corte > 0 && corteSome > 0) {
      final Rect faixa = Rect.fromCenter(center: centro, width: size.width * 0.9 * corte, height: 3);
      final Shader brilho = LinearGradient(
        colors: [
          ThemeColor.dourado.withOpacity(0),
          ThemeColor.dourado.withOpacity(corteSome),
          Colors.white.withOpacity(corteSome),
          ThemeColor.dourado.withOpacity(corteSome),
          ThemeColor.dourado.withOpacity(0),
        ],
      ).createShader(faixa);
      canvas.drawRect(
        faixa.inflate(6),
        Paint()
          ..shader = brilho
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
      canvas.drawRect(faixa, Paint()..shader = brilho);
    }

    _anel(canvas, faseAbertura(t, 0.16, 0.5, Curves.easeOutCubic), ThemeColor.dourado, 240);
    _anel(canvas, faseAbertura(t, 0.24, 0.62, Curves.easeOutCubic), _ciano, 300);

    final double brasas = faseAbertura(t, 0.05, 0.3);
    if (brasas > 0) {
      for (int i = 0; i < _quantidadeBrasas; i++) {
        final double velocidade = 0.35 + _aleatorio(i, 2) * 0.6;
        final double subida = (_aleatorio(i, 3) + t * velocidade * 1.4) % 1.0;
        final double y = size.height * (1.05 - subida * 1.15);
        final double x = _aleatorio(i, 1) * size.width + math.sin(t * 7 + i) * 12 * _aleatorio(i, 4);
        final double raio = 1.2 + _aleatorio(i, 5) * 2.4;
        final double opacidade =
            brasas * (0.35 + 0.65 * _aleatorio(i, 6)) * math.min(1.0, math.max(0.0, y) / (size.height * 0.3));
        if (opacidade <= 0) continue;
        final Color cor = i % 3 == 0 ? _ciano : ThemeColor.dourado;
        canvas.drawCircle(
          Offset(x, y),
          raio * 3,
          Paint()
            ..color = cor.withOpacity(opacidade * 0.35)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
        );
        canvas.drawCircle(Offset(x, y), raio, Paint()..color = cor.withOpacity(opacidade));
      }
    }

    final Rect tela = Offset.zero & size;
    canvas.drawRect(
      tela,
      Paint()
        ..shader = RadialGradient(
          center: Alignment(0, (centro.dy / size.height) * 2 - 1),
          radius: 1.1,
          colors: [Colors.black.withOpacity(0), Colors.black.withOpacity(0.6)],
          stops: const [0.5, 1],
        ).createShader(tela),
    );
  }

  void _anel(Canvas canvas, double fase, Color cor, double alcance) {
    if (fase <= 0 || fase >= 1) return;
    canvas.drawCircle(
      centro,
      70 + alcance * fase,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5 + 3.5 * (1 - fase)
        ..color = cor.withOpacity(0.85 * (1 - fase)),
    );
  }

  static double _aleatorio(int indice, int semente) {
    final double valor = math.sin(indice * 12.9898 + semente * 78.233) * 43758.5453;
    return (valor - valor.floorToDouble()).abs();
  }

  @override
  bool shouldRepaint(AberturaPainter oldDelegate) => oldDelegate.progresso != progresso || oldDelegate.centro != centro;
}
