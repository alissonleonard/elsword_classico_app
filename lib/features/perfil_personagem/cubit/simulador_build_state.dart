import 'package:elsword_classico_app/features/perfil_personagem/utilities/calculadora_build.dart';
import 'package:elsword_classico_app/features/perfil_personagem/utilities/catalogo_pecas.dart';
import 'package:elsword_classico_app/models/conjunto.dart';
import 'package:elsword_classico_app/models/perfil_personagem.dart';
import 'package:equatable/equatable.dart';

enum SimuladorBuildStatus { carregando, sucesso, erro, equipamentoAlterado, perfilAlterado }

extension SimuladorBuildStatusX on SimuladorBuildStatus {
  bool get isCarregando => this == SimuladorBuildStatus.carregando;
  bool get isSucesso => this == SimuladorBuildStatus.sucesso;
  bool get isErro => this == SimuladorBuildStatus.erro;
  bool get isEquipamentoAlterado => this == SimuladorBuildStatus.equipamentoAlterado;
  bool get isPerfilAlterado => this == SimuladorBuildStatus.perfilAlterado;

  bool get isMontado => isSucesso || isEquipamentoAlterado || isPerfilAlterado;
}

class SimuladorBuildState extends Equatable {
  const SimuladorBuildState({
    this.status = SimuladorBuildStatus.carregando,
    required this.perfil,
    this.catalogo,
    this.equipamentoAtual = const {},
    this.equipamentoSimulado = const {},
    this.resumoAtual = const ResumoBuild(soma: StatusPersonagem(), conjuntos: []),
    this.resumoSimulado = const ResumoBuild(soma: StatusPersonagem(), conjuntos: []),
    this.statusSimulado = const StatusPersonagem(),
    this.mensagemErro,
  });

  final SimuladorBuildStatus status;
  final PerfilPersonagem perfil;
  final CatalogoPecas? catalogo;

  final Map<String, PecaEquipada> equipamentoAtual;

  final Map<String, PecaEquipada> equipamentoSimulado;
  final ResumoBuild resumoAtual;
  final ResumoBuild resumoSimulado;

  final StatusPersonagem statusSimulado;
  final String? mensagemErro;

  StatusPersonagem get statusAtual => perfil.status;

  List<String> get encaixes => catalogo?.encaixes ?? const [];

  TipoPeca tipoDoEncaixe(String encaixe) => catalogo?.tipoDoEncaixe(encaixe) ?? TipoPeca.outro;

  PecaCatalogo? pecaSimulada(String encaixe) => _buscar(equipamentoSimulado[encaixe]);

  PecaCatalogo? pecaAtual(String encaixe) => _buscar(equipamentoAtual[encaixe]);

  bool encaixeMudou(String encaixe) => equipamentoSimulado[encaixe] != equipamentoAtual[encaixe];

  bool get simulacaoMudou => encaixes.any(encaixeMudou);

  int diferenca(AtributoPersonagem atributo) => statusSimulado.valorDe(atributo) - statusAtual.valorDe(atributo);

  List<AtributoPersonagem> get atributosAlterados =>
      AtributoPersonagem.values.where((atributo) => diferenca(atributo) != 0).toList();

  int pecasNoPrint(String conjuntoId) => _pecasDoConjunto(resumoAtual, conjuntoId);

  int pecasNaSimulacao(String conjuntoId) => _pecasDoConjunto(resumoSimulado, conjuntoId);

  List<({Conjunto conjunto, BonusConjunto bonus})> get bonusPerdidos => [
        for (final ConjuntoNaBuild noPrint in resumoAtual.conjuntos)
          for (final BonusConjunto bonus in noPrint.bonusAtivos)
            if (pecasNaSimulacao(noPrint.conjunto.id) < bonus.pecas) (conjunto: noPrint.conjunto, bonus: bonus),
      ];

  PecaCatalogo? _buscar(PecaEquipada? equipada) => equipada == null ? null : catalogo?.buscar(equipada);

  static int _pecasDoConjunto(ResumoBuild resumo, String conjuntoId) {
    for (final ConjuntoNaBuild conjunto in resumo.conjuntos) {
      if (conjunto.conjunto.id == conjuntoId) return conjunto.pecas;
    }
    return 0;
  }

  SimuladorBuildState copyWith({
    SimuladorBuildStatus? status,
    PerfilPersonagem? perfil,
    CatalogoPecas? catalogo,
    Map<String, PecaEquipada>? equipamentoAtual,
    Map<String, PecaEquipada>? equipamentoSimulado,
    ResumoBuild? resumoAtual,
    ResumoBuild? resumoSimulado,
    StatusPersonagem? statusSimulado,
    String? mensagemErro,
  }) {
    return SimuladorBuildState(
      status: status ?? this.status,
      perfil: perfil ?? this.perfil,
      catalogo: catalogo ?? this.catalogo,
      equipamentoAtual: equipamentoAtual ?? this.equipamentoAtual,
      equipamentoSimulado: equipamentoSimulado ?? this.equipamentoSimulado,
      resumoAtual: resumoAtual ?? this.resumoAtual,
      resumoSimulado: resumoSimulado ?? this.resumoSimulado,
      statusSimulado: statusSimulado ?? this.statusSimulado,
      mensagemErro: mensagemErro ?? this.mensagemErro,
    );
  }

  @override
  List<Object?> get props => [
        status,
        perfil,
        catalogo,
        equipamentoAtual,
        equipamentoSimulado,
        resumoAtual,
        resumoSimulado,
        statusSimulado,
        mensagemErro,
      ];
}
