import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'personagem.g.dart';

@JsonSerializable()
class ClassePersonagem extends Equatable {
  final String primeira;

  final String segunda;

  const ClassePersonagem({required this.primeira, required this.segunda});

  factory ClassePersonagem.fromJson(Map<String, dynamic> json) => _$ClassePersonagemFromJson(json);

  @override
  List<Object?> get props => [primeira, segunda];
}

@JsonSerializable()
class Personagem extends Equatable {
  final String id;
  final String nome;
  final List<ClassePersonagem> classes;

  const Personagem({required this.id, required this.nome, required this.classes});

  factory Personagem.fromJson(Map<String, dynamic> json) => _$PersonagemFromJson(json);

  ClassePersonagem? classeChamada(String nome) {
    for (final ClassePersonagem classe in classes) {
      if (classe.segunda == nome) return classe;
    }
    return null;
  }

  @override
  List<Object?> get props => [id, nome, classes];
}
