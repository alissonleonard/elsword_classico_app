import 'package:bloc_test/bloc_test.dart';
import 'package:elsword_classico_app/features/aprimoramento/cubit/aprimoramento_cubit.dart';
import 'package:elsword_classico_app/features/aprimoramento/cubit/aprimoramento_state.dart';
import 'package:elsword_classico_app/features/aprimoramento/utilities/calculadora_aprimoramento.dart';
import 'package:elsword_classico_app/models/conjunto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const PecaConjunto arma = PecaConjunto(
    nome: 'Lâmina',
    tipo: 'Arma',
    status: StatusItem(ataqueFisico: 6026, ataqueMagico: 5553, hp: 2313),
  );

  final List<ResultadoAprimoramento> niveisDaArma = CalculadoraAprimoramento.calcularTodosOsNiveis(base: arma.status);

  AprimoramentoCubit criarCubit() => AprimoramentoCubit(peca: arma);

  AprimoramentoState estadoNoNivel(int nivel) => AprimoramentoState(
        status: AprimoramentoStatus.nivelAlterado,
        peca: arma,
        niveis: niveisDaArma,
        nivel: nivel,
      );

  test('começa no +0 com todos os níveis da peça já calculados', () {
    final AprimoramentoState state = criarCubit().state;

    expect(state.status, AprimoramentoStatus.inicial);
    expect(state.nivel, 0);
    expect(state.peca, arma);
    expect(state.niveis, niveisDaArma);
    expect(state.nivelMaximo, CalculadoraAprimoramento.nivelMaximo);
  });

  group('aumentarNivel', () {
    blocTest<AprimoramentoCubit, AprimoramentoState>(
      'sobe um nível',
      build: criarCubit,
      act: (cubit) => cubit.aumentarNivel(),
      expect: () => [estadoNoNivel(1)],
    );

    blocTest<AprimoramentoCubit, AprimoramentoState>(
      'não passa do nível máximo',
      build: criarCubit,
      seed: () => estadoNoNivel(CalculadoraAprimoramento.nivelMaximo),
      act: (cubit) => cubit.aumentarNivel(),
      expect: () => <AprimoramentoState>[],
    );
  });

  group('diminuirNivel', () {
    blocTest<AprimoramentoCubit, AprimoramentoState>(
      'desce um nível',
      build: criarCubit,
      seed: () => estadoNoNivel(5),
      act: (cubit) => cubit.diminuirNivel(),
      expect: () => [estadoNoNivel(4)],
    );

    blocTest<AprimoramentoCubit, AprimoramentoState>(
      'não desce abaixo do +0',
      build: criarCubit,
      act: (cubit) => cubit.diminuirNivel(),
      expect: () => <AprimoramentoState>[],
    );
  });

  group('selecionarNivel', () {
    blocTest<AprimoramentoCubit, AprimoramentoState>(
      'vai direto para o nível escolhido, com o resultado daquele nível',
      build: criarCubit,
      act: (cubit) => cubit.selecionarNivel(7),
      verify: (cubit) {
        expect(cubit.state, estadoNoNivel(7));
        expect(cubit.state.resultado.status, const StatusItem(ataqueFisico: 8737, ataqueMagico: 8051, hp: 3353));
      },
    );

    blocTest<AprimoramentoCubit, AprimoramentoState>(
      'ignora níveis fora do intervalo',
      build: criarCubit,
      act: (cubit) => cubit
        ..selecionarNivel(-1)
        ..selecionarNivel(CalculadoraAprimoramento.nivelMaximo + 1),
      expect: () => <AprimoramentoState>[],
    );
  });
}
