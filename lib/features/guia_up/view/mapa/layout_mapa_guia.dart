import 'dart:math' as math;
import 'dart:ui';

import 'package:elsword_classico_app/models/guia_up.dart';

enum LadoRotulo { esquerda, direita }

class ParteNoMapa {
  const ParteNoMapa({required this.parte, required this.topo});

  final ParteGuia parte;
  final double topo;
}

class RegiaoNoMapa {
  const RegiaoNoMapa({
    required this.regiao,
    required this.topo,
    required this.base,
    required this.centroEmblema,
    required this.indicePrimeiroPasso,
  });

  final RegiaoGuia regiao;

  final double topo;
  final double base;
  final Offset centroEmblema;
  final int indicePrimeiroPasso;
}

class EtapaNoMapa {
  const EtapaNoMapa({required this.passo, required this.centro, required this.lado, required this.indicePonto});

  final PassoGuia passo;
  final Offset centro;
  final LadoRotulo lado;

  final int indicePonto;
}

class LayoutMapaGuia {
  LayoutMapaGuia._({
    required this.largura,
    required this.altura,
    required this.partes,
    required this.regioes,
    required this.etapas,
    required this.chegada,
    required this.pontos,
    required this.comprimentoAcumulado,
    required this.caminho,
  });

  static const double alturaFaixaParte = 92;
  static const double alturaEmblema = 104;
  static const double alturaEtapa = 120;
  static const double alturaChegada = 150;
  static const double diametroMarcador = 56;
  static const double _margemTopo = 4;
  static const double _margemBase = 8;
  static const double _posicaoEsquerda = 0.2;
  static const double _posicaoDireita = 0.8;

  final double largura;
  final double altura;
  final List<ParteNoMapa> partes;
  final List<RegiaoNoMapa> regioes;
  final List<EtapaNoMapa> etapas;
  final Offset chegada;

  final List<Offset> pontos;

  final List<double> comprimentoAcumulado;
  final Path caminho;

  int get indicePontoChegada => pontos.length - 1;

  factory LayoutMapaGuia.calcular({required List<ParteGuia> partes, required double largura}) {
    final List<ParteNoMapa> partesNoMapa = [];
    final List<RegiaoNoMapa> regioesNoMapa = [];
    final List<EtapaNoMapa> etapasNoMapa = [];
    final List<Offset> pontos = [];
    double y = _margemTopo;
    int indicePasso = 0;

    for (final ParteGuia parte in partes) {
      partesNoMapa.add(ParteNoMapa(parte: parte, topo: y));
      y += alturaFaixaParte;

      for (final RegiaoGuia regiao in parte.regioes) {
        final double topoRegiao = y;
        final Offset centroEmblema = Offset(largura / 2, y + alturaEmblema / 2);
        final int primeiroPasso = indicePasso;
        pontos.add(centroEmblema);
        y += alturaEmblema;

        for (final EtapaGuia etapa in regiao.etapas) {
          final bool naEsquerda = indicePasso.isEven;
          final Offset centro = Offset(
            largura * (naEsquerda ? _posicaoEsquerda : _posicaoDireita),
            y + alturaEtapa / 2,
          );
          pontos.add(centro);
          etapasNoMapa.add(EtapaNoMapa(
            passo: PassoGuia(indice: indicePasso, parte: parte, regiao: regiao, etapa: etapa),
            centro: centro,
            lado: naEsquerda ? LadoRotulo.direita : LadoRotulo.esquerda,
            indicePonto: pontos.length - 1,
          ));
          indicePasso++;
          y += alturaEtapa;
        }

        regioesNoMapa.add(RegiaoNoMapa(
          regiao: regiao,
          topo: topoRegiao,
          base: y,
          centroEmblema: centroEmblema,
          indicePrimeiroPasso: primeiroPasso,
        ));
      }
    }

    final Offset chegada = Offset(largura / 2, y + alturaChegada / 2);
    pontos.add(chegada);
    y += alturaChegada + _margemBase;

    final Path caminho = Path()..moveTo(pontos.first.dx, pontos.first.dy);
    final List<double> acumulado = [0];
    for (int i = 1; i < pontos.length; i++) {
      _ligar(caminho, pontos[i - 1], pontos[i]);
      final Path trecho = Path()..moveTo(pontos[i - 1].dx, pontos[i - 1].dy);
      _ligar(trecho, pontos[i - 1], pontos[i]);
      acumulado.add(acumulado.last + trecho.computeMetrics().fold(0.0, (total, metrica) => total + metrica.length));
    }

    return LayoutMapaGuia._(
      largura: largura,
      altura: y,
      partes: partesNoMapa,
      regioes: regioesNoMapa,
      etapas: etapasNoMapa,
      chegada: chegada,
      pontos: pontos,
      comprimentoAcumulado: acumulado,
      caminho: caminho,
    );
  }

  static void _ligar(Path caminho, Offset de, Offset para) {
    final double meio = (para.dy - de.dy) / 2;
    caminho.cubicTo(de.dx, de.dy + meio, para.dx, para.dy - meio, para.dx, para.dy);
  }

  double pontoDoProgresso({required int indicePasso, required bool chegouAoFim}) {
    if (chegouAoFim) return indicePontoChegada.toDouble();
    if (etapas.isEmpty) return 0;
    return etapas[indicePasso.clamp(0, etapas.length - 1)].indicePonto.toDouble();
  }

  double comprimentoNoPonto(double ponto) {
    if (comprimentoAcumulado.length < 2) return 0;
    final double limitado = ponto.clamp(0, comprimentoAcumulado.length - 1).toDouble();
    final int inteiro = math.min(limitado.floor(), comprimentoAcumulado.length - 2);
    final double fracao = limitado - inteiro;
    return lerpDouble(comprimentoAcumulado[inteiro], comprimentoAcumulado[inteiro + 1], fracao)!;
  }
}
