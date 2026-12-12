import 'package:bloc_test/bloc_test.dart';
import 'package:elsword_classico_app/app_exceptions.dart';
import 'package:elsword_classico_app/data/repository/conjunto_repository.dart';
import 'package:elsword_classico_app/features/perfil_personagem/cubit/simulador_build_cubit.dart';
import 'package:elsword_classico_app/features/perfil_personagem/cubit/simulador_build_state.dart';
import 'package:elsword_classico_app/features/perfil_personagem/utilities/calculadora_build.dart';
import 'package:elsword_classico_app/features/perfil_personagem/utilities/catalogo_pecas.dart';
import 'package:elsword_classico_app/models/conjunto.dart';
import 'package:elsword_classico_app/models/perfil_personagem.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../catalogo_de_teste.dart' as teste;

class MockConjuntoRepository extends Mock implements ConjuntoRepository {}

void main() {
  late MockConjuntoRepository mockConjuntoRepository;

  final CatalogoPecas catalogo = CatalogoPecas(teste.conjuntosDeTeste);
  const PecaCatalogo pecaCimaB = PecaCatalogo(conjunto: teste.conjuntoB, peca: teste.cimaB);
  const PecaCatalogo pecaCimaA = PecaCatalogo(conjunto: teste.conjuntoA, peca: teste.cimaA);

  const PecaEquipada cimaA = PecaEquipada(
    conjuntoId: 'a',
    nomePeca: 'Cima A',
    nivelAprimoramento: 4,
    extras: StatusPersonagem(valores: {AtributoPersonagem.critico: 50}),
  );
  const PecaEquipada armaA = PecaEquipada(conjuntoId: 'a', nomePeca: 'Arma A');
  final PerfilPersonagem perfil = PerfilPersonagem(
    id: 'p1',
    nick: 'Nick',
    classe: 'Classe',
    status: StatusPersonagem(valores: {
      for (final AtributoPersonagem atributo in AtributoPersonagem.values) atributo: 1000,
    }),
    equipamento: const [cimaA, armaA],
  );

  setUp(() {
    mockConjuntoRepository = MockConjuntoRepository();
    when(() => mockConjuntoRepository.buscarConjuntos()).thenAnswer((_) async => teste.conjuntosDeTeste);
  });

  SimuladorBuildCubit criarCubit() => SimuladorBuildCubit(conjuntoRepository: mockConjuntoRepository, perfil: perfil);

  Future<SimuladorBuildCubit> carregado() async {
    final SimuladorBuildCubit cubit = criarCubit();
    await cubit.carregar();
    return cubit;
  }

  test('cada getter de status só é verdadeiro para o próprio status', () {
    for (final SimuladorBuildStatus status in SimuladorBuildStatus.values) {
      expect(status.isCarregando, status == SimuladorBuildStatus.carregando);
      expect(status.isSucesso, status == SimuladorBuildStatus.sucesso);
      expect(status.isErro, status == SimuladorBuildStatus.erro);
      expect(status.isEquipamentoAlterado, status == SimuladorBuildStatus.equipamentoAlterado);
      expect(status.isPerfilAlterado, status == SimuladorBuildStatus.perfilAlterado);
      expect(
        status.isMontado,
        status != SimuladorBuildStatus.carregando && status != SimuladorBuildStatus.erro,
      );
    }
  });

  test('começa carregando, sem catálogo nem encaixes', () {
    final SimuladorBuildState state = criarCubit().state;

    expect(state.status, SimuladorBuildStatus.carregando);
    expect(state.encaixes, isEmpty);
    expect(state.tipoDoEncaixe('Arma'), TipoPeca.outro);
    expect(state.pecaSimulada('Arma'), isNull);
    expect(state.simulacaoMudou, isFalse);
  });

  group('carregar', () {
    test('começa a simulação igual ao print', () async {
      final SimuladorBuildCubit cubit = await carregado();
      final SimuladorBuildState state = cubit.state;

      expect(state.status, SimuladorBuildStatus.sucesso);
      expect(state.catalogo, catalogo);
      expect(state.equipamentoAtual, {'Parte de Cima': cimaA, 'Arma': armaA});
      expect(state.equipamentoSimulado, state.equipamentoAtual);
      expect(state.statusSimulado, perfil.status);
      expect(state.statusAtual, perfil.status);
      expect(state.resumoAtual.conjuntos, const [ConjuntoNaBuild(conjunto: teste.conjuntoA, pecas: 2)]);
      expect(state.encaixes, ['Parte de Cima', 'Luvas', 'Arma', 'Acessório (braço)']);
      expect(state.tipoDoEncaixe('Luvas'), TipoPeca.luvas);
      expect(state.pecaAtual('Parte de Cima'), pecaCimaA);
      expect(state.simulacaoMudou, isFalse);
    });

    for (final (String descricao, Object erro, String mensagem) in [
      (
        'arquivo de sets ausente',
        const ConteudoArquivoNaoEncontrado(arquivo: 'x'),
        'Não foi possível encontrar a lista de sets.',
      ),
      (
        'set com erro',
        const ConteudoFormatoInvalido(arquivo: 'x', detalhe: 'set "a"'),
        'A lista de sets tem um erro: set "a".',
      ),
      ('JSON inválido', const FormatException('x'), 'A lista de sets não é um JSON válido.'),
      ('erro inesperado', Exception('x'), 'Erro inesperado ao carregar os sets.'),
    ]) {
      blocTest<SimuladorBuildCubit, SimuladorBuildState>(
        'emite erro para $descricao',
        setUp: () => when(() => mockConjuntoRepository.buscarConjuntos()).thenThrow(erro),
        build: criarCubit,
        act: (cubit) => cubit.carregar(),
        expect: () => [
          SimuladorBuildState(perfil: perfil),
          SimuladorBuildState(status: SimuladorBuildStatus.erro, perfil: perfil, mensagemErro: mensagem),
        ],
      );
    }
  });

  group('definirPeca', () {
    test('troca a peça, mantém o nível do encaixe, tira os extras e o bônus do set', () async {
      final SimuladorBuildCubit cubit = await carregado();

      cubit.definirPeca('Parte de Cima', pecaCimaB);
      final SimuladorBuildState state = cubit.state;

      expect(state.status, SimuladorBuildStatus.equipamentoAlterado);
      expect(
        state.equipamentoSimulado['Parte de Cima'],
        const PecaEquipada(conjuntoId: 'b', nomePeca: 'Cima B', nivelAprimoramento: 4),
      );
      expect(state.diferenca(AtributoPersonagem.ataqueFisico), 139 - 116);
      expect(state.diferenca(AtributoPersonagem.defesaFisica), -58);
      expect(state.diferenca(AtributoPersonagem.hp), -11);
      expect(state.diferenca(AtributoPersonagem.critico), -434);
      expect(state.encaixeMudou('Parte de Cima'), isTrue);
      expect(state.encaixeMudou('Arma'), isFalse);
      expect(state.simulacaoMudou, isTrue);
      expect(state.pecaSimulada('Parte de Cima'), pecaCimaB);
    });

    test('voltar para a peça do print traz o nível e os extras de lá', () async {
      final SimuladorBuildCubit cubit = await carregado();

      cubit
        ..definirPeca('Parte de Cima', pecaCimaB)
        ..alterarNivel('Parte de Cima', 9)
        ..definirPeca('Parte de Cima', pecaCimaA);

      expect(cubit.state.equipamentoSimulado['Parte de Cima'], cimaA);
      expect(cubit.state.statusSimulado, perfil.status);
    });

    test('escolher de novo a peça simulada mantém o nível dela', () async {
      final SimuladorBuildCubit cubit = await carregado();

      cubit
        ..definirPeca('Parte de Cima', pecaCimaB)
        ..alterarNivel('Parte de Cima', 9)
        ..definirPeca('Parte de Cima', pecaCimaB);

      expect(cubit.state.equipamentoSimulado['Parte de Cima']!.nivelAprimoramento, 9);
    });

    test('peça nula esvazia o encaixe', () async {
      final SimuladorBuildCubit cubit = await carregado();

      cubit.definirPeca('Arma', null);

      expect(cubit.state.equipamentoSimulado.keys, ['Parte de Cima']);
      expect(cubit.state.diferenca(AtributoPersonagem.ataqueMagico), -200);
    });

    test('peça em encaixe vazio entra no +0', () async {
      final SimuladorBuildCubit cubit = await carregado();

      cubit.definirPeca('Luvas', const PecaCatalogo(conjunto: teste.conjuntoB, peca: teste.luvasB));

      expect(cubit.state.equipamentoSimulado['Luvas'], const PecaEquipada(conjuntoId: 'b', nomePeca: 'Luvas B'));
    });

    test('antes de carregar não faz nada', () {
      final SimuladorBuildCubit cubit = criarCubit();

      cubit
        ..definirPeca('Parte de Cima', pecaCimaB)
        ..equiparConjunto('b')
        ..restaurar();

      expect(cubit.state, SimuladorBuildState(perfil: perfil));
    });
  });

  group('alterarNivel', () {
    test('muda o nível dentro de +0 a +12 e ignora o resto', () async {
      final SimuladorBuildCubit cubit = await carregado();

      cubit.alterarNivel('Arma', 12);
      expect(cubit.state.equipamentoSimulado['Arma']!.nivelAprimoramento, 12);
      expect(cubit.state.diferenca(AtributoPersonagem.ataqueFisico), 590 - 200);

      cubit
        ..alterarNivel('Arma', 13)
        ..alterarNivel('Arma', -1)
        ..alterarNivel('Luvas', 2);
      expect(cubit.state.equipamentoSimulado['Arma']!.nivelAprimoramento, 12);
      expect(cubit.state.equipamentoSimulado.containsKey('Luvas'), isFalse);
    });
  });

  group('equiparConjunto', () {
    test('veste todas as peças do set e ativa o bônus', () async {
      final SimuladorBuildCubit cubit = await carregado();

      cubit.equiparConjunto('b');
      final SimuladorBuildState state = cubit.state;

      expect(state.equipamentoSimulado, {
        'Parte de Cima': const PecaEquipada(conjuntoId: 'b', nomePeca: 'Cima B', nivelAprimoramento: 4),
        'Arma': armaA,
        'Luvas': const PecaEquipada(conjuntoId: 'b', nomePeca: 'Luvas B'),
      });
      expect(state.resumoSimulado.conjuntos, const [
        ConjuntoNaBuild(conjunto: teste.conjuntoA, pecas: 1),
        ConjuntoNaBuild(conjunto: teste.conjuntoB, pecas: 2),
      ]);
      expect(state.diferenca(AtributoPersonagem.resistenciaFogo), 100);
      expect(state.diferenca(AtributoPersonagem.hp), 7710 - 11);
    });

    test('conta as peças de cada set e aponta os bônus perdidos', () async {
      final SimuladorBuildCubit cubit = await carregado();
      expect(cubit.state.bonusPerdidos, isEmpty);
      expect(cubit.state.atributosAlterados, isEmpty);

      cubit.equiparConjunto('b');
      final SimuladorBuildState state = cubit.state;

      expect(state.pecasNoPrint('a'), 2);
      expect(state.pecasNaSimulacao('a'), 1);
      expect(state.pecasNoPrint('b'), 0);
      expect(state.pecasNaSimulacao('b'), 2);
      expect(state.pecasNaSimulacao('inexistente'), 0);
      expect(state.bonusPerdidos, [(conjunto: teste.conjuntoA, bonus: teste.conjuntoA.bonus.first)]);
      expect(state.atributosAlterados, [
        AtributoPersonagem.hp,
        AtributoPersonagem.ataqueFisico,
        AtributoPersonagem.defesaFisica,
        AtributoPersonagem.critico,
        for (final AtributoPersonagem atributo in AtributoPersonagem.values.sublist(15)) atributo,
      ]);
    });
  });

  group('restaurar', () {
    test('volta para o equipamento do print', () async {
      final SimuladorBuildCubit cubit = await carregado();

      cubit
        ..equiparConjunto('b')
        ..restaurar();

      expect(cubit.state.equipamentoSimulado, cubit.state.equipamentoAtual);
      expect(cubit.state.statusSimulado, perfil.status);
      expect(cubit.state.simulacaoMudou, isFalse);
    });
  });

  group('trocarPerfil', () {
    test('com o catálogo carregado, recomeça a simulação com o perfil novo', () async {
      final SimuladorBuildCubit cubit = await carregado();
      final PerfilPersonagem editado = perfil.copyWith(nick: 'Outro', equipamento: const [armaA]);

      cubit
        ..equiparConjunto('b')
        ..trocarPerfil(editado);

      expect(cubit.state.status, SimuladorBuildStatus.perfilAlterado);
      expect(cubit.state.perfil, editado);
      expect(cubit.state.equipamentoAtual, {'Arma': armaA});
      expect(cubit.state.equipamentoSimulado, {'Arma': armaA});
      expect(cubit.state.statusSimulado, editado.status);
    });

    test('antes de carregar só guarda o perfil novo', () {
      final SimuladorBuildCubit cubit = criarCubit();
      final PerfilPersonagem editado = perfil.copyWith(nick: 'Outro');

      cubit.trocarPerfil(editado);

      expect(cubit.state, SimuladorBuildState(perfil: editado));
    });
  });
}
