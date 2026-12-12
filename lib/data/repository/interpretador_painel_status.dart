import 'dart:math';

import 'package:elsword_classico_app/models/fragmento_texto.dart';
import 'package:elsword_classico_app/models/perfil_personagem.dart';

class InterpretadorPainelStatus {
  const InterpretadorPainelStatus();

  static const Map<AtributoPersonagem, List<String>> rotulos = {
    AtributoPersonagem.hp: ['hp'],
    AtributoPersonagem.ataqueFisico: ['physicalattack'],
    AtributoPersonagem.ataqueMagico: ['magicalattack'],
    AtributoPersonagem.defesaFisica: ['physicaldefense'],
    AtributoPersonagem.defesaMagica: ['magicaldefense'],
    AtributoPersonagem.critico: ['critical'],
    AtributoPersonagem.danoAdicional: ['adddamage'],
    AtributoPersonagem.precisao: ['accuracy'],
    AtributoPersonagem.cargaDespertar: ['awkcharge'],
    AtributoPersonagem.tempoDespertar: ['awktime'],
    AtributoPersonagem.evasao: ['evasion'],
    AtributoPersonagem.reducaoDano: ['reddamage'],
    AtributoPersonagem.velocidadeAtaque: ['attackspeed'],
    AtributoPersonagem.movimento: ['movement'],
    AtributoPersonagem.velocidadePulo: ['jumpspeed'],
  };

  static const List<List<AtributoPersonagem>> grade = [
    [AtributoPersonagem.hp, AtributoPersonagem.critico, AtributoPersonagem.evasao],
    [AtributoPersonagem.ataqueFisico, AtributoPersonagem.danoAdicional, AtributoPersonagem.reducaoDano],
    [AtributoPersonagem.ataqueMagico, AtributoPersonagem.precisao, AtributoPersonagem.velocidadeAtaque],
    [AtributoPersonagem.defesaFisica, AtributoPersonagem.cargaDespertar, AtributoPersonagem.movimento],
    [AtributoPersonagem.defesaMagica, AtributoPersonagem.tempoDespertar, AtributoPersonagem.velocidadePulo],
  ];

  static const List<AtributoPersonagem> resistencias = [
    AtributoPersonagem.resistenciaFogo,
    AtributoPersonagem.resistenciaAgua,
    AtributoPersonagem.resistenciaNatureza,
    AtributoPersonagem.resistenciaVento,
    AtributoPersonagem.resistenciaLuz,
    AtributoPersonagem.resistenciaTrevas,
  ];

  static const double distanciaMaximaResistencias = 4;

  static const double distanciaMaximaEntreLinhas = 2.5;

  static const double distanciaMaximaDaColuna = 1.5;

  static const double letrasTrocadasPorRotulo = 0.3;

  static final RegExp _espacos = RegExp(r'\s+');
  static final RegExp _rotuloColadoNoNumero = RegExp(r'^(\D*[A-Za-z.])(\d.*)$');
  static final RegExp _numerico = RegExp(r'^[0-9OoIl|SB.,]+%?$');
  static final RegExp _digito = RegExp('[0-9]');
  static final RegExp _naoLetra = RegExp('[^a-z]');
  static final RegExp _naoLetraOuConfundivel = RegExp('[^A-Za-z]|[OoIlSB]');

  StatusPersonagem interpretar(List<FragmentoTexto> fragmentos) {
    final List<_Linha> linhas = _agruparEmLinhas(fragmentos);
    if (linhas.isEmpty) return const StatusPersonagem();

    final double alturaTexto = _mediana([for (final FragmentoTexto f in fragmentos) f.altura]);
    final List<List<_Achado>> achadosPorLinha = [for (final _Linha linha in linhas) _lerLinha(linha)];
    final List<int> linhasDaGrade = _linhasDaGrade(linhas, achadosPorLinha, alturaTexto);
    if (linhasDaGrade.isEmpty) return const StatusPersonagem();

    final List<List<_Achado>> achadosDaGrade = achadosPorLinha.sublist(linhasDaGrade.first, linhasDaGrade.last + 1);
    final Map<AtributoPersonagem, int> valores = {};
    for (final List<_Achado> achados in achadosDaGrade) {
      for (final _Achado achado in achados) {
        final AtributoPersonagem? atributo = achado.atributo;
        if (atributo != null) valores.putIfAbsent(atributo, () => achado.numero);
      }
    }
    _preencherPelaPosicao(valores, achadosDaGrade, alturaTexto);

    final List<int>? numerosResistencias =
        _numerosResistencias(linhas, achadosPorLinha, linhasDaGrade.last, alturaTexto);
    if (numerosResistencias != null) {
      for (int posicao = 0; posicao < resistencias.length; posicao++) {
        valores[resistencias[posicao]] = numerosResistencias[posicao];
      }
    }

    return StatusPersonagem(valores: valores);
  }

  List<_Linha> _agruparEmLinhas(List<FragmentoTexto> fragmentos) {
    final List<FragmentoTexto> ordenados = fragmentos.where((f) => f.texto.trim().isNotEmpty).toList()
      ..sort((a, b) => a.centroVertical.compareTo(b.centroVertical));
    if (ordenados.isEmpty) return [];

    final double intervaloMaximo = _mediana([for (final FragmentoTexto f in ordenados) f.altura]) * 0.6;
    final List<_Linha> linhas = [
      _Linha([ordenados.first])
    ];
    for (final FragmentoTexto fragmento in ordenados.skip(1)) {
      final double intervalo = fragmento.centroVertical - linhas.last.fragmentos.last.centroVertical;
      if (intervalo > intervaloMaximo) {
        linhas.add(_Linha([fragmento]));
      } else {
        linhas.last.fragmentos.add(fragmento);
      }
    }
    for (final _Linha linha in linhas) {
      linha.fragmentos.sort((a, b) => a.esquerda.compareTo(b.esquerda));
    }
    return linhas;
  }

  List<_Achado> _lerLinha(_Linha linha) {
    final List<_Achado> achados = [];
    final List<String> palavras = [];
    for (final FragmentoTexto fragmento in linha.fragmentos) {
      for (final String token in _tokens(fragmento.texto)) {
        final int? numero = _lerNumero(token);
        if (numero == null) {
          palavras.add(token);
          continue;
        }
        achados.add(_Achado(atributo: _reconhecerRotulo(palavras), numero: numero, direita: fragmento.direita));
        palavras.clear();
      }
    }
    return achados;
  }

  Iterable<String> _tokens(String texto) sync* {
    for (final String parte in texto.trim().split(_espacos)) {
      final RegExpMatch? colado = _rotuloColadoNoNumero.firstMatch(parte);
      if (colado != null &&
          colado.group(1)!.replaceAll(_naoLetraOuConfundivel, '').length >= 2 &&
          colado.group(2)!.length >= 2) {
        yield colado.group(1)!;
        yield colado.group(2)!;
      } else if (parte.isNotEmpty) {
        yield parte;
      }
    }
  }

  int? _lerNumero(String token) {
    if (!_numerico.hasMatch(token)) return null;
    if (!token.endsWith('%') && !_digito.hasMatch(token)) return null;
    final String digitos = token
        .replaceAll(RegExp('[.,%]'), '')
        .replaceAll(RegExp('[Oo]'), '0')
        .replaceAll(RegExp('[Il|]'), '1')
        .replaceAll('S', '5')
        .replaceAll('B', '8');
    return int.tryParse(digitos);
  }

  AtributoPersonagem? _reconhecerRotulo(List<String> palavras) {
    AtributoPersonagem? melhor;
    int menorDistancia = 1 << 30;
    bool empate = false;
    for (int inicio = 0; inicio < palavras.length; inicio++) {
      final String candidato = palavras.sublist(inicio).join().toLowerCase().replaceAll(_naoLetra, '');
      if (candidato.isEmpty) continue;
      for (final MapEntry<AtributoPersonagem, List<String>> entrada in rotulos.entries) {
        for (final String rotulo in entrada.value) {
          final int distancia = _distancia(candidato, rotulo);
          if (distancia > _tolerancia(rotulo)) continue;
          if (distancia < menorDistancia) {
            menorDistancia = distancia;
            melhor = entrada.key;
            empate = false;
          } else if (distancia == menorDistancia && entrada.key != melhor) {
            empate = true;
          }
        }
      }
    }
    return empate ? null : melhor;
  }

  int _tolerancia(String rotulo) => (rotulo.length * letrasTrocadasPorRotulo).floor();

  int _distancia(String a, String b) {
    List<int> anterior = List<int>.generate(b.length + 1, (j) => j);
    for (int i = 1; i <= a.length; i++) {
      final List<int> atual = List<int>.filled(b.length + 1, 0)..[0] = i;
      for (int j = 1; j <= b.length; j++) {
        final int custo = a[i - 1] == b[j - 1] ? 0 : 1;
        atual[j] = min(min(atual[j - 1] + 1, anterior[j] + 1), anterior[j - 1] + custo);
      }
      anterior = atual;
    }
    return anterior[b.length];
  }

  List<int> _linhasDaGrade(List<_Linha> linhas, List<List<_Achado>> achadosPorLinha, double alturaTexto) {
    int rotulosNaLinha(int indice) => achadosPorLinha[indice].where((a) => a.atributo != null).length;

    final List<int> comRotulo = [
      for (int indice = 0; indice < achadosPorLinha.length; indice++)
        if (rotulosNaLinha(indice) > 0) indice,
    ];
    final List<int> certas = comRotulo.where((indice) => rotulosNaLinha(indice) >= 2).toList();
    if (certas.isEmpty) return comRotulo;

    bool coladas(int acima, int abaixo) {
      return linhas[comRotulo[abaixo]].centro - linhas[comRotulo[acima]].centro <=
          alturaTexto * distanciaMaximaEntreLinhas;
    }

    int inicio = comRotulo.indexOf(certas.first);
    int fim = comRotulo.indexOf(certas.last);
    while (inicio > 0 && coladas(inicio - 1, inicio)) {
      inicio--;
    }
    while (fim < comRotulo.length - 1 && coladas(fim, fim + 1)) {
      fim++;
    }
    return comRotulo.sublist(inicio, fim + 1);
  }

  void _preencherPelaPosicao(
    Map<AtributoPersonagem, int> valores,
    List<List<_Achado>> achadosDaGrade,
    double alturaTexto,
  ) {
    final Map<int, List<double>> bordasPorColuna = {};
    final List<int?> linhaNaGrade = [];
    for (final List<_Achado> achados in achadosDaGrade) {
      final Map<int, int> votos = {};
      for (final _Achado achado in achados) {
        final (int, int)? lugar = _lugarNaGrade(achado.atributo);
        if (lugar == null) continue;
        votos.update(lugar.$1, (total) => total + 1, ifAbsent: () => 1);
        bordasPorColuna.putIfAbsent(lugar.$2, () => []).add(achado.direita);
      }
      linhaNaGrade.add(votos.isEmpty ? null : votos.entries.reduce((a, b) => b.value > a.value ? b : a).key);
    }
    final Map<int, double> bordaDaColuna = {
      for (final MapEntry<int, List<double>> coluna in bordasPorColuna.entries) coluna.key: _mediana(coluna.value),
    };

    for (int indice = 0; indice < achadosDaGrade.length; indice++) {
      final int? linha = linhaNaGrade[indice];
      if (linha == null) continue;
      for (final _Achado achado in achadosDaGrade[indice]) {
        if (achado.atributo != null) continue;
        final int? coluna = _colunaMaisProxima(achado.direita, bordaDaColuna, alturaTexto);
        if (coluna != null) valores.putIfAbsent(grade[linha][coluna], () => achado.numero);
      }
    }
  }

  (int, int)? _lugarNaGrade(AtributoPersonagem? atributo) {
    if (atributo == null) return null;
    for (int linha = 0; linha < grade.length; linha++) {
      final int coluna = grade[linha].indexOf(atributo);
      if (coluna >= 0) return (linha, coluna);
    }
    return null;
  }

  int? _colunaMaisProxima(double direita, Map<int, double> bordaDaColuna, double alturaTexto) {
    int? maisProxima;
    double menorDistancia = alturaTexto * distanciaMaximaDaColuna;
    for (final MapEntry<int, double> coluna in bordaDaColuna.entries) {
      final double distancia = (direita - coluna.value).abs();
      if (distancia <= menorDistancia) {
        menorDistancia = distancia;
        maisProxima = coluna.key;
      }
    }
    return maisProxima;
  }

  List<int>? _numerosResistencias(
    List<_Linha> linhas,
    List<List<_Achado>> achadosPorLinha,
    int ultimaDaGrade,
    double alturaTexto,
  ) {
    final double centroGrade = linhas[ultimaDaGrade].centro;
    for (int indice = ultimaDaGrade + 1; indice < linhas.length; indice++) {
      if (linhas[indice].centro - centroGrade > alturaTexto * distanciaMaximaResistencias) return null;
      final List<_Achado> achados = achadosPorLinha[indice];
      if (achados.length == resistencias.length && achados.every((a) => a.atributo == null)) {
        return [for (final _Achado achado in achados) achado.numero];
      }
    }
    return null;
  }

  double _mediana(List<double> valores) {
    final List<double> ordenados = [...valores]..sort();
    return ordenados[ordenados.length ~/ 2];
  }
}

class _Linha {
  _Linha(this.fragmentos);

  final List<FragmentoTexto> fragmentos;

  double get centro => fragmentos.map((f) => f.centroVertical).reduce((a, b) => a + b) / fragmentos.length;
}

class _Achado {
  const _Achado({required this.atributo, required this.numero, required this.direita});

  final AtributoPersonagem? atributo;
  final int numero;

  final double direita;
}
