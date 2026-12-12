import 'package:elsword_classico_app/app_exceptions.dart';
import 'package:elsword_classico_app/data/data_providers/perfil_local_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final PerfilLocalProvider provider = PerfilLocalProvider();

  group('buscarPerfis', () {
    test('devolve lista vazia quando nada foi salvo', () async {
      SharedPreferences.setMockInitialValues({});

      expect(await provider.buscarPerfis(), isEmpty);
    });

    test('devolve o que foi salvo por salvarPerfis, na mesma ordem', () async {
      SharedPreferences.setMockInitialValues({});
      final List<Map<String, dynamic>> perfis = [
        {'id': 'b', 'nick': 'B'},
        {
          'id': 'a',
          'status': {
            'valores': {'hp': 10},
          },
        },
      ];

      await provider.salvarPerfis(perfis);

      expect(await provider.buscarPerfis(), perfis);
    });

    test('salvarPerfis substitui tudo o que estava salvo', () async {
      SharedPreferences.setMockInitialValues({});

      await provider.salvarPerfis([
        {'id': 'a'},
      ]);
      await provider.salvarPerfis([
        {'id': 'b'},
      ]);

      expect(await provider.buscarPerfis(), [
        {'id': 'b'},
      ]);
    });

    test('lança PerfisSalvosInvalidos quando a raiz não é uma lista de objetos', () {
      SharedPreferences.setMockInitialValues({PerfilLocalProvider.chave: '[{"id": "a"}, 3]'});

      expect(provider.buscarPerfis(), throwsA(isA<PerfisSalvosInvalidos>()));
    });

    test('lança FormatException quando o texto salvo não é JSON', () {
      SharedPreferences.setMockInitialValues({PerfilLocalProvider.chave: '[{'});

      expect(provider.buscarPerfis(), throwsA(isA<FormatException>()));
    });
  });
}
