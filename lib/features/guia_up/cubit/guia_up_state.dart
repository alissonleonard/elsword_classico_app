import 'package:elsword_classico_app/models/guia_up.dart';
import 'package:equatable/equatable.dart';

enum GuiaUpStatus { inicial, carregando, sucesso, erro, nivelAlterado, grupoAlterado }

extension GuiaUpStatusX on GuiaUpStatus {
  bool get isInicial => this == GuiaUpStatus.inicial;
  bool get isCarregando => this == GuiaUpStatus.carregando;
  bool get isSucesso => this == GuiaUpStatus.sucesso;
  bool get isErro => this == GuiaUpStatus.erro;
  bool get isNivelAlterado => this == GuiaUpStatus.nivelAlterado;
  bool get isGrupoAlterado => this == GuiaUpStatus.grupoAlterado;
}

class GuiaUpState extends Equatable {
  const GuiaUpState({
    this.status = GuiaUpStatus.inicial,
    this.guia,
    this.passos = const [],
    this.nivel = nivelMinimo,
    this.indiceGrupo = 0,
    this.mensagemErro,
  });

  static const int nivelMinimo = 1;

  final GuiaUpStatus status;
  final GuiaUp? guia;

  final List<PassoGuia> passos;

  final int nivel;

  final int indiceGrupo;
  final String? mensagemErro;

  int get nivelMaximo => guia?.nivelMaximo ?? nivelMinimo;
  bool get podeDiminuir => nivel > nivelMinimo;
  bool get podeAumentar => nivel < nivelMaximo;
  bool get chegouAoNivelMaximo => guia != null && nivel >= nivelMaximo;

  int get indicePassoAtual => guia?.indicePassoDoNivel(nivel) ?? 0;
  PassoGuia? get passoAtual => passos.isEmpty ? null : passos[indicePassoAtual];

  PassoGuia? get proximoPassoComMarco {
    for (final PassoGuia passo in passos.skip(indicePassoAtual + 1)) {
      if (passo.etapa.marcos.isNotEmpty) return passo;
    }
    return null;
  }

  List<TempoGuia> get tempos => guia?.temposAteNivelMaximo ?? const [];
  TempoGuia? get tempoSelecionado => indiceGrupo < tempos.length ? tempos[indiceGrupo] : null;

  GuiaUpState copyWith({GuiaUpStatus? status, int? nivel, int? indiceGrupo}) {
    return GuiaUpState(
      status: status ?? this.status,
      guia: guia,
      passos: passos,
      nivel: nivel ?? this.nivel,
      indiceGrupo: indiceGrupo ?? this.indiceGrupo,
      mensagemErro: mensagemErro,
    );
  }

  @override
  List<Object?> get props => [status, guia, passos, nivel, indiceGrupo, mensagemErro];
}
