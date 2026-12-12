import 'dart:convert';
import 'dart:io';

const String caminhoDadosSite = 'site/js/dados.js';
const String caminhoPrintExemploSite = 'site/js/print_exemplo.js';

const String caminhoPrintExemplo = 'imagem_status/imagem1.png';

String montarDadosSite({String raiz = '.'}) {
  dynamic lerJson(String arquivo) => jsonDecode(_lerTexto('$raiz/assets/conteudo/$arquivo'));

  final List<File> pecas = Directory('$raiz/assets/icones/pecas')
      .listSync()
      .whereType<File>()
      .where((arquivo) => arquivo.path.endsWith('.svg'))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));

  final Map<String, Object?> dados = {
    'bosses': lerJson('bosses.json'),
    'conjuntos': lerJson('conjuntos.json'),
    'guiaUp': lerJson('guia_up.json'),
    'personagens': lerJson('personagens.json'),
    'svgPecas': {
      for (final File arquivo in pecas) _nomeSemExtensao(arquivo.path): _lerTexto(arquivo.path).trim(),
    },
    'svgEmblema': _lerTexto('$raiz/assets/marca/emblema.svg').trim(),
  };

  return 'const DADOS = ${const JsonEncoder.withIndent(' ').convert(dados)};\n';
}

String montarPrintExemploSite({String raiz = '.'}) {
  final String imagem = base64Encode(File('$raiz/$caminhoPrintExemplo').readAsBytesSync());
  return "const PRINT_EXEMPLO = 'data:image/png;base64,$imagem';\n";
}

String _lerTexto(String caminho) => File(caminho).readAsStringSync().replaceAll('\r\n', '\n');

String _nomeSemExtensao(String caminho) {
  final String nome = caminho.replaceAll('\\', '/').split('/').last;
  return nome.substring(0, nome.length - '.svg'.length);
}

void main() {
  File(caminhoDadosSite).writeAsStringSync(montarDadosSite());
  File(caminhoPrintExemploSite).writeAsStringSync(montarPrintExemploSite());
  stdout.writeln('$caminhoDadosSite e $caminhoPrintExemploSite atualizados.');
}
