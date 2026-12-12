import 'dart:ui';

import 'package:elsword_classico_app/features/guia_up/view/mapa/layout_mapa_guia.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class FundoMapaPainter extends CustomPainter {
  FundoMapaPainter({required this.layout, required this.coresRegioes});

  final LayoutMapaGuia layout;

  final List<Color> coresRegioes;

  static const double _espacoPontos = 26;
  static const double _tamanhoTraco = 9;
  static const double _espacoTraco = 9;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint ponto = Paint()..color = Colors.white.withOpacity(0.035);
    for (double y = _espacoPontos / 2; y < size.height; y += _espacoPontos) {
      for (double x = _espacoPontos / 2; x < size.width; x += _espacoPontos) {
        canvas.drawCircle(Offset(x, y), 1.2, ponto);
      }
    }

    for (int i = 0; i < layout.regioes.length; i++) {
      final RegiaoNoMapa regiao = layout.regioes[i];
      final Color cor = coresRegioes[i];
      final Rect faixa = Rect.fromLTRB(0, regiao.topo, size.width, regiao.base);
      canvas.drawRRect(
        RRect.fromRectAndRadius(faixa, const Radius.circular(28)),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [cor.withOpacity(0), cor.withOpacity(0.14), cor.withOpacity(0.10), cor.withOpacity(0)],
            stops: const [0, 0.15, 0.85, 1],
          ).createShader(faixa),
      );
    }

    canvas.drawPath(
      layout.caminho,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 22
        ..strokeCap = StrokeCap.round
        ..color = Colors.black.withOpacity(0.28),
    );
    canvas.drawPath(
      layout.caminho,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF2B2C4D),
    );

    final Paint traco = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withOpacity(0.22);
    for (final PathMetric metrica in layout.caminho.computeMetrics()) {
      for (double inicio = 0; inicio < metrica.length; inicio += _tamanhoTraco + _espacoTraco) {
        canvas.drawPath(metrica.extractPath(inicio, inicio + _tamanhoTraco), traco);
      }
    }
  }

  @override
  bool shouldRepaint(FundoMapaPainter oldDelegate) =>
      oldDelegate.layout.largura != layout.largura ||
      oldDelegate.layout.altura != layout.altura ||
      !listEquals(oldDelegate.coresRegioes, coresRegioes);
}

class TrilhaPercorridaPainter extends CustomPainter {
  TrilhaPercorridaPainter({required this.layout, required this.ponto});

  final LayoutMapaGuia layout;
  final double ponto;

  @override
  void paint(Canvas canvas, Size size) {
    final double comprimento = layout.comprimentoNoPonto(ponto);
    final Iterator<PathMetric> metricas = layout.caminho.computeMetrics().iterator;
    if (comprimento <= 0 || !metricas.moveNext()) return;
    final PathMetric metrica = metricas.current;
    final Path percorrido = metrica.extractPath(0, comprimento);

    canvas.drawPath(
      percorrido,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 18
        ..strokeCap = StrokeCap.round
        ..color = ThemeColor.dourado.withOpacity(0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawPath(
      percorrido,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFE6A3), ThemeColor.dourado, Color(0xFFFFB347)],
        ).createShader(Offset.zero & size),
    );

    final Tangent? ponta = metrica.getTangentForOffset(comprimento);
    if (ponta == null) return;
    canvas.drawCircle(
      ponta.position,
      18,
      Paint()
        ..color = ThemeColor.dourado.withOpacity(0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    canvas.drawCircle(ponta.position, 7, Paint()..color = Colors.white);
    canvas.drawCircle(
      ponta.position,
      7,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = ThemeColor.dourado,
    );
  }

  @override
  bool shouldRepaint(TrilhaPercorridaPainter oldDelegate) =>
      oldDelegate.ponto != ponto || oldDelegate.layout.largura != layout.largura;
}
