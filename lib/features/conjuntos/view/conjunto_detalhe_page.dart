import 'package:elsword_classico_app/features/conjuntos/view/components/bloco_bonus_conjunto.dart';
import 'package:elsword_classico_app/features/conjuntos/view/components/cabecalho_conjunto_detalhe.dart';
import 'package:elsword_classico_app/features/conjuntos/view/components/card_peca_conjunto.dart';
import 'package:elsword_classico_app/features/conjuntos/view/components/topico_conjunto.dart';
import 'package:elsword_classico_app/models/conjunto.dart';
import 'package:elsword_classico_app/shared_view/titulo_secao.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';

class ConjuntoDetalhePage extends StatelessWidget {
  const ConjuntoDetalhePage({super.key, required this.conjunto});

  final Conjunto conjunto;

  static Route<void> route(Conjunto conjunto) {
    return MaterialPageRoute<void>(builder: (_) => ConjuntoDetalhePage(conjunto: conjunto));
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String? comoObter = conjunto.comoObter;

    return Scaffold(
      appBar: AppBar(title: Text(conjunto.nome)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.xs, AppSpacing.sm, AppSpacing.lg),
        children: [
          CabecalhoConjuntoDetalhe(conjunto: conjunto),
          if (comoObter != null) ...[
            const TituloSecao(titulo: 'Como obter', icone: Icons.construction),
            Text(comoObter, style: textTheme.bodyLarge?.copyWith(color: ThemeColor.texto)),
          ],
          const TituloSecao(titulo: 'Peças', icone: Icons.checkroom),
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Text(
              'Status no +0. Toque numa peça para simular o aprimoramento.',
              style: textTheme.bodyMedium?.copyWith(color: ThemeColor.textoSecundario),
            ),
          ),
          for (final PecaConjunto peca in conjunto.pecas)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: CardPecaConjunto(peca: peca),
            ),
          for (final PecaConjunto peca in conjunto.pecas)
            if (peca.variantes.isNotEmpty) ...[
              TituloSecao(titulo: '${peca.tipo} de cada classe', icone: Icons.people_outline),
              for (final String variante in peca.variantes) TopicoConjunto(texto: variante),
            ],
          if (conjunto.bonus.isNotEmpty) ...[
            const TituloSecao(titulo: 'Bônus do set', icone: Icons.auto_awesome),
            for (final BonusConjunto bonus in conjunto.bonus) BlocoBonusConjunto(bonus: bonus),
          ],
        ],
      ),
    );
  }
}
