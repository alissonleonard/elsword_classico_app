import 'package:elsword_classico_app/features/conjuntos/view/categoria_conjunto_visual.dart';
import 'package:elsword_classico_app/features/conjuntos/view/components/status_peca.dart';
import 'package:elsword_classico_app/features/perfil_personagem/utilities/catalogo_pecas.dart';
import 'package:elsword_classico_app/shared_view/icone_peca.dart';
import 'package:elsword_classico_app/shared_view/selo.dart';
import 'package:elsword_classico_app/themes/app_icon_size.dart';
import 'package:elsword_classico_app/themes/app_radius.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';

class EscolhaPecaPage extends StatelessWidget {
  const EscolhaPecaPage({super.key, required this.encaixe, required this.opcoes, this.selecionada});

  final String encaixe;
  final List<PecaCatalogo> opcoes;
  final PecaCatalogo? selecionada;

  static Route<PecaCatalogo> route({
    required String encaixe,
    required List<PecaCatalogo> opcoes,
    PecaCatalogo? selecionada,
  }) {
    return MaterialPageRoute<PecaCatalogo>(
      builder: (_) => EscolhaPecaPage(encaixe: encaixe, opcoes: opcoes, selecionada: selecionada),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(encaixe)),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.xs, AppSpacing.sm, AppSpacing.lg),
        itemCount: opcoes.length,
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.xs),
        itemBuilder: (_, indice) => CardOpcaoPeca(peca: opcoes[indice], selecionada: opcoes[indice] == selecionada),
      ),
    );
  }
}

class CardOpcaoPeca extends StatelessWidget {
  const CardOpcaoPeca({super.key, required this.peca, required this.selecionada});

  final PecaCatalogo peca;
  final bool selecionada;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Card(
      color: ThemeColor.superficie,
      shape: selecionada
          ? RoundedRectangleBorder(
              side: const BorderSide(color: ThemeColor.dourado, width: 2),
              borderRadius: BorderRadius.circular(AppRadius.md),
            )
          : null,
      child: InkWell(
        onTap: () => Navigator.of(context).pop(peca),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconePeca(tipo: peca.peca.tipoPeca, tamanho: AppIconSize.xl),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(peca.peca.nome, style: textTheme.titleMedium?.copyWith(color: ThemeColor.texto)),
                        const SizedBox(height: AppSpacing.ss),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.ss,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              peca.conjunto.nome,
                              style: textTheme.bodyMedium?.copyWith(color: ThemeColor.textoSecundario),
                            ),
                            Selo(texto: peca.conjunto.categoria.rotulo, cor: peca.conjunto.categoria.cor),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (selecionada) ...[
                    const SizedBox(width: AppSpacing.xs),
                    const Icon(Icons.check_circle, color: ThemeColor.dourado, size: AppIconSize.md),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              StatusPeca(status: peca.peca.status),
            ],
          ),
        ),
      ),
    );
  }
}
