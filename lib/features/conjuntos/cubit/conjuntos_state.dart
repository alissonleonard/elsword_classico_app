import 'package:elsword_classico_app/models/conjunto.dart';
import 'package:equatable/equatable.dart';

enum ConjuntosStatus { inicial, carregando, sucesso, erro }

extension ConjuntosStatusX on ConjuntosStatus {
  bool get isInicial => this == ConjuntosStatus.inicial;
  bool get isCarregando => this == ConjuntosStatus.carregando;
  bool get isSucesso => this == ConjuntosStatus.sucesso;
  bool get isErro => this == ConjuntosStatus.erro;
}

class GrupoConjuntos extends Equatable {
  const GrupoConjuntos({
    required this.categoria,
    required this.conjuntos,
  });

  final CategoriaConjunto categoria;
  final List<Conjunto> conjuntos;

  @override
  List<Object?> get props => [categoria, conjuntos];
}

class ConjuntosState extends Equatable {
  const ConjuntosState({
    this.status = ConjuntosStatus.inicial,
    this.grupos = const [],
    this.mensagemErro,
  });

  final ConjuntosStatus status;
  final List<GrupoConjuntos> grupos;
  final String? mensagemErro;

  @override
  List<Object?> get props => [status, grupos, mensagemErro];
}
