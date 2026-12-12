import 'package:elsword_classico_app/models/perfil_personagem.dart';
import 'package:flutter/material.dart';

extension AtributoPersonagemVisual on AtributoPersonagem {
  String get rotulo => switch (this) {
        AtributoPersonagem.hp => 'HP',
        AtributoPersonagem.ataqueFisico => 'Ataque Físico',
        AtributoPersonagem.ataqueMagico => 'Ataque Mágico',
        AtributoPersonagem.defesaFisica => 'Defesa Física',
        AtributoPersonagem.defesaMagica => 'Defesa Mágica',
        AtributoPersonagem.critico => 'Crítico',
        AtributoPersonagem.danoAdicional => 'Dano Adicional',
        AtributoPersonagem.precisao => 'Precisão',
        AtributoPersonagem.cargaDespertar => 'Carga do Despertar',
        AtributoPersonagem.tempoDespertar => 'Tempo do Despertar (%)',
        AtributoPersonagem.evasao => 'Evasão',
        AtributoPersonagem.reducaoDano => 'Redução de Dano',
        AtributoPersonagem.velocidadeAtaque => 'Velocidade de Ataque',
        AtributoPersonagem.movimento => 'Movimento',
        AtributoPersonagem.velocidadePulo => 'Velocidade do Pulo',
        AtributoPersonagem.resistenciaFogo => 'Resistência a Fogo',
        AtributoPersonagem.resistenciaAgua => 'Resistência a Água',
        AtributoPersonagem.resistenciaNatureza => 'Resistência a Natureza',
        AtributoPersonagem.resistenciaVento => 'Resistência a Vento',
        AtributoPersonagem.resistenciaLuz => 'Resistência a Luz',
        AtributoPersonagem.resistenciaTrevas => 'Resistência a Trevas',
      };

  String get rotuloCurto => switch (this) {
        AtributoPersonagem.cargaDespertar => 'Carga Despertar',
        AtributoPersonagem.tempoDespertar => 'Tempo Despertar',
        AtributoPersonagem.velocidadeAtaque => 'Vel. de Ataque',
        AtributoPersonagem.velocidadePulo => 'Vel. do Pulo',
        AtributoPersonagem.resistenciaFogo => 'Fogo',
        AtributoPersonagem.resistenciaAgua => 'Água',
        AtributoPersonagem.resistenciaNatureza => 'Natureza',
        AtributoPersonagem.resistenciaVento => 'Vento',
        AtributoPersonagem.resistenciaLuz => 'Luz',
        AtributoPersonagem.resistenciaTrevas => 'Trevas',
        _ => rotulo,
      };

  String get rotuloNoJogo => switch (this) {
        AtributoPersonagem.hp => 'HP',
        AtributoPersonagem.ataqueFisico => 'Physical Attack',
        AtributoPersonagem.ataqueMagico => 'Magical Attack',
        AtributoPersonagem.defesaFisica => 'Physical Defense',
        AtributoPersonagem.defesaMagica => 'Magical Defense',
        AtributoPersonagem.critico => 'Critical',
        AtributoPersonagem.danoAdicional => 'Add. Damage',
        AtributoPersonagem.precisao => 'Accuracy',
        AtributoPersonagem.cargaDespertar => 'Awk. Charge',
        AtributoPersonagem.tempoDespertar => 'Awk. Time',
        AtributoPersonagem.evasao => 'Evasion',
        AtributoPersonagem.reducaoDano => 'Red. Damage',
        AtributoPersonagem.velocidadeAtaque => 'Attack Speed',
        AtributoPersonagem.movimento => 'Movement',
        AtributoPersonagem.velocidadePulo => 'Jump Speed',
        AtributoPersonagem.resistenciaFogo => 'ícone de fogo (1º)',
        AtributoPersonagem.resistenciaAgua => 'ícone de água (2º)',
        AtributoPersonagem.resistenciaNatureza => 'ícone de folha (3º)',
        AtributoPersonagem.resistenciaVento => 'ícone de vento (4º)',
        AtributoPersonagem.resistenciaLuz => 'ícone de sol (5º)',
        AtributoPersonagem.resistenciaTrevas => 'ícone de lua (6º)',
      };
}

enum GrupoAtributos { basicos, adicionais, resistencias }

extension GrupoAtributosVisual on GrupoAtributos {
  String get titulo => switch (this) {
        GrupoAtributos.basicos => 'Básicos',
        GrupoAtributos.adicionais => 'Adicionais',
        GrupoAtributos.resistencias => 'Resistências',
      };

  IconData get icone => switch (this) {
        GrupoAtributos.basicos => Icons.favorite_border,
        GrupoAtributos.adicionais => Icons.bolt,
        GrupoAtributos.resistencias => Icons.shield_outlined,
      };

  List<AtributoPersonagem> get atributos => switch (this) {
        GrupoAtributos.basicos => AtributoPersonagem.values.sublist(0, 5),
        GrupoAtributos.adicionais => AtributoPersonagem.values.sublist(5, 15),
        GrupoAtributos.resistencias => AtributoPersonagem.values.sublist(15),
      };
}

String formatarNumero(int valor) {
  final String digitos = valor.abs().toString();
  final StringBuffer texto = StringBuffer(valor < 0 ? '-' : '');
  for (int i = 0; i < digitos.length; i++) {
    if (i > 0 && (digitos.length - i) % 3 == 0) texto.write('.');
    texto.write(digitos[i]);
  }
  return texto.toString();
}

String formatarDiferenca(int valor) => valor > 0 ? '+${formatarNumero(valor)}' : formatarNumero(valor);
