import 'package:elsword_classico_app/data/data_providers/conjunto_asset_provider.dart';
import 'package:elsword_classico_app/data/repository/conjunto_repository.dart';
import 'package:elsword_classico_app/features/perfil_personagem/utilities/calculadora_build.dart';
import 'package:elsword_classico_app/models/conjunto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<Conjunto> conjuntos;

  setUpAll(() async {
    conjuntos = await ConjuntoRepository(conjuntoAssetProvider: ConjuntoAssetProvider()).buscarConjuntos();
  });

  test('o arquivo tem pelo menos um set', () {
    expect(conjuntos, isNotEmpty);
  });

  test('os ids não se repetem', () {
    final List<String> ids = conjuntos.map((conjunto) => conjunto.id).toList();
    final List<String> repetidos = ids.where((id) => ids.indexOf(id) != ids.lastIndexOf(id)).toSet().toList();

    expect(repetidos, isEmpty, reason: 'ids repetidos: $repetidos');
  });

  test('todo set tem peças, e nenhuma peça tem nome ou tipo em branco', () {
    final List<String> problemas = [
      for (final Conjunto conjunto in conjuntos)
        if (conjunto.pecas.isEmpty) '${conjunto.id}: sem peças',
      for (final Conjunto conjunto in conjuntos)
        for (final PecaConjunto peca in conjunto.pecas)
          if (peca.nome.trim().isEmpty || peca.tipo.trim().isEmpty) '${conjunto.id}: peça com nome ou tipo em branco',
    ];

    expect(problemas, isEmpty, reason: problemas.join('\n'));
  });

  test('nenhum status é negativo', () {
    final List<String> negativos = [
      for (final Conjunto conjunto in conjuntos)
        for (final PecaConjunto peca in conjunto.pecas)
          if ([
            peca.status.ataqueFisico,
            peca.status.ataqueMagico,
            peca.status.defesaFisica,
            peca.status.defesaMagica,
            peca.status.hp,
          ].any((valor) => valor < 0))
            '${conjunto.id}: ${peca.nome}',
    ];

    expect(negativos, isEmpty, reason: 'peças com status negativo: $negativos');
  });

  test('todo tipo de peça é conhecido, para a peça ganhar o ícone certo', () {
    final List<String> desconhecidas = [
      for (final Conjunto conjunto in conjuntos)
        for (final PecaConjunto peca in conjunto.pecas)
          if (peca.tipoPeca == TipoPeca.outro) '${conjunto.id}: ${peca.nome} (tipo "${peca.tipo}")',
    ];

    expect(desconhecidas, isEmpty, reason: 'peças com tipo desconhecido: $desconhecidas');
  });

  test('os bônus estão em ordem crescente de peças, sem repetir, e cada um tem efeito', () {
    final List<String> problemas = [];
    for (final Conjunto conjunto in conjuntos) {
      final List<int> quantidades = conjunto.bonus.map((bonus) => bonus.pecas).toList();
      for (int i = 1; i < quantidades.length; i++) {
        if (quantidades[i] <= quantidades[i - 1]) problemas.add('${conjunto.id}: bônus fora de ordem $quantidades');
      }
      for (final BonusConjunto bonus in conjunto.bonus) {
        if (bonus.pecas < 1 || bonus.efeitos.isEmpty) {
          problemas.add('${conjunto.id}: bônus de ${bonus.pecas} peças inválido');
        }
      }
    }

    expect(problemas, isEmpty, reason: problemas.join('\n'));
  });

  test('todo bônus no formato "Atributo +N" é somado pelo simulador de build', () {
    final RegExp valorFixo = RegExp(r'^[^%:]+ \+\d+$');
    final List<String> naoSomados = [
      for (final Conjunto conjunto in conjuntos)
        for (final BonusConjunto bonus in conjunto.bonus)
          for (final String efeito in bonus.efeitos)
            if (valorFixo.hasMatch(efeito.trim()) && !EfeitoBonus.somavel(efeito)) '${conjunto.id}: $efeito',
    ];

    expect(naoSomados, isEmpty, reason: naoSomados.join('\n'));
  });
}
