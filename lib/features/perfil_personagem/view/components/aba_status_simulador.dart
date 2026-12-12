import 'package:elsword_classico_app/features/perfil_personagem/cubit/simulador_build_cubit.dart';
import 'package:elsword_classico_app/features/perfil_personagem/cubit/simulador_build_state.dart';
import 'package:elsword_classico_app/features/perfil_personagem/view/atributo_personagem_visual.dart';
import 'package:elsword_classico_app/features/perfil_personagem/view/components/aba_pecas_simulador.dart';
import 'package:elsword_classico_app/features/perfil_personagem/view/components/estados_perfil.dart';
import 'package:elsword_classico_app/models/perfil_personagem.dart';
import 'package:elsword_classico_app/themes/app_icon_size.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AbaStatusSimulador extends StatelessWidget {
  const AbaStatusSimulador({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SimuladorBuildCubit, SimuladorBuildState>(
      buildWhen: (_, atual) => atual.status.isEquipamentoAlterado || atual.status.isPerfilAlterado,
      builder: (context, state) => ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.sm, AppSpacing.sm, AppSpacing.lg),
        children: [
          const AvisoPerfil(
            texto: 'Conta feita por diferença: o total do print, menos as peças que você vestia, mais as '
                'peças da simulação. Bônus de set em % e efeitos com chance não entram na soma.',
          ),
          for (final GrupoAtributos grupo in GrupoAtributos.values) TabelaGrupoStatus(grupo: grupo, state: state),
        ],
      ),
    );
  }
}

class TabelaGrupoStatus extends StatelessWidget {
  const TabelaGrupoStatus({super.key, required this.grupo, required this.state});

  final GrupoAtributos grupo;
  final SimuladorBuildState state;

  @override
  Widget build(BuildContext context) {
    final TextStyle? estiloCabecalho = Theme.of(context).textTheme.labelSmall?.copyWith(
          color: ThemeColor.textoSecundario,
        );

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Card(
        color: ThemeColor.superficie,
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(grupo.icone, color: ThemeColor.dourado, size: AppIconSize.sm),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    grupo.titulo.toUpperCase(),
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(color: ThemeColor.dourado),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  const Spacer(),
                  ColunaNumero(child: Text('Print', textAlign: TextAlign.end, style: estiloCabecalho)),
                  ColunaNumero(child: Text('Simulado', textAlign: TextAlign.end, style: estiloCabecalho)),
                  ColunaNumero(child: Text('Dif.', textAlign: TextAlign.end, style: estiloCabecalho)),
                ],
              ),
              const Divider(),
              for (final AtributoPersonagem atributo in grupo.atributos)
                LinhaStatusSimulador(
                  rotulo: atributo.rotuloCurto,
                  noPrint: state.statusAtual.valorDe(atributo),
                  simulado: state.statusSimulado.valorDe(atributo),
                  diferenca: state.diferenca(atributo),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class ColunaNumero extends StatelessWidget {
  const ColunaNumero({super.key, required this.child});

  static const double largura = 68;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: largura,
      child: Align(
        alignment: Alignment.centerRight,
        child: FittedBox(fit: BoxFit.scaleDown, child: child),
      ),
    );
  }
}

class LinhaStatusSimulador extends StatelessWidget {
  const LinhaStatusSimulador({
    super.key,
    required this.rotulo,
    required this.noPrint,
    required this.simulado,
    required this.diferenca,
  });

  final String rotulo;
  final int noPrint;
  final int simulado;
  final int diferenca;

  @override
  Widget build(BuildContext context) {
    final TextStyle? estilo = Theme.of(context).textTheme.bodyMedium;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.ss),
      child: Row(
        children: [
          Expanded(child: Text(rotulo, style: estilo?.copyWith(color: ThemeColor.texto))),
          ColunaNumero(
            child: Text(formatarNumero(noPrint), style: estilo?.copyWith(color: ThemeColor.textoSecundario)),
          ),
          ColunaNumero(
            child: Text(
              formatarNumero(simulado),
              style: estilo?.copyWith(
                color: diferenca == 0 ? ThemeColor.texto : CorDiferenca.de(diferenca),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ColunaNumero(
            child: Text(
              diferenca == 0 ? '—' : formatarDiferenca(diferenca),
              style: estilo?.copyWith(color: CorDiferenca.de(diferenca)),
            ),
          ),
        ],
      ),
    );
  }
}
