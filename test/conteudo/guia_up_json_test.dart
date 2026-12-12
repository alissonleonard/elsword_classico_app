import 'package:elsword_classico_app/data/data_providers/guia_up_asset_provider.dart';
import 'package:elsword_classico_app/data/repository/guia_up_repository.dart';
import 'package:elsword_classico_app/models/guia_up.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late GuiaUp guia;

  setUpAll(() async {
    guia = await GuiaUpRepository(guiaUpAssetProvider: GuiaUpAssetProvider()).buscarGuia();
  });

  test('o guia tem etapas', () {
    expect(guia.passos, isNotEmpty);
  });

  test('os ids das regiões não se repetem', () {
    final List<String> ids = [
      for (final ParteGuia parte in guia.partes)
        for (final RegiaoGuia regiao in parte.regioes) regiao.id,
    ];

    expect(ids.toSet().length, ids.length, reason: 'ids: $ids');
  });

  test('toda região tem etapa e nenhum texto está em branco', () {
    final List<String> problemas = [
      for (final ParteGuia parte in guia.partes) ...[
        if (parte.nome.trim().isEmpty) 'parte sem nome',
        for (final RegiaoGuia regiao in parte.regioes) ...[
          if (regiao.nome.trim().isEmpty || regiao.id.trim().isEmpty) 'região sem nome ou id',
          if (regiao.etapas.isEmpty) '${regiao.id}: sem etapas',
          for (final EtapaGuia etapa in regiao.etapas)
            if (etapa.onde.trim().isEmpty ||
                etapa.local.trim().isEmpty ||
                etapa.marcos.any((marco) => marco.texto.trim().isEmpty))
              '${regiao.id}: etapa ${etapa.nivelMinimo}~${etapa.nivelMaximo} com texto em branco',
        ],
      ],
    ];

    expect(problemas, isEmpty, reason: '$problemas');
  });

  test('cada faixa começa onde a anterior terminou, sem buracos nem voltas', () {
    final List<String> problemas = [];
    final List<PassoGuia> passos = guia.passos;
    for (final PassoGuia passo in passos) {
      final EtapaGuia etapa = passo.etapa;
      if (etapa.nivelMinimo >= etapa.nivelMaximo) {
        problemas.add('${passo.regiao.id} ${etapa.nivelMinimo}~${etapa.nivelMaximo}: faixa invertida');
      }
      if (passo.indice > 0 && etapa.nivelMinimo != passos[passo.indice - 1].etapa.nivelMaximo) {
        problemas.add('${passo.regiao.id} ${etapa.nivelMinimo}: não começa no fim da etapa anterior');
      }
    }

    expect(problemas, isEmpty, reason: '$problemas');
  });

  test('os tempos até o nível máximo estão preenchidos', () {
    expect(guia.temposAteNivelMaximo, isNotEmpty);
    for (final TempoGuia tempo in guia.temposAteNivelMaximo) {
      expect(tempo.grupo.trim(), isNotEmpty);
      expect(tempo.tempo.trim(), isNotEmpty);
    }
  });
}
