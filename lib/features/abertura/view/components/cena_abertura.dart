import 'dart:ui';

import 'package:elsword_classico_app/features/abertura/view/fase_abertura.dart';
import 'package:elsword_classico_app/features/abertura/view/pintor_abertura.dart';
import 'package:elsword_classico_app/shared_view/marca_app.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';

class CenaAbertura extends StatelessWidget {
  const CenaAbertura({super.key, required this.progresso});

  final double progresso;

  static const double _tamanhoEmblema = 196;

  @override
  Widget build(BuildContext context) {
    final double t = progresso;
    final double surgir = faseAbertura(t, 0.10, 0.42, Curves.easeOutBack);
    final double opacidadeEmblema = faseAbertura(t, 0.10, 0.24);
    final double reflexo = faseAbertura(t, 0.32, 0.6, Curves.easeInOut);
    final double titulo = faseAbertura(t, 0.38, 0.62, Curves.easeOutCubic);
    final double subtitulo = faseAbertura(t, 0.5, 0.7, Curves.easeOutCubic);
    final double linha = faseAbertura(t, 0.56, 0.76, Curves.easeOutCubic);
    final double lema = faseAbertura(t, 0.64, 0.82);
    final double dica = faseAbertura(t, 0.35, 0.5) * (1 - faseAbertura(t, 0.9, 1));
    final TextTheme textTheme = Theme.of(context).textTheme;

    return LayoutBuilder(
      builder: (context, restricoes) {
        final Offset centro = Offset(restricoes.maxWidth / 2, restricoes.maxHeight * 0.38);

        return Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(painter: AberturaPainter(progresso: t, centro: centro)),
            ),
            Positioned(
              left: centro.dx - _tamanhoEmblema / 2,
              top: centro.dy - _tamanhoEmblema / 2,
              width: _tamanhoEmblema,
              height: _tamanhoEmblema,
              child: Opacity(
                opacity: opacidadeEmblema,
                child: Transform.scale(
                  scale: 0.4 + 0.6 * surgir,
                  child: ReflexoAbertura(
                    posicao: reflexo,
                    child: const EmblemaApp(tamanho: _tamanhoEmblema),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: centro.dy + _tamanhoEmblema / 2 + 16,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Opacity(
                    opacity: titulo,
                    child: TituloMarca(tamanho: 42, espacamento: lerpDouble(28, 7, titulo)!),
                  ),
                  const SizedBox(height: 6),
                  Opacity(
                    opacity: subtitulo,
                    child: Transform.translate(
                      offset: Offset(0, (1 - subtitulo) * 16),
                      child: const SubtituloMarca(tamanho: 17),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    width: 170 * linha,
                    height: 1.5,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          ThemeColor.dourado.withOpacity(0),
                          ThemeColor.dourado,
                          ThemeColor.dourado.withOpacity(0),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Opacity(
                    opacity: lema,
                    child: Text(
                      'GUIA DO SERVIDOR',
                      style: textTheme.labelLarge?.copyWith(color: ThemeColor.textoSecundario, letterSpacing: 5),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 40,
              child: Opacity(
                opacity: dica * 0.55,
                child: Text(
                  'toque para pular',
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall?.copyWith(color: ThemeColor.textoSecundario),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class ReflexoAbertura extends StatelessWidget {
  const ReflexoAbertura({super.key, required this.posicao, required this.child});

  final double posicao;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final double meio = -0.3 + 1.6 * posicao;
    return ShaderMask(
      blendMode: BlendMode.srcATop,
      shaderCallback: (area) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.white.withOpacity(0), Colors.white.withOpacity(0.7), Colors.white.withOpacity(0)],
        stops: [(meio - 0.12).clamp(0.0, 1.0), meio.clamp(0.0, 1.0), (meio + 0.12).clamp(0.0, 1.0)],
      ).createShader(area),
      child: child,
    );
  }
}
