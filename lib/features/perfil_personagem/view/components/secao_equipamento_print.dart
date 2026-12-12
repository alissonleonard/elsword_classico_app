import 'package:elsword_classico_app/features/perfil_personagem/cubit/edicao_perfil_cubit.dart';
import 'package:elsword_classico_app/features/perfil_personagem/cubit/edicao_perfil_state.dart';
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
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SecaoEquipamentoPrint extends StatelessWidget {
  const SecaoEquipamentoPrint({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TituloSecao(titulo: 'Peças que você vestia no print', icone: Icons.checkroom),
        const AvisoPerfil(
          texto: 'Marque as peças dos sets do app que o personagem vestia no print, com o aprimoramento. '
              'O simulador calcula as trocas a partir delas. Em "extras", coloque o que a peça tem a '
              'mais, como efeito adicional e soquetes. Peça de fora do catálogo não precisa marcar.',
        ),
        const SizedBox(height: AppSpacing.xs),
        BlocBuilder<EdicaoPerfilCubit, EdicaoPerfilState>(
          buildWhen: (_, atual) => atual.status.isEquipamentoAlterado,
          builder: (context, state) {
            final String? erroCatalogo = state.erroCatalogo;
            final CatalogoPecas? catalogo = state.catalogo;
            if (erroCatalogo != null || catalogo == null) {
              return AvisoPerfil(texto: erroCatalogo ?? '', icone: Icons.error_outline, cor: ThemeColor.bossFinal);
            }
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final String encaixe in state.encaixes)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: CardEncaixeEdicao(
                      encaixe: encaixe,
                      tipo: state.tipoDoEncaixe(encaixe),
                      opcoes: catalogo.pecasDoEncaixe(encaixe),
                      peca: state.pecaNoEncaixe(encaixe),
                      equipada: state.equipamento[encaixe],
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class CardEncaixeEdicao extends StatelessWidget {
  const CardEncaixeEdicao({
    super.key,
    required this.encaixe,
    required this.tipo,
    required this.opcoes,
    required this.peca,
    required this.equipada,
  });

  final String encaixe;
  final TipoPeca tipo;
  final List<PecaCatalogo> opcoes;
  final PecaCatalogo? peca;
  final PecaEquipada? equipada;

  Future<void> _escolher(BuildContext context) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final EdicaoPerfilCubit cubit = context.read<EdicaoPerfilCubit>();
    final PecaCatalogo? escolhida = await Navigator.of(context).push(
      EscolhaPecaPage.route(encaixe: encaixe, opcoes: opcoes, selecionada: peca),
    );
    if (escolhida != null) cubit.definirPeca(encaixe, escolhida);
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final EdicaoPerfilCubit cubit = context.read<EdicaoPerfilCubit>();
    final PecaCatalogo? peca = this.peca;
    final PecaEquipada? equipada = this.equipada;

    return Card(
      color: ThemeColor.superficie,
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
                        peca?.peca.nome ?? 'Nenhuma peça do catálogo',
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
                  onPressed: () => _escolher(context),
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
            if (equipada != null) ...[
              SeletorNivelPeca(
                nivel: equipada.nivelAprimoramento,
                aoAlterar: (nivel) => cubit.alterarNivelPeca(encaixe, nivel),
              ),
              ExtrasPeca(encaixe: encaixe, extras: equipada.extras),
            ],
          ],
        ),
      ),
    );
  }
}

class ExtrasPeca extends StatelessWidget {
  const ExtrasPeca({super.key, required this.encaixe, required this.extras});

  final String encaixe;
  final StatusPersonagem extras;

  Future<void> _adicionar(BuildContext context) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final EdicaoPerfilCubit cubit = context.read<EdicaoPerfilCubit>();
    final AtributoPersonagem? atributo = await showModalBottomSheet<AtributoPersonagem>(
      context: context,
      builder: (_) => MenuExtrasPeca(
        disponiveis: AtributoPersonagem.values.where((a) => !extras.temValor(a)).toList(),
      ),
    );
    if (atributo != null) cubit.adicionarExtra(encaixe, atributo);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final AtributoPersonagem atributo in AtributoPersonagem.values)
          if (extras.temValor(atributo))
            CampoExtraPeca(
              key: ValueKey('$encaixe-${atributo.name}'),
              encaixe: encaixe,
              atributo: atributo,
              valorInicial: extras.valorDe(atributo),
            ),
        TextButton.icon(
          onPressed: () => _adicionar(context),
          icon: const Icon(Icons.add),
          label: const Text('Adicionar extra'),
        ),
      ],
    );
  }
}

class CampoExtraPeca extends StatelessWidget {
  const CampoExtraPeca({super.key, required this.encaixe, required this.atributo, required this.valorInicial});

  final String encaixe;
  final AtributoPersonagem atributo;
  final int valorInicial;

  @override
  Widget build(BuildContext context) {
    final EdicaoPerfilCubit cubit = context.read<EdicaoPerfilCubit>();

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.ss),
      child: Row(
        children: [
          Expanded(
            child: Text(
              atributo.rotulo,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: ThemeColor.texto),
            ),
          ),
          SizedBox(
            width: AppSpacing.xl * 2.5,
            child: TextFormField(
              initialValue: valorInicial.toString(),
              onChanged: (texto) => cubit.alterarExtra(encaixe, atributo, texto),
              keyboardType: TextInputType.number,
              textAlign: TextAlign.end,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(7)],
              decoration: const InputDecoration(isDense: true, prefixText: '+', border: OutlineInputBorder()),
            ),
          ),
          IconButton(
            onPressed: () => cubit.removerExtra(encaixe, atributo),
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Remover extra',
          ),
        ],
      ),
    );
  }
}

class MenuExtrasPeca extends StatelessWidget {
  const MenuExtrasPeca({super.key, required this.disponiveis});

  final List<AtributoPersonagem> disponiveis;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Text(
              'Qual status a peça tem a mais?',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(color: ThemeColor.texto),
            ),
          ),
          for (final AtributoPersonagem atributo in disponiveis)
            ListTile(
              title: Text(atributo.rotulo),
              onTap: () => Navigator.of(context).pop(atributo),
            ),
        ],
      ),
    );
  }
}
