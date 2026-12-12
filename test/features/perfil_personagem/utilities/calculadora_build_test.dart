import 'package:elsword_classico_app/features/perfil_personagem/utilities/calculadora_build.dart';
import 'package:elsword_classico_app/features/perfil_personagem/utilities/catalogo_pecas.dart';
import 'package:elsword_classico_app/models/perfil_personagem.dart';
import 'package:flutter_test/flutter_test.dart';

import '../catalogo_de_teste.dart';

void main() {
  final CatalogoPecas catalogo = CatalogoPecas(conjuntosDeTeste);

  group('EfeitoBonus.valores', () {
    test('lê atributo com valor fixo', () {
      expect(EfeitoBonus.valores('Crítico +384'), {AtributoPersonagem.critico: 384});
      expect(EfeitoBonus.valores('Dano Adicional +640'), {AtributoPersonagem.danoAdicional: 640});
      expect(EfeitoBonus.valores('Velocidade de Ataque +768'), {AtributoPersonagem.velocidadeAtaque: 768});
      expect(EfeitoBonus.valores('Redução de Dano +1280'), {AtributoPersonagem.reducaoDano: 1280});
      expect(EfeitoBonus.valores(' HP +7710 '), {AtributoPersonagem.hp: 7710});
      expect(EfeitoBonus.valores('Ataque Físico +10'), {AtributoPersonagem.ataqueFisico: 10});
    });

    test('lê resistência a todos os atributos como as seis resistências', () {
      expect(EfeitoBonus.valores('+100 pontos de resistência a todos os atributos'), {
        AtributoPersonagem.resistenciaFogo: 100,
        AtributoPersonagem.resistenciaAgua: 100,
        AtributoPersonagem.resistenciaNatureza: 100,
        AtributoPersonagem.resistenciaVento: 100,
        AtributoPersonagem.resistenciaLuz: 100,
        AtributoPersonagem.resistenciaTrevas: 100,
      });
    });

    test('devolve null para porcentagem, chance, efeito temporário e nome desconhecido', () {
      for (final String efeito in [
        '+2% de Poder de Ataque Físico',
        'MP Máximo +10%',
        'Velocidade de carga do Despertar +10% durante o modo Despertar',
        'Ao atacar: 5% de chance de MP +7',
        'Sorte +10',
      ]) {
        expect(EfeitoBonus.valores(efeito), isNull, reason: efeito);
        expect(EfeitoBonus.somavel(efeito), isFalse, reason: efeito);
      }
      expect(EfeitoBonus.somavel('Crítico +384'), isTrue);
    });
  });

  group('ConjuntoNaBuild', () {
    test('ativa os bônus até o número de peças e aponta o próximo', () {
      const ConjuntoNaBuild comDuas = ConjuntoNaBuild(conjunto: conjuntoA, pecas: 2);

      expect(comDuas.bonusAtivos, [conjuntoA.bonus.first]);
      expect(comDuas.proximoBonus, conjuntoA.bonus.last);
    });

    test('sem bônus pela frente, o próximo é null', () {
      const ConjuntoNaBuild completo = ConjuntoNaBuild(conjunto: conjuntoA, pecas: 3);

      expect(completo.bonusAtivos, conjuntoA.bonus);
      expect(completo.proximoBonus, isNull);
    });
  });

  group('CalculadoraBuild.resumir', () {
    test('sem equipamento não soma nada', () {
      expect(CalculadoraBuild.resumir(const {}, catalogo), const ResumoBuild(soma: StatusPersonagem(), conjuntos: []));
    });

    test('soma o status da peça no nível de aprimoramento e os extras', () {
      final ResumoBuild resumo = CalculadoraBuild.resumir(const {
        'Parte de Cima': PecaEquipada(
          conjuntoId: 'a',
          nomePeca: 'Cima A',
          nivelAprimoramento: 4,
          extras: StatusPersonagem(valores: {AtributoPersonagem.critico: 50, AtributoPersonagem.hp: 5}),
        ),
      }, catalogo);

      expect(resumo.soma.valores, {
        AtributoPersonagem.ataqueFisico: 116,
        AtributoPersonagem.ataqueMagico: 0,
        AtributoPersonagem.defesaFisica: 58,
        AtributoPersonagem.defesaMagica: 0,
        AtributoPersonagem.hp: 16,
        AtributoPersonagem.critico: 50,
      });
      expect(resumo.conjuntos, const [ConjuntoNaBuild(conjunto: conjuntoA, pecas: 1)]);
    });

    test('soma os bônus de valor fixo do set e ignora os de porcentagem', () {
      final ResumoBuild resumo = CalculadoraBuild.resumir(const {
        'Parte de Cima': PecaEquipada(conjuntoId: 'a', nomePeca: 'Cima A'),
        'Arma': PecaEquipada(conjuntoId: 'a', nomePeca: 'Arma A'),
        'Acessório (braço)': PecaEquipada(conjuntoId: 'a', nomePeca: 'Braçadeira A'),
      }, catalogo);

      expect(resumo.soma.valorDe(AtributoPersonagem.ataqueFisico), 300);
      expect(resumo.soma.valorDe(AtributoPersonagem.critico), 384);
      expect(resumo.conjuntos.single.pecas, 3);
    });

    test('bônus de set só entra com peças suficientes', () {
      final ResumoBuild umaDeCada = CalculadoraBuild.resumir(const {
        'Parte de Cima': PecaEquipada(conjuntoId: 'b', nomePeca: 'Cima B'),
        'Arma': PecaEquipada(conjuntoId: 'a', nomePeca: 'Arma A'),
      }, catalogo);
      final ResumoBuild duasDeB = CalculadoraBuild.resumir(const {
        'Parte de Cima': PecaEquipada(conjuntoId: 'b', nomePeca: 'Cima B'),
        'Luvas': PecaEquipada(conjuntoId: 'b', nomePeca: 'Luvas B'),
      }, catalogo);

      expect(umaDeCada.soma.valorDe(AtributoPersonagem.critico), 0);
      expect(umaDeCada.conjuntos, const [
        ConjuntoNaBuild(conjunto: conjuntoA, pecas: 1),
        ConjuntoNaBuild(conjunto: conjuntoB, pecas: 1),
      ]);
      expect(duasDeB.soma.valorDe(AtributoPersonagem.hp), 7710);
      expect(duasDeB.soma.valorDe(AtributoPersonagem.resistenciaTrevas), 100);
    });

    test('ignora peça que não está no catálogo', () {
      expect(
        CalculadoraBuild.resumir(const {'Capa': PecaEquipada(conjuntoId: 'x', nomePeca: 'Capa')}, catalogo),
        const ResumoBuild(soma: StatusPersonagem(), conjuntos: []),
      );
    });

    test('nível fora da faixa conta como o limite mais próximo', () {
      final ResumoBuild resumo = CalculadoraBuild.resumir(const {
        'Luvas': PecaEquipada(conjuntoId: 'b', nomePeca: 'Luvas B', nivelAprimoramento: 99),
      }, catalogo);

      expect(resumo.soma.valorDe(AtributoPersonagem.defesaFisica), 29);
    });
  });

  group('CalculadoraBuild.simular', () {
    test('tira do print o que o equipamento atual soma e põe o do simulado', () {
      const StatusPersonagem print = StatusPersonagem(valores: {
        AtributoPersonagem.hp: 1000,
        AtributoPersonagem.critico: 500,
      });
      const ResumoBuild atual = ResumoBuild(
        soma: StatusPersonagem(valores: {AtributoPersonagem.hp: 100, AtributoPersonagem.critico: 384}),
        conjuntos: [],
      );
      const ResumoBuild simulado = ResumoBuild(
        soma: StatusPersonagem(valores: {AtributoPersonagem.hp: 300, AtributoPersonagem.movimento: 10}),
        conjuntos: [],
      );

      final StatusPersonagem resultado = CalculadoraBuild.simular(print: print, atual: atual, simulado: simulado);

      expect(resultado.valorDe(AtributoPersonagem.hp), 1200);
      expect(resultado.valorDe(AtributoPersonagem.critico), 116);
      expect(resultado.valorDe(AtributoPersonagem.movimento), 10);
      expect(resultado.atributosFaltando, isEmpty);
    });
  });
}
