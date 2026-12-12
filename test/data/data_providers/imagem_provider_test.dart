import 'dart:io';

import 'package:elsword_classico_app/data/data_providers/imagem_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory pastaTeste;
  late ImagemProvider provider;
  late File original;

  setUp(() async {
    pastaTeste = await Directory.systemTemp.createTemp('imagem_provider_test');
    provider = ImagemProvider(diretorioBase: () async => Directory(p.join(pastaTeste.path, 'app')));
    original = await File(p.join(pastaTeste.path, 'galeria', 'foto.jpg')).create(recursive: true);
    await original.writeAsBytes([1, 2, 3]);
  });

  tearDown(() async {
    await pastaTeste.delete(recursive: true);
  });

  group('guardar', () {
    test('copia a imagem para a pasta de fotos do app, mantendo a extensão', () async {
      final String copia = await provider.guardar(original.path);

      expect(p.dirname(copia), p.join(pastaTeste.path, 'app', ImagemProvider.pastaFotos));
      expect(p.extension(copia), '.jpg');
      expect(await File(copia).readAsBytes(), [1, 2, 3]);
      expect(await original.exists(), isTrue);
    });

    test('dá um nome novo a cada cópia, mesmo no mesmo instante', () async {
      provider = ImagemProvider(
        diretorioBase: () async => Directory(p.join(pastaTeste.path, 'app')),
        agoraEmMicrossegundos: () => 1000,
      );

      final String primeira = await provider.guardar(original.path);
      final String segunda = await provider.guardar(original.path);

      expect(p.basename(primeira), '1000.jpg');
      expect(p.basename(segunda), '1001.jpg');
    });
  });

  group('estaGuardada', () {
    test('só é verdadeiro para imagens dentro da pasta de fotos do app', () async {
      final String copia = await provider.guardar(original.path);

      expect(await provider.estaGuardada(copia), isTrue);
      expect(await provider.estaGuardada(original.path), isFalse);
    });
  });

  group('excluir', () {
    test('apaga a imagem guardada', () async {
      final String copia = await provider.guardar(original.path);

      await provider.excluir(copia);

      expect(await File(copia).exists(), isFalse);
    });

    test('não apaga imagem fora da pasta de fotos do app', () async {
      await provider.excluir(original.path);

      expect(await original.exists(), isTrue);
    });

    test('ignora imagem que já não existe', () async {
      final String copia = await provider.guardar(original.path);
      await File(copia).delete();

      await expectLater(provider.excluir(copia), completes);
    });
  });
}
