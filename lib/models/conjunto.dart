import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'conjunto.g.dart';

enum CategoriaConjunto { secreta, henir, raid }

enum AtributoItem { ataqueFisico, ataqueMagico, defesaFisica, defesaMagica, hp }

enum TipoPeca { parteDeCima, parteDeBaixo, luvas, sapatos, acessorio, arma, outro }

@JsonSerializable()
class StatusItem extends Equatable {
  @JsonKey(defaultValue: 0)
  final int ataqueFisico;
  @JsonKey(defaultValue: 0)
  final int ataqueMagico;
  @JsonKey(defaultValue: 0)
  final int defesaFisica;
  @JsonKey(defaultValue: 0)
  final int defesaMagica;
  @JsonKey(defaultValue: 0)
  final int hp;

  const StatusItem({
    this.ataqueFisico = 0,
    this.ataqueMagico = 0,
    this.defesaFisica = 0,
    this.defesaMagica = 0,
    this.hp = 0,
  });

  factory StatusItem.fromJson(Map<String, dynamic> json) => _$StatusItemFromJson(json);

  int valorDe(AtributoItem atributo) => switch (atributo) {
        AtributoItem.ataqueFisico => ataqueFisico,
        AtributoItem.ataqueMagico => ataqueMagico,
        AtributoItem.defesaFisica => defesaFisica,
        AtributoItem.defesaMagica => defesaMagica,
        AtributoItem.hp => hp,
      };

  List<AtributoItem> get atributosPresentes => [
        for (final AtributoItem atributo in AtributoItem.values)
          if (valorDe(atributo) > 0) atributo,
      ];

  StatusItem mapear(int Function(int valor) transformar) {
    return StatusItem(
      ataqueFisico: transformar(ataqueFisico),
      ataqueMagico: transformar(ataqueMagico),
      defesaFisica: transformar(defesaFisica),
      defesaMagica: transformar(defesaMagica),
      hp: transformar(hp),
    );
  }

  StatusItem operator -(StatusItem outro) {
    return StatusItem(
      ataqueFisico: ataqueFisico - outro.ataqueFisico,
      ataqueMagico: ataqueMagico - outro.ataqueMagico,
      defesaFisica: defesaFisica - outro.defesaFisica,
      defesaMagica: defesaMagica - outro.defesaMagica,
      hp: hp - outro.hp,
    );
  }

  @override
  List<Object?> get props => [ataqueFisico, ataqueMagico, defesaFisica, defesaMagica, hp];
}

@JsonSerializable()
class PecaConjunto extends Equatable {
  final String nome;
  final String tipo;
  final StatusItem status;
  @JsonKey(defaultValue: <String>[])
  final List<String> variantes;

  const PecaConjunto({
    required this.nome,
    required this.tipo,
    required this.status,
    this.variantes = const [],
  });

  factory PecaConjunto.fromJson(Map<String, dynamic> json) => _$PecaConjuntoFromJson(json);

  TipoPeca get tipoPeca {
    final String texto = tipo.trim().toLowerCase();
    if (texto.startsWith('acessório')) return TipoPeca.acessorio;
    return switch (texto) {
      'parte de cima' => TipoPeca.parteDeCima,
      'parte de baixo' => TipoPeca.parteDeBaixo,
      'luvas' => TipoPeca.luvas,
      'sapatos' => TipoPeca.sapatos,
      'arma' => TipoPeca.arma,
      _ => TipoPeca.outro,
    };
  }

  @override
  List<Object?> get props => [nome, tipo, status, variantes];
}

@JsonSerializable()
class BonusConjunto extends Equatable {
  final int pecas;
  final List<String> efeitos;

  const BonusConjunto({required this.pecas, required this.efeitos});

  factory BonusConjunto.fromJson(Map<String, dynamic> json) => _$BonusConjuntoFromJson(json);

  @override
  List<Object?> get props => [pecas, efeitos];
}

@JsonSerializable()
class Conjunto extends Equatable {
  final String id;
  final String nome;
  final CategoriaConjunto categoria;
  final String? regiao;
  final String? comoObter;
  final int? nivelItem;
  final int? nivelNecessario;
  final List<PecaConjunto> pecas;
  @JsonKey(defaultValue: <BonusConjunto>[])
  final List<BonusConjunto> bonus;

  const Conjunto({
    required this.id,
    required this.nome,
    required this.categoria,
    required this.pecas,
    this.regiao,
    this.comoObter,
    this.nivelItem,
    this.nivelNecessario,
    this.bonus = const [],
  });

  factory Conjunto.fromJson(Map<String, dynamic> json) => _$ConjuntoFromJson(json);

  @override
  List<Object?> get props => [id, nome, categoria, regiao, comoObter, nivelItem, nivelNecessario, pecas, bonus];
}
