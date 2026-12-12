import 'package:elsword_classico_app/features/aprimoramento/utilities/calculadora_aprimoramento.dart';
import 'package:elsword_classico_app/models/conjunto.dart';
import 'package:equatable/equatable.dart';

enum AprimoramentoStatus { inicial, nivelAlterado }

extension AprimoramentoStatusX on AprimoramentoStatus {
  bool get isInicial => this == AprimoramentoStatus.inicial;
  bool get isNivelAlterado => this == AprimoramentoStatus.nivelAlterado;
}

class AprimoramentoState extends Equatable {
  const AprimoramentoState({
    this.status = AprimoramentoStatus.inicial,
    required this.peca,
    required this.niveis,
    this.nivel = 0,
  });

  final AprimoramentoStatus status;
  final PecaConjunto peca;

  final List<ResultadoAprimoramento> niveis;

  final int nivel;

  ResultadoAprimoramento get resultado => niveis[nivel];
  int get nivelMaximo => niveis.length - 1;
  bool get podeAumentar => nivel < nivelMaximo;
  bool get podeDiminuir => nivel > 0;

  List<AtributoItem> get atributos => peca.status.atributosPresentes;

  AprimoramentoState copyWith({
    AprimoramentoStatus? status,
    int? nivel,
  }) {
    return AprimoramentoState(
      status: status ?? this.status,
      peca: peca,
      niveis: niveis,
      nivel: nivel ?? this.nivel,
    );
  }

  @override
  List<Object?> get props => [status, peca, niveis, nivel];
}
