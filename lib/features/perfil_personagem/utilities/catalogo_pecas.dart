import 'package:elsword_classico_app/models/conjunto.dart';
import 'package:elsword_classico_app/models/perfil_personagem.dart';
import 'package:equatable/equatable.dart';

class PecaCatalogo extends Equatable {
  const PecaCatalogo({required this.conjunto, required this.peca});

  final Conjunto conjunto;
  final PecaConjunto peca;

  String get encaixe => peca.tipo.trim();

  bool corresponde(PecaEquipada equipada) {
    return equipada.conjuntoId == conjunto.id && equipada.nomePeca == peca.nome;
  }

  PecaEquipada equipar({int nivelAprimoramento = 0}) {
    return PecaEquipada(conjuntoId: conjunto.id, nomePeca: peca.nome, nivelAprimoramento: nivelAprimoramento);
  }

  @override
  List<Object?> get props => [conjunto.id, peca];
}

class CatalogoPecas extends Equatable {
  CatalogoPecas(this.conjuntos)
      : pecas = [
          for (final Conjunto conjunto in conjuntos)
            for (final PecaConjunto peca in conjunto.pecas) PecaCatalogo(conjunto: conjunto, peca: peca),
        ];

  final List<Conjunto> conjuntos;
  final List<PecaCatalogo> pecas;

  static const List<TipoPeca> _ordemDosTipos = [
    TipoPeca.parteDeCima,
    TipoPeca.parteDeBaixo,
    TipoPeca.luvas,
    TipoPeca.sapatos,
    TipoPeca.arma,
    TipoPeca.acessorio,
    TipoPeca.outro,
  ];

  List<String> get encaixes {
    final List<PecaCatalogo> primeiras = [];
    for (final PecaCatalogo peca in pecas) {
      if (!primeiras.any((p) => p.encaixe == peca.encaixe)) primeiras.add(peca);
    }
    final List<PecaCatalogo> ordenadas = [
      for (final TipoPeca tipo in _ordemDosTipos) ...primeiras.where((p) => p.peca.tipoPeca == tipo),
    ];
    return [for (final PecaCatalogo peca in ordenadas) peca.encaixe];
  }

  TipoPeca tipoDoEncaixe(String encaixe) {
    for (final PecaCatalogo peca in pecas) {
      if (peca.encaixe == encaixe) return peca.peca.tipoPeca;
    }
    return TipoPeca.outro;
  }

  List<PecaCatalogo> pecasDoEncaixe(String encaixe) => pecas.where((p) => p.encaixe == encaixe).toList();

  List<PecaCatalogo> pecasDoConjunto(String conjuntoId) => pecas.where((p) => p.conjunto.id == conjuntoId).toList();

  PecaCatalogo? buscar(PecaEquipada equipada) {
    for (final PecaCatalogo peca in pecas) {
      if (peca.corresponde(equipada)) return peca;
    }
    return null;
  }

  Map<String, PecaEquipada> porEncaixe(List<PecaEquipada> equipamento) {
    return {
      for (final PecaEquipada equipada in equipamento)
        if (buscar(equipada) case final PecaCatalogo peca) peca.encaixe: equipada,
    };
  }

  List<PecaEquipada> emLista(Map<String, PecaEquipada> porEncaixe) {
    return [
      for (final String encaixe in encaixes)
        if (porEncaixe[encaixe] case final PecaEquipada equipada) equipada,
    ];
  }

  @override
  List<Object?> get props => [conjuntos];
}
