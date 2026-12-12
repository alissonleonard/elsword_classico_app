import 'package:elsword_classico_app/models/perfil_personagem.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:json_annotation/json_annotation.dart';

void main() {
  const PerfilPersonagem perfilCompleto = PerfilPersonagem(
    id: 'p1',
    nick: 'Espadachim',
    personagem: 'Elsword',
    classe: 'Lorde Cavaleiro',
    caminhoFoto: '/fotos/p1.jpg',
    status: StatusPersonagem(valores: {
      AtributoPersonagem.hp: 258805,
      AtributoPersonagem.ataqueFisico: 22938,
      AtributoPersonagem.resistenciaTrevas: 210,
    }),
    equipamento: [
      PecaEquipada(
        conjuntoId: 'grendizado_mecanico_mk4',
        nomePeca: 'Sapatos Grendizados Mecânicos MK-4',
        nivelAprimoramento: 9,
        extras: StatusPersonagem(valores: {AtributoPersonagem.critico: 384}),
      ),
    ],
  );

  const Map<String, dynamic> jsonCompleto = {
    'id': 'p1',
    'nick': 'Espadachim',
    'personagem': 'Elsword',
    'classe': 'Lorde Cavaleiro',
    'caminho_foto': '/fotos/p1.jpg',
    'status': {
      'valores': {'hp': 258805, 'ataque_fisico': 22938, 'resistencia_trevas': 210},
    },
    'equipamento': [
      {
        'conjunto_id': 'grendizado_mecanico_mk4',
        'nome_peca': 'Sapatos Grendizados Mecânicos MK-4',
        'nivel_aprimoramento': 9,
        'extras': {
          'valores': {'critico': 384},
        },
      },
    ],
  };

  group('PerfilPersonagem JSON', () {
    test('lê o perfil completo', () {
      expect(PerfilPersonagem.fromJson(jsonCompleto), perfilCompleto);
    });

    test('grava o perfil completo com as chaves em snake_case', () {
      expect(perfilCompleto.toJson(), jsonCompleto);
    });

    test('usa os valores padrão para o que não foi salvo', () {
      final PerfilPersonagem perfil = PerfilPersonagem.fromJson(const {
        'id': 'p2',
        'nick': 'Maga',
        'classe': 'Mestra Elemental',
        'status': <String, dynamic>{},
        'equipamento': [
          {'conjunto_id': 'henir_4a_dimensao', 'nome_peca': 'Luvas'},
        ],
      });

      expect(
        perfil,
        const PerfilPersonagem(
          id: 'p2',
          nick: 'Maga',
          classe: 'Mestra Elemental',
          status: StatusPersonagem(),
          equipamento: [PecaEquipada(conjuntoId: 'henir_4a_dimensao', nomePeca: 'Luvas')],
        ),
      );
      expect(perfil.caminhoFoto, isNull);
      expect(perfil.personagem, '');
      expect(perfil.equipamento.single.nivelAprimoramento, 0);
      expect(perfil.equipamento.single.extras, const StatusPersonagem());
    });

    test('perfil salvo sem a lista de equipamento fica com equipamento vazio', () {
      final PerfilPersonagem perfil = PerfilPersonagem.fromJson(const {
        'id': 'p4',
        'nick': 'X',
        'classe': 'Y',
        'status': <String, dynamic>{},
      });

      expect(perfil.equipamento, isEmpty);
    });

    test('lança CheckedFromJsonException quando falta campo obrigatório', () {
      expect(
        () => PerfilPersonagem.fromJson(const {'id': 'p3', 'nick': 'X', 'classe': 'Y'}),
        throwsA(isA<CheckedFromJsonException>().having((e) => e.key, 'key', 'status')),
      );
    });

    test('lança CheckedFromJsonException com atributo desconhecido', () {
      expect(
        () => StatusPersonagem.fromJson(const {
          'valores': {'sorte': 10},
        }),
        throwsA(isA<CheckedFromJsonException>()),
      );
    });
  });

  group('PerfilPersonagem.copyWith', () {
    test('troca só o que foi passado', () {
      final PerfilPersonagem copia = perfilCompleto.copyWith(nick: 'Outro', id: 'p9');

      expect(copia.nick, 'Outro');
      expect(copia.id, 'p9');
      expect(copia.personagem, perfilCompleto.personagem);
      expect(copia.classe, perfilCompleto.classe);
      expect(copia.caminhoFoto, perfilCompleto.caminhoFoto);
      expect(copia.status, perfilCompleto.status);
      expect(copia.equipamento, perfilCompleto.equipamento);
    });

    test('troca classe, status e equipamento', () {
      final PerfilPersonagem copia = perfilCompleto.copyWith(
        personagem: 'Aisha',
        classe: 'Cavaleiro Rúnico',
        status: const StatusPersonagem(),
        equipamento: const [],
      );

      expect(copia.personagem, 'Aisha');
      expect(copia.classe, 'Cavaleiro Rúnico');
      expect(copia.status, const StatusPersonagem());
      expect(copia.equipamento, isEmpty);
    });

    test('permite trocar a foto por null', () {
      expect(perfilCompleto.copyWith(caminhoFoto: () => null).caminhoFoto, isNull);
      expect(perfilCompleto.copyWith(caminhoFoto: () => '/nova.jpg').caminhoFoto, '/nova.jpg');
    });
  });

  group('PerfilPersonagem.classeEPersonagem', () {
    test('junta classe e personagem', () {
      expect(perfilCompleto.classeEPersonagem, 'Lorde Cavaleiro · Elsword');
    });

    test('mostra só a classe nos perfis salvos sem personagem', () {
      expect(perfilCompleto.copyWith(personagem: '').classeEPersonagem, 'Lorde Cavaleiro');
    });
  });

  group('PecaEquipada.copyWith', () {
    const PecaEquipada peca = PecaEquipada(
      conjuntoId: 'a',
      nomePeca: 'Luvas',
      nivelAprimoramento: 3,
      extras: StatusPersonagem(valores: {AtributoPersonagem.critico: 10}),
    );

    test('troca só o que foi passado', () {
      expect(peca.copyWith(), peca);
      expect(
        peca.copyWith(nivelAprimoramento: 9),
        const PecaEquipada(
          conjuntoId: 'a',
          nomePeca: 'Luvas',
          nivelAprimoramento: 9,
          extras: StatusPersonagem(valores: {AtributoPersonagem.critico: 10}),
        ),
      );
      expect(
        peca.copyWith(extras: const StatusPersonagem()),
        const PecaEquipada(conjuntoId: 'a', nomePeca: 'Luvas', nivelAprimoramento: 3),
      );
    });
  });

  group('StatusPersonagem', () {
    const StatusPersonagem status = StatusPersonagem(valores: {
      AtributoPersonagem.hp: 100,
      AtributoPersonagem.tempoDespertar: 0,
    });

    test('valorDe devolve 0 para atributo sem valor', () {
      expect(status.valorDe(AtributoPersonagem.hp), 100);
      expect(status.valorDe(AtributoPersonagem.critico), 0);
    });

    test('temValor diferencia valor 0 de atributo sem valor', () {
      expect(status.temValor(AtributoPersonagem.tempoDespertar), isTrue);
      expect(status.temValor(AtributoPersonagem.critico), isFalse);
    });

    test('atributosFaltando lista os atributos sem valor, na ordem do painel', () {
      expect(
        status.atributosFaltando,
        AtributoPersonagem.values
            .where((a) => a != AtributoPersonagem.hp && a != AtributoPersonagem.tempoDespertar)
            .toList(),
      );
    });

    test('comValor devolve um status novo sem alterar o original', () {
      final StatusPersonagem novo = status.comValor(AtributoPersonagem.critico, 384);

      expect(novo.valorDe(AtributoPersonagem.critico), 384);
      expect(novo.valorDe(AtributoPersonagem.hp), 100);
      expect(status.temValor(AtributoPersonagem.critico), isFalse);
    });
  });
}
