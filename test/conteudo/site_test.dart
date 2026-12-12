import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/gerar_site.dart';

void main() {
  test('site/js/dados.js está em dia com assets/', () {
    final String atual = File(caminhoDadosSite).readAsStringSync().replaceAll('\r\n', '\n');

    expect(
      atual == montarDadosSite(),
      isTrue,
      reason: 'O site está desatualizado. Rode: dart run tool/gerar_site.dart',
    );
  });

  test('site/js/print_exemplo.js está em dia com o print de exemplo', () {
    final String atual = File(caminhoPrintExemploSite).readAsStringSync().replaceAll('\r\n', '\n');

    expect(
      atual == montarPrintExemploSite(),
      isTrue,
      reason: 'O site está desatualizado. Rode: dart run tool/gerar_site.dart',
    );
  });
}
