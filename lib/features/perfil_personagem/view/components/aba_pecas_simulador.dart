import 'package:elsword_classico_app/features/perfil_personagem/cubit/simulador_build_cubit.dart';
import 'package:elsword_classico_app/features/perfil_personagem/cubit/simulador_build_state.dart';
import 'package:elsword_classico_app/features/perfil_personagem/utilities/catalogo_pecas.dart';
import 'package:elsword_classico_app/features/perfil_personagem/view/atributo_personagem_visual.dart';
import 'package:elsword_classico_app/features/perfil_personagem/view/components/estados_perfil.dart';
import 'package:elsword_classico_app/features/perfil_personagem/view/components/seletor_nivel_peca.dart';
import 'package:elsword_classico_app/features/perfil_personagem/view/escolha_peca_page.dart';
import 'package:elsword_classico_app/models/conjunto.dart';
import 'package:elsword_classico_app/models/perfil_personagem.dart';
import 'package:elsword_classico_app/shared_view/icone_peca.dart';
import 'package:elsword_classico_app/shared_view/titulo_secao.dart';
import 'package:elsword_classico_app/themes/app_icon_size.dart';
import 'package:elsword_classico_app/themes/app_radius.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AbaPecasSimulador extends StatelessWidget {
  const AbaPecasSimulador({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SimuladorBuildCubit, SimuladorBuildState>(
      buildWhen: (_, atual) => atual.status.isEquipamentoAlterado || atual.status.isPerfilAlterado,
      builder: (context, state) {
        final CatalogoPecas? catalogo = state.catalogo;

        return ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.sm, AppSpacing.sm, AppSpacing.lg),
          children: [
            ResumoMudancasSimulador(state: state),
            const TituloSecao(titulo: 'Peças', icone: Icons.checkroom),
            for (final String encaixe in state.encaixes)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: CardEncaixeSimulador(
                  encaixe: encaixe,
                  tipo: state.tipoDoEncaixe(encaixe),
                  opcoes: catalogo?.pecasDoEncaixe(encaixe) ?? const [],
                  peca: state.pecaSimulada(encaixe),
                  nivel: state.equipamentoSimulado[encaixe]?.nivelAprimoramento,
                  mudou: state.encaixeMudou(encaixe),
                  noPrint: state.pecaAtual(encaixe),
                  nivelNoPrint: state.equipamentoAtual[encaixe]?.nivelAprimoramento,
                ),
              ),
            const TituloSecao(titulo: 'Vestir set completo', icone: Icons.auto_awesome),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final Conjunto conjunto in catalogo?.conjuntos ?? const <Conjunto>[])
                  ActionChip(
                    avatar: const Icon(Icons.add, size: AppIconSize.sm),
                    label: Text(conjunto.nome),
                    onPressed: () => context.read<SimuladorBuildCubit>().equiparConjunto(conjunto.id),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class ResumoMudancasSimulador extends StatelessWidget {
  const ResumoMudancasSimulador({super.key, required this.state});

  final SimuladorBuildState state;

  @override
  Widget build(BuildContext context) {
    final List<AtributoPersonagem> alterados = state.atributosAlterados;
    if (alterados.isEmpty) {
      return const AvisoPerfil(
        texto: 'Os números partem do seu print. Troque peças, mude o aprimoramento ou vista um set '
            'para ver quanto cada status muda.',
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: ThemeColor.superficie,
        border: Border.all(color: ThemeColor.dourado.withOpacity(0.5)),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Em relação ao print',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(color: ThemeColor.dourado),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final AtributoPersonagem atributo in alterados)
                EtiquetaDiferenca(rotulo: atributo.rotuloCurto, diferenca: state.diferenca(atributo)),
            ],
          ),
        ],
      ),
    );
  }
}

class EtiquetaDiferenca extends StatelessWidget {
  const EtiquetaDiferenca({super.key, required this.rotulo, required this.diferenca});

  final String rotulo;
  final int diferenca;

  @override
  Widget build(BuildContext context) {
    final Color cor = CorDiferenca.de(diferenca);
    final TextStyle? estilo = Theme.of(context).textTheme.bodyMedium;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.ss),
      decoration: BoxDecoration(color: cor.withOpacity(0.12), borderRadius: BorderRadius.circular(AppRadius.sm)),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: '$rotulo ', style: estilo?.copyWith(color: ThemeColor.texto)),
            TextSpan(
              text: formatarDiferenca(diferenca),
              style: estilo?.copyWith(color: cor, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

class CorDiferenca {
  static Color de(int diferenca) => diferenca > 0
      ? ThemeColor.ganho
      : diferenca < 0
          ? ThemeColor.bossFinal
          : ThemeColor.textoSecundario;
}

class CardEncaixeSimulador extends StatelessWidget {
  const CardEncaixeSimulador({
    super.key,
    required this.encaixe,
    required this.tipo,
    required this.opcoes,
    required this.peca,
    required this.nivel,
    required this.mudou,
    required this.noPrint,
    required this.nivelNoPrint,
  });

  final String encaixe;
  final TipoPeca tipo;
  final List<PecaCatalogo> opcoes;
  final PecaCatalogo? peca;
  final int? nivel;
  final bool mudou;
  final PecaCatalogo? noPrint;
  final int? nivelNoPrint;

  Future<void> _escolher(BuildContext context) async {
    final SimuladorBuildCubit cubit = context.read<SimuladorBuildCubit>();
    final PecaCatalogo? escolhida = await Navigator.of(context).push(
      EscolhaPecaPage.route(encaixe: encaixe, opcoes: opcoes, selecionada: peca),
    );
    if (escolhida != null) cubit.definirPeca(encaixe, escolhida);
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final SimuladorBuildCubit cubit = context.read<SimuladorBuildCubit>();
    final PecaCatalogo? peca = this.peca;
    final int? nivel = this.nivel;
    final PecaCatalogo? noPrint = this.noPrint;

    return Card(
      color: ThemeColor.superficie,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: mudou ? const BorderSide(color: ThemeColor.dourado, width: 1.5) : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.xs, AppSpacing.xs, AppSpacing.xs),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconePeca(tipo: tipo, tamanho: AppIconSize.lg),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(encaixe, style: textTheme.labelSmall?.copyWith(color: ThemeColor.textoSecundario)),
                      Text(
                        peca?.peca.nome ?? 'Vazio',
                        style: textTheme.bodyLarge?.copyWith(
                          color: peca == null ? ThemeColor.textoSecundario : ThemeColor.texto,
                        ),
                      ),
                      if (peca != null)
                        Text(
                          peca.conjunto.nome,
                          style: textTheme.bodyMedium?.copyWith(color: ThemeColor.textoSecundario),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: opcoes.isEmpty ? null : () => _escolher(context),
                  icon: Icon(peca == null ? Icons.add_circle_outline : Icons.swap_horiz),
                  tooltip: peca == null ? 'Escolher peça' : 'Trocar peça',
                ),
                if (peca != null)
                  IconButton(
                    onPressed: () => cubit.definirPeca(encaixe, null),
                    icon: const Icon(Icons.close),
                    tooltip: 'Tirar peça',
                  ),
              ],
            ),
            if (nivel != null)
              SeletorNivelPeca(nivel: nivel, aoAlterar: (novo) => cubit.alterarNivel(encaixe, novo)),
            if (mudou)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.ss),
                child: Text(
                  noPrint == null ? 'No print: nenhuma peça do catálogo' : 'No print: ${noPrint.peca.nome} +${nivelNoPrint ?? 0}',
                  style: textTheme.bodySmall?.copyWith(color: ThemeColor.dourado),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
