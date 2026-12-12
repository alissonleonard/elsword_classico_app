import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';

class ChegadaMapaGuia extends StatelessWidget {
  const ChegadaMapaGuia({super.key, required this.nivelMaximo, required this.alcancada});

  final int nivelMaximo;
  final bool alcancada;

  static const Duration _duracao = Duration(milliseconds: 450);

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedScale(
          scale: alcancada ? 1.15 : 1,
          duration: _duracao,
          curve: Curves.easeOutBack,
          child: AnimatedContainer(
            duration: _duracao,
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: alcancada
                    ? const [Color(0xFFFFF0C2), ThemeColor.dourado]
                    : const [ThemeColor.superficie, ThemeColor.fundo],
              ),
              border: Border.all(color: ThemeColor.dourado.withOpacity(alcancada ? 1 : 0.5), width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: ThemeColor.dourado.withOpacity(alcancada ? 0.75 : 0.15),
                  blurRadius: alcancada ? 30 : 12,
                  spreadRadius: alcancada ? 4 : 0,
                ),
              ],
            ),
            child: Icon(
              Icons.emoji_events,
              size: 40,
              color: alcancada ? ThemeColor.fundo : ThemeColor.dourado.withOpacity(0.6),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'NÍVEL $nivelMaximo',
          style: textTheme.titleMedium?.copyWith(
            color: ThemeColor.dourado,
            fontWeight: FontWeight.w800,
            letterSpacing: 3,
          ),
        ),
        Text(
          alcancada ? 'Guia completo!' : 'Fim do guia',
          style: textTheme.bodySmall?.copyWith(color: ThemeColor.textoSecundario),
        ),
      ],
    );
  }
}
