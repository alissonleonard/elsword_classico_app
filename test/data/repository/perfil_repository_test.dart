import 'package:elsword_classico_app/app_exceptions.dart';
import 'package:elsword_classico_app/data/data_providers/imagem_provider.dart';
import 'package:elsword_classico_app/data/data_providers/leitor_texto_provider.dart';
import 'package:elsword_classico_app/data/data_providers/perfil_local_provider.dart';
import 'package:elsword_classico_app/data/repository/perfil_repository.dart';
import 'package:elsword_classico_app/models/fragmento_texto.dart';
import 'package:elsword_classico_app/models/origem_imagem.dart';
import 'package:elsword_classico_app/models/perfil_personagem.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPerfilLocalProvider extends Mock implements PerfilLocalProvider {}

class MockImagemProvider extends Mock implements ImagemProvider {}

class MockLeitorTextoProvider extends Mock implements LeitorTextoProvider {}

FragmentoTexto palavra(String texto, double esquerda) =>
    FragmentoTexto(texto: texto, esquerda: esquerda, topo: 0, direita: esquerda + 40, base: 18);

void main() {
  late MockPerfilLocalProvider mockPerfilLocalProvider;
  late MockImagemProvider mockImagemProvider;
  late MockLeitorTextoProvider mockLeitorTextoProvider;
  late PerfilRepository perfilRepository;

  const String pastaFotos = '/app/fotos_perfil';

  PerfilPersonagem perfil(String id, {String? foto}) => PerfilPersonagem(
        id: id,
        nick: 'Nick $id',
        classe: 'Classe',
        caminhoFoto: foto,
        status: const StatusPersonagem(valores: {AtributoPersonagem.hp: 100}),
      );

  void salvos(List<PerfilPersonagem> perfis) {
    when(() => mockPerfilLocalProvider.buscarPerfis())
        .thenAnswer((_) async => [for (final PerfilPersonagem p in perfis) p.toJson()]);
  }

  List<PerfilPersonagem> gravados() {
    final List<dynamic> capturados = verify(() => mockPerfilLocalProvider.salvarPerfis(captureAny())).captured;
    return [
      for (final Map<String, dynamic> json in capturados.last as List<Map<String, dynamic>>)
        PerfilPersonagem.fromJson(json),
    ];
  }

  setUp(() {
    mockPerfilLocalProvider = MockPerfilLocalProvider();
    mockImagemProvider = MockImagemProvider();
    mockLeitorTextoProvider = MockLeitorTextoProvider();
    perfilRepository = PerfilRepository(
      perfilLocalProvider: mockPerfilLocalProvider,
      imagemProvider: mockImagemProvider,
      leitorTextoProvider: mockLeitorTextoProvider,
      gerarId: () => 'id_novo',
    );

    when(() => mockPerfilLocalProvider.salvarPerfis(any())).thenAnswer((_) async {});
    when(() => mockImagemProvider.estaGuardada(any()))
        .thenAnswer((invocation) async => (invocation.positionalArguments.first as String).startsWith(pastaFotos));
    when(() => mockImagemProvider.guardar(any())).thenAnswer((_) async => '$pastaFotos/copia.jpg');
    when(() => mockImagemProvider.excluir(any())).thenAnswer((_) async {});
  });

  group('buscarPerfis', () {
    test('converte os mapas do provider em perfis, na ordem salva', () async {
      salvos([perfil('b'), perfil('a')]);

      expect(await perfilRepository.buscarPerfis(), [perfil('b'), perfil('a')]);
    });

    test('lança PerfisSalvosInvalidos com o id do perfil e o campo inválido', () {
      when(() => mockPerfilLocalProvider.buscarPerfis()).thenAnswer((_) async => [
            {'id': 'x', 'nick': 'X', 'classe': 'Y'},
          ]);

      expect(
        perfilRepository.buscarPerfis(),
        throwsA(isA<PerfisSalvosInvalidos>().having((e) => e.detalhe, 'detalhe', contains('perfil "x", campo "status"'))),
      );
    });

    test('usa a posição na lista quando o perfil inválido não tem id', () {
      when(() => mockPerfilLocalProvider.buscarPerfis()).thenAnswer((_) async => [
            {'nick': 'X'},
          ]);

      expect(
        perfilRepository.buscarPerfis(),
        throwsA(isA<PerfisSalvosInvalidos>().having((e) => e.detalhe, 'detalhe', contains('perfil "posição 0"'))),
      );
    });

    test('traduz JSON inválido em PerfisSalvosInvalidos', () {
      when(() => mockPerfilLocalProvider.buscarPerfis()).thenThrow(const FormatException('fim inesperado'));

      expect(
        perfilRepository.buscarPerfis(),
        throwsA(isA<PerfisSalvosInvalidos>().having((e) => e.detalhe, 'detalhe', contains('fim inesperado'))),
      );
    });

    test('repassa PerfisSalvosInvalidos do provider', () {
      when(() => mockPerfilLocalProvider.buscarPerfis()).thenThrow(const PerfisSalvosInvalidos(detalhe: 'raiz'));

      expect(perfilRepository.buscarPerfis(), throwsA(isA<PerfisSalvosInvalidos>()));
    });
  });

  group('salvarPerfil', () {
    test('perfil novo ganha id e vai para o fim da lista', () async {
      salvos([perfil('a')]);

      final PerfilPersonagem novo = perfil('');

      final PerfilPersonagem salvo = await perfilRepository.salvarPerfil(novo);

      expect(salvo, novo.copyWith(id: 'id_novo'));
      expect(gravados(), [perfil('a'), novo.copyWith(id: 'id_novo')]);
      verifyNever(() => mockImagemProvider.guardar(any()));
    });

    test('perfil existente é substituído no mesmo lugar', () async {
      salvos([perfil('a'), perfil('b'), perfil('c')]);
      final PerfilPersonagem editado = perfil('b').copyWith(nick: 'Editado');

      final PerfilPersonagem salvo = await perfilRepository.salvarPerfil(editado);

      expect(salvo, editado);
      expect(gravados(), [perfil('a'), editado, perfil('c')]);
    });

    test('copia a foto nova para a pasta do app', () async {
      salvos([]);

      final PerfilPersonagem salvo = await perfilRepository.salvarPerfil(perfil('', foto: '/cache/escolhida.jpg'));

      expect(salvo.caminhoFoto, '$pastaFotos/copia.jpg');
      expect(gravados().single.caminhoFoto, '$pastaFotos/copia.jpg');
      verify(() => mockImagemProvider.guardar('/cache/escolhida.jpg')).called(1);
    });

    test('não copia de novo nem apaga a foto que não mudou', () async {
      salvos([perfil('a', foto: '$pastaFotos/a.jpg')]);

      await perfilRepository.salvarPerfil(perfil('a', foto: '$pastaFotos/a.jpg').copyWith(nick: 'Novo'));

      verifyNever(() => mockImagemProvider.guardar(any()));
      verifyNever(() => mockImagemProvider.excluir(any()));
    });

    test('apaga a foto anterior depois de gravar a troca', () async {
      salvos([perfil('a', foto: '$pastaFotos/a.jpg')]);

      await perfilRepository.salvarPerfil(perfil('a', foto: '/cache/nova.jpg'));

      verifyInOrder([
        () => mockPerfilLocalProvider.salvarPerfis(any()),
        () => mockImagemProvider.excluir('$pastaFotos/a.jpg'),
      ]);
    });

    test('apaga a foto anterior quando o perfil fica sem foto', () async {
      salvos([perfil('a', foto: '$pastaFotos/a.jpg')]);

      await perfilRepository.salvarPerfil(perfil('a'));

      verify(() => mockImagemProvider.excluir('$pastaFotos/a.jpg')).called(1);
    });

    test('perfil com id que não está salvo vai para o fim da lista', () async {
      salvos([perfil('a')]);

      await perfilRepository.salvarPerfil(perfil('z'));

      expect(gravados(), [perfil('a'), perfil('z')]);
    });
  });

  group('excluirPerfil', () {
    test('remove o perfil e apaga a foto dele', () async {
      salvos([perfil('a'), perfil('b', foto: '$pastaFotos/b.jpg')]);

      await perfilRepository.excluirPerfil('b');

      expect(gravados(), [perfil('a')]);
      verify(() => mockImagemProvider.excluir('$pastaFotos/b.jpg')).called(1);
    });

    test('perfil sem foto não apaga imagem', () async {
      salvos([perfil('a')]);

      await perfilRepository.excluirPerfil('a');

      expect(gravados(), isEmpty);
      verifyNever(() => mockImagemProvider.excluir(any()));
    });

    test('id desconhecido não grava nada', () async {
      salvos([perfil('a')]);

      await perfilRepository.excluirPerfil('x');

      verifyNever(() => mockPerfilLocalProvider.salvarPerfis(any()));
    });
  });

  group('escolher imagens', () {
    test('o print de status vem no tamanho original', () async {
      when(() => mockImagemProvider.escolher(OrigemImagem.galeria)).thenAnswer((_) async => '/cache/print.png');

      expect(await perfilRepository.escolherPrintStatus(OrigemImagem.galeria), '/cache/print.png');
    });

    test('a foto do perfil vem reduzida', () async {
      when(() => mockImagemProvider.escolher(OrigemImagem.camera, larguraMaxima: PerfilRepository.tamanhoFotoPerfil))
          .thenAnswer((_) async => '/cache/foto.jpg');

      expect(await perfilRepository.escolherFotoPerfil(OrigemImagem.camera), '/cache/foto.jpg');
    });

    test('devolve null quando o jogador desiste', () async {
      when(() => mockImagemProvider.escolher(OrigemImagem.galeria)).thenAnswer((_) async => null);

      expect(await perfilRepository.escolherPrintStatus(OrigemImagem.galeria), isNull);
    });
  });

  group('lerStatus', () {
    test('devolve os números reconhecidos no print', () async {
      when(() => mockLeitorTextoProvider.lerTexto('/cache/print.png')).thenAnswer((_) async => [
            palavra('Critical', 0),
            palavra('10688', 100),
            palavra('Evasion', 200),
            palavra('256', 300),
          ]);

      expect(
        await perfilRepository.lerStatus('/cache/print.png'),
        const StatusPersonagem(valores: {AtributoPersonagem.critico: 10688, AtributoPersonagem.evasao: 256}),
      );
    });

    test('lança PainelStatusNaoReconhecido quando nada é reconhecido', () {
      when(() => mockLeitorTextoProvider.lerTexto(any())).thenAnswer((_) async => [palavra('Olá', 0)]);

      expect(perfilRepository.lerStatus('/cache/foto.jpg'), throwsA(isA<PainelStatusNaoReconhecido>()));
    });

    test('repassa a falha do leitor', () {
      when(() => mockLeitorTextoProvider.lerTexto(any())).thenThrow(const LeituraImagemFalhou(codigo: 'erro'));

      expect(perfilRepository.lerStatus('/cache/print.png'), throwsA(isA<LeituraImagemFalhou>()));
    });
  });
}
