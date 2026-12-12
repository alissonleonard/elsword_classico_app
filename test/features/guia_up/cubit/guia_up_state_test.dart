import 'package:elsword_classico_app/features/guia_up/cubit/guia_up_state.dart';
import 'package:elsword_classico_app/models/guia_up.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const MarcoGuia classe = MarcoGuia(tipo: TipoMarcoGuia.classe, texto: '1ª classe');
  const MarcoGuia pet = MarcoGuia(tipo: TipoMarcoGuia.pet, texto: 'Alimentar o pet');

  const GuiaUp guia = GuiaUp(
    temposAteNivelMaximo: [TempoGuia(grupo: 'Solo', tempo: '4h00')],
    partes: [
      ParteGuia(nome: 'Lurensia', regioes: [
        RegiaoGuia(id: 'elder', nome: 'Elder', etapas: [
          EtapaGuia(nivelMinimo: 2, nivelMaximo: 9, onde: 'A', local: 'A'),
          EtapaGuia(nivelMinimo: 9, nivelMaximo: 13, onde: 'B', local: 'B', marcos: [classe]),
          EtapaGuia(nivelMinimo: 13, nivelMaximo: 15, onde: 'C', local: 'C'),
          EtapaGuia(nivelMinimo: 15, nivelMaximo: 20, onde: 'D', local: 'D', marcos: [pet]),
        ]),
      ]),
    ],
  );

  GuiaUpState estadoNoNivel(int nivel) =>
      GuiaUpState(status: GuiaUpStatus.sucesso, guia: guia, passos: guia.passos, nivel: nivel);

  test('cada getter de status só é verdadeiro para o próprio status', () {
    for (final GuiaUpStatus status in GuiaUpStatus.values) {
      expect(status.isInicial, status == GuiaUpStatus.inicial);
      expect(status.isCarregando, status == GuiaUpStatus.carregando);
      expect(status.isSucesso, status == GuiaUpStatus.sucesso);
      expect(status.isErro, status == GuiaUpStatus.erro);
      expect(status.isNivelAlterado, status == GuiaUpStatus.nivelAlterado);
      expect(status.isGrupoAlterado, status == GuiaUpStatus.grupoAlterado);
    }
  });

  group('sem guia carregado', () {
    const GuiaUpState vazio = GuiaUpState();

    test('fica no nível 1, sem passo, sem tempo e sem poder mudar o nível', () {
      expect(vazio.nivelMaximo, 1);
      expect(vazio.indicePassoAtual, 0);
      expect(vazio.passoAtual, isNull);
      expect(vazio.proximoPassoComMarco, isNull);
      expect(vazio.tempos, isEmpty);
      expect(vazio.tempoSelecionado, isNull);
      expect(vazio.podeAumentar, isFalse);
      expect(vazio.podeDiminuir, isFalse);
      expect(vazio.chegouAoNivelMaximo, isFalse);
    });
  });

  group('com guia carregado', () {
    test('o passo atual segue o nível', () {
      expect(estadoNoNivel(1).passoAtual?.etapa.onde, 'A');
      expect(estadoNoNivel(9).passoAtual?.etapa.onde, 'B');
      expect(estadoNoNivel(20).passoAtual?.etapa.onde, 'D');
    });

    test('limites do nível', () {
      expect(estadoNoNivel(1).podeDiminuir, isFalse);
      expect(estadoNoNivel(1).podeAumentar, isTrue);
      expect(estadoNoNivel(20).podeAumentar, isFalse);
      expect(estadoNoNivel(20).chegouAoNivelMaximo, isTrue);
      expect(estadoNoNivel(19).chegouAoNivelMaximo, isFalse);
    });

    test('próximo marco é o da próxima etapa que tem marco, sem contar a atual', () {
      expect(estadoNoNivel(5).proximoPassoComMarco?.etapa.marcos, [classe]);
      expect(estadoNoNivel(9).proximoPassoComMarco?.etapa.marcos, [pet]);
      expect(estadoNoNivel(15).proximoPassoComMarco, isNull);
    });

    test('tempo selecionado é o do grupo escolhido', () {
      expect(estadoNoNivel(1).tempoSelecionado, const TempoGuia(grupo: 'Solo', tempo: '4h00'));
      expect(estadoNoNivel(1).copyWith(indiceGrupo: 3).tempoSelecionado, isNull);
    });
  });

  test('copyWith troca só status, nível e grupo', () {
    final GuiaUpState original = estadoNoNivel(5);
    final GuiaUpState copia = original.copyWith(status: GuiaUpStatus.grupoAlterado, nivel: 7, indiceGrupo: 0);

    expect(copia.status, GuiaUpStatus.grupoAlterado);
    expect(copia.nivel, 7);
    expect(copia.guia, original.guia);
    expect(copia.passos, original.passos);
    expect(original.copyWith(), original);
  });
}
