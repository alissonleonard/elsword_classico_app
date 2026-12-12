import 'package:elsword_classico_app/features/guia_up/view/guia_up_visual.dart';
import 'package:elsword_classico_app/models/guia_up.dart';
import 'package:elsword_classico_app/themes/app_radius.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';

class EmblemaRegiaoGuia extends StatelessWidget {
  const EmblemaRegiaoGuia({super.key, required this.regiao, required this.alcancada});

  final RegiaoGuia regiao;
  final bool alcancada;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Color cor = regiao.cor;
    final int quantidade = regiao.etapas.length;
    final String faixa = regiao.etapas.isEmpty
        ? ''
        : 'Nv. ${regiao.etapas.first.nivelMinimo}–${regiao.etapas.last.nivelMaximo} · '
            '$quantidade ${quantidade == 1 ? 'etapa' : 'etapas'}';

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.6, end: 1),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutBack,
      builder: (context, escala, child) => Transform.scale(scale: escala, child: child),
      child: AnimatedOpacity(
        opacity: alcancada ? 1 : 0.5,
        duration: const Duration(milliseconds: 400),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          padding: const EdgeInsets.fromLTRB(AppSpacing.xs, AppSpacing.xs, AppSpacing.sm, AppSpacing.xs),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color.lerp(cor, Colors.black, 0.25)!, Color.lerp(cor, Colors.black, 0.6)!],
            ),
            border: Border.all(color: cor.withOpacity(0.9), width: 1.5),
            boxShadow: [
              if (alcancada) BoxShadow(color: cor.withOpacity(0.45), blurRadius: 20, spreadRadius: 1),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.16)),
                child: Icon(regiao.icone, color: Colors.white, size: 22),
              ),
              const SizedBox(width: AppSpacing.xs),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    regiao.nome.toUpperCase(),
                    style: textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                    ),
                  ),
                  if (faixa.isNotEmpty)
                    Text(faixa, style: textTheme.bodySmall?.copyWith(color: ThemeColor.textoSecundario)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
