import 'package:elsword_classico_app/features/perfil_personagem/cubit/simulador_build_cubit.dart';
import 'package:elsword_classico_app/features/perfil_personagem/cubit/simulador_build_state.dart';
import 'package:elsword_classico_app/features/perfil_personagem/utilities/calculadora_build.dart';
import 'package:elsword_classico_app/features/perfil_personagem/view/components/estados_perfil.dart';
import 'package:elsword_classico_app/models/conjunto.dart';
import 'package:elsword_classico_app/shared_view/selo.dart';
import 'package:elsword_classico_app/shared_view/titulo_secao.dart';
import 'package:elsword_classico_app/themes/app_icon_size.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AbaBonusSimulador extends StatelessWidget {
  const AbaBonusSimulador({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SimuladorBuildCubit, SimuladorBuildState>(
      buildWhen: (_, atual) => atual.status.isEquipamentoAlterado || atual.status.isPerfilAlterado,
      builder: (context, state) {
        final List<({Conjunto conjunto, BonusConjunto bonus})> perdidos = state.bonusPerdidos;

        return ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.sm, AppSpacing.sm, AppSpacing.lg),
          children: [
            const AvisoPerfil(
              texto: 'Os efeitos marcados com "não somado" (em % ou com chance) aparecem aqui, '
                  'mas ficam fora da conta dos status.',
            ),
            if (state.resumoSimulado.conjuntos.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: AppSpacing.sm),
                child: AvisoPerfil(
                  texto: 'Nenhuma peça de set na simulação. Escolha peças na aba "Peças".',
                  icone: Icons.inventory_2_outlined,
                ),
              ),
            for (final ConjuntoNaBuild conjunto in state.resumoSimulado.conjuntos)
              CardBonusSimulador(conjunto: conjunto, pecasNoPrint: state.pecasNoPrint(conjunto.conjunto.id)),
            if (perdidos.isNotEmpty) ...[
              const TituloSecao(titulo: 'Bônus que você perde', icone: Icons.remove_circle_outline),
              for (final perdido in perdidos)
                CardBonusPerdido(conjunto: perdido.conjunto, bonus: perdido.bonus),
            ],
          ],
        );
      },
    );
  }
}

class CardBonusSimulador extends StatelessWidget {
  const CardBonusSimulador({super.key, required this.conjunto, required this.pecasNoPrint});

  final ConjuntoNaBuild conjunto;
  final int pecasNoPrint;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Card(
        color: ThemeColor.superficie,
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(conjunto.conjunto.nome, style: textTheme.titleMedium?.copyWith(color: ThemeColor.texto)),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Selo(
                    texto: conjunto.pecas == 1 ? '1 peça' : '${conjunto.pecas} peças',
                    cor: ThemeColor.dourado,
                  ),
                ],
              ),
              if (conjunto.conjunto.bonus.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Text(
                    'Este set não tem bônus cadastrado.',
                    style: textTheme.bodyMedium?.copyWith(color: ThemeColor.textoSecundario),
                  ),
                ),
              for (final BonusConjunto bonus in conjunto.conjunto.bonus)
                BlocoBonusSimulador(
                  bonus: bonus,
                  ativo: bonus.pecas <= conjunto.pecas,
                  novo: bonus.pecas <= conjunto.pecas && bonus.pecas > pecasNoPrint,
                  faltam: bonus.pecas - conjunto.pecas,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class BlocoBonusSimulador extends StatelessWidget {
  const BlocoBonusSimulador({
    super.key,
    required this.bonus,
    required this.ativo,
    required this.novo,
    required this.faltam,
  });

  final BonusConjunto bonus;
  final bool ativo;

  final bool novo;

  final int faltam;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Opacity(
      opacity: ativo ? 1 : 0.5,
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.ss,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Selo(texto: '${bonus.pecas} peças', cor: ativo ? ThemeColor.dourado : ThemeColor.textoSecundario),
                if (novo) const Selo(texto: 'Novo', cor: ThemeColor.ganho),
                if (!ativo)
                  Text(
                    faltam == 1 ? 'falta 1 peça' : 'faltam $faltam peças',
                    style: textTheme.bodySmall?.copyWith(color: ThemeColor.textoSecundario),
                  ),
              ],
            ),
            for (final String efeito in bonus.efeitos) EfeitoBonusSimulador(efeito: efeito),
          ],
        ),
      ),
    );
  }
}

class EfeitoBonusSimulador extends StatelessWidget {
  const EfeitoBonusSimulador({super.key, required this.efeito, this.cor = ThemeColor.dourado});

  final String efeito;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool somado = EfeitoBonus.somavel(efeito);

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.ss),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.arrow_right, color: cor, size: AppIconSize.sm),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: efeito, style: textTheme.bodyMedium?.copyWith(color: ThemeColor.texto)),
                  if (!somado)
                    TextSpan(
                      text: '  não somado',
                      style: textTheme.bodySmall?.copyWith(
                        color: ThemeColor.textoSecundario,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CardBonusPerdido extends StatelessWidget {
  const CardBonusPerdido({super.key, required this.conjunto, required this.bonus});

  final Conjunto conjunto;
  final BonusConjunto bonus;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: ThemeColor.bossFinal.withOpacity(0.08),
      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${conjunto.nome} · ${bonus.pecas} peças',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(color: ThemeColor.bossFinal),
            ),
            for (final String efeito in bonus.efeitos) EfeitoBonusSimulador(efeito: efeito, cor: ThemeColor.bossFinal),
          ],
        ),
      ),
    );
  }
}
