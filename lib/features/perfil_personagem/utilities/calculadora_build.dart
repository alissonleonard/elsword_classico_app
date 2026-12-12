import 'package:elsword_classico_app/features/aprimoramento/utilities/calculadora_aprimoramento.dart';
import 'package:elsword_classico_app/features/perfil_personagem/utilities/catalogo_pecas.dart';
import 'package:elsword_classico_app/models/conjunto.dart';
import 'package:elsword_classico_app/models/perfil_personagem.dart';
import 'package:equatable/equatable.dart';

class ConjuntoNaBuild extends Equatable {
  const ConjuntoNaBuild({required this.conjunto, required this.pecas});

  final Conjunto conjunto;

  final int pecas;

  List<BonusConjunto> get bonusAtivos => conjunto.bonus.where((b) => b.pecas <= pecas).toList();

  BonusConjunto? get proximoBonus {
    for (final BonusConjunto bonus in conjunto.bonus) {
      if (bonus.pecas > pecas) return bonus;
    }
    return null;
  }

  @override
  List<Object?> get props => [conjunto, pecas];
}

class ResumoBuild extends Equatable {
  const ResumoBuild({required this.soma, required this.conjuntos});

  final StatusPersonagem soma;

  final List<ConjuntoNaBuild> conjuntos;

  @override
  List<Object?> get props => [soma, conjuntos];
}

class EfeitoBonus {
  static const Map<String, AtributoPersonagem> _nomes = {
    'hp': AtributoPersonagem.hp,
    'ataque físico': AtributoPersonagem.ataqueFisico,
    'ataque mágico': AtributoPersonagem.ataqueMagico,
    'defesa física': AtributoPersonagem.defesaFisica,
    'defesa mágica': AtributoPersonagem.defesaMagica,
    'crítico': AtributoPersonagem.critico,
    'dano adicional': AtributoPersonagem.danoAdicional,
    'redução de dano': AtributoPersonagem.reducaoDano,
    'velocidade de ataque': AtributoPersonagem.velocidadeAtaque,
  };

  static const List<AtributoPersonagem> _resistencias = [
    AtributoPersonagem.resistenciaFogo,
    AtributoPersonagem.resistenciaAgua,
    AtributoPersonagem.resistenciaNatureza,
    AtributoPersonagem.resistenciaVento,
    AtributoPersonagem.resistenciaLuz,
    AtributoPersonagem.resistenciaTrevas,
  ];

  static final RegExp _atributoMaisValor = RegExp(r'^(.+?) \+(\d+)$');
  static final RegExp _resistenciaATodos = RegExp(r'^\+(\d+) pontos de resistência a todos os atributos$');

  static Map<AtributoPersonagem, int>? valores(String texto) {
    final String limpo = texto.trim();

    final RegExpMatch? resistencia = _resistenciaATodos.firstMatch(limpo);
    if (resistencia != null) {
      final int valor = int.parse(resistencia.group(1)!);
      return {for (final AtributoPersonagem atributo in _resistencias) atributo: valor};
    }

    final RegExpMatch? atributoMaisValor = _atributoMaisValor.firstMatch(limpo);
    if (atributoMaisValor == null) return null;
    final AtributoPersonagem? atributo = _nomes[atributoMaisValor.group(1)!.toLowerCase()];
    if (atributo == null) return null;
    return {atributo: int.parse(atributoMaisValor.group(2)!)};
  }

  static bool somavel(String texto) => valores(texto) != null;
}

class CalculadoraBuild {
  static ResumoBuild resumir(Map<String, PecaEquipada> equipamento, CatalogoPecas catalogo) {
    final Map<AtributoPersonagem, int> soma = {};
    void somar(AtributoPersonagem atributo, int valor) => soma[atributo] = (soma[atributo] ?? 0) + valor;

    final Map<String, int> pecasPorConjunto = {};
    for (final PecaEquipada equipada in equipamento.values) {
      final PecaCatalogo? peca = catalogo.buscar(equipada);
      if (peca == null) continue;
      pecasPorConjunto[peca.conjunto.id] = (pecasPorConjunto[peca.conjunto.id] ?? 0) + 1;

      final int nivel = equipada.nivelAprimoramento.clamp(0, CalculadoraAprimoramento.nivelMaximo);
      final StatusItem status = CalculadoraAprimoramento.calcular(base: peca.peca.status, nivel: nivel).status;
      somar(AtributoPersonagem.ataqueFisico, status.ataqueFisico);
      somar(AtributoPersonagem.ataqueMagico, status.ataqueMagico);
      somar(AtributoPersonagem.defesaFisica, status.defesaFisica);
      somar(AtributoPersonagem.defesaMagica, status.defesaMagica);
      somar(AtributoPersonagem.hp, status.hp);
      equipada.extras.valores.forEach(somar);
    }

    final List<ConjuntoNaBuild> conjuntos = [
      for (final Conjunto conjunto in catalogo.conjuntos)
        if (pecasPorConjunto[conjunto.id] case final int pecas) ConjuntoNaBuild(conjunto: conjunto, pecas: pecas),
    ];
    for (final ConjuntoNaBuild conjunto in conjuntos) {
      for (final BonusConjunto bonus in conjunto.bonusAtivos) {
        for (final String efeito in bonus.efeitos) {
          EfeitoBonus.valores(efeito)?.forEach(somar);
        }
      }
    }

    return ResumoBuild(soma: StatusPersonagem(valores: soma), conjuntos: conjuntos);
  }

  static StatusPersonagem simular({
    required StatusPersonagem print,
    required ResumoBuild atual,
    required ResumoBuild simulado,
  }) {
    return StatusPersonagem(valores: {
      for (final AtributoPersonagem atributo in AtributoPersonagem.values)
        atributo: print.valorDe(atributo) - atual.soma.valorDe(atributo) + simulado.soma.valorDe(atributo),
    });
  }
}
