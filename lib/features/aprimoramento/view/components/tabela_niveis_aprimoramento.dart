import 'package:elsword_classico_app/features/aprimoramento/cubit/aprimoramento_cubit.dart';
import 'package:elsword_classico_app/features/aprimoramento/utilities/calculadora_aprimoramento.dart';
import 'package:elsword_classico_app/models/conjunto.dart';
import 'package:elsword_classico_app/shared_view/atributo_item_visual.dart';
import 'package:elsword_classico_app/shared_view/titulo_secao.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TabelaNiveisAprimoramento extends StatelessWidget {
  const TabelaNiveisAprimoramento({
    super.key,
    required this.niveis,
    required this.nivelAtual,
    required this.atributos,
  });

  final List<ResultadoAprimoramento> niveis;
  final int nivelAtual;
  final List<AtributoItem> atributos;

  @override
  Widget build(BuildContext context) {
    final TextStyle? estiloCabecalho =
        Theme.of(context).textTheme.labelSmall?.copyWith(color: ThemeColor.textoSecundario);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TituloSecao(titulo: 'Todos os níveis', icone: Icons.table_rows_outlined),
        Card(
          color: ThemeColor.superficie,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                child: Row(
                  children: [
                    Expanded(flex: 2, child: Text('NÍVEL', style: estiloCabecalho)),
                    Expanded(flex: 2, child: Text('%', style: estiloCabecalho)),
                    for (final AtributoItem atributo in atributos)
                      Expanded(
                        flex: 3,
                        child: Text(atributo.sigla, textAlign: TextAlign.end, style: estiloCabecalho),
                      ),
                  ],
                ),
              ),
              const Divider(height: 1, color: Colors.white12),
              for (final ResultadoAprimoramento resultado in niveis)
                LinhaNivelAprimoramento(
                  resultado: resultado,
                  selecionada: resultado.nivel == nivelAtual,
                  atributos: atributos,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class LinhaNivelAprimoramento extends StatelessWidget {
  const LinhaNivelAprimoramento({
    super.key,
    required this.resultado,
    required this.selecionada,
    required this.atributos,
  });

  final ResultadoAprimoramento resultado;
  final bool selecionada;
  final List<AtributoItem> atributos;

  @override
  Widget build(BuildContext context) {
    final TextStyle? estilo = Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: selecionada ? ThemeColor.dourado : ThemeColor.texto,
          fontWeight: selecionada ? FontWeight.bold : FontWeight.w400,
        );

    return Material(
      color: selecionada ? ThemeColor.dourado.withOpacity(0.12) : Colors.transparent,
      child: InkWell(
        onTap: () => context.read<AprimoramentoCubit>().selecionarNivel(resultado.nivel),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
          child: Row(
            children: [
              Expanded(flex: 2, child: Text('+${resultado.nivel}', style: estilo)),
              Expanded(flex: 2, child: Text('${resultado.percentual}%', style: estilo)),
              for (final AtributoItem atributo in atributos)
                Expanded(
                  flex: 3,
                  child: Text('${resultado.status.valorDe(atributo)}', textAlign: TextAlign.end, style: estilo),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
