'use strict';

const Regras = (() => {
  /** Bosses de bosses.json com os valores padrão do model `Boss`. */
  const bosses = DADOS.bosses.map((j) => ({
    id: j.id,
    nome: j.nome,
    regiao: j.regiao,
    dungeon: j.dungeon,
    subBoss: j.sub_boss === true,
    secreta: j.secreta === true,
    nivel: j.nivel ?? null,
    descricao: j.descricao ?? null,
    mecanicas: j.mecanicas ?? [],
    dicas: j.dicas ?? [],
    drops: j.drops ?? [],
  }));

  /**
   * Agrupa em regiões e dungeons mantendo a ordem do arquivo (BossesCubit).
   * Dentro da região, as dungeons secretas vão para o fim; dentro da dungeon,
   * os sub-bosses vêm antes do boss final.
   */
  function agruparBosses(lista) {
    const regioes = new Map();
    for (const boss of lista) {
      if (!regioes.has(boss.regiao)) regioes.set(boss.regiao, new Map());
      const dungeons = regioes.get(boss.regiao);
      if (!dungeons.has(boss.dungeon)) dungeons.set(boss.dungeon, []);
      dungeons.get(boss.dungeon).push(boss);
    }

    return [...regioes].map(([nome, dungeons]) => {
      const todas = [...dungeons].map(([nomeDungeon, bossesDaDungeon]) => ({
        nome: nomeDungeon,
        secreta: bossesDaDungeon.some((boss) => boss.secreta),
        bosses: [...bossesDaDungeon.filter((boss) => boss.subBoss), ...bossesDaDungeon.filter((boss) => !boss.subBoss)],
      }));
      const ordenadas = [...todas.filter((d) => !d.secreta), ...todas.filter((d) => d.secreta)];
      return {
        nome,
        dungeons: ordenadas,
        totalBosses: ordenadas.reduce((total, dungeon) => total + dungeon.bosses.length, 0),
      };
    });
  }

  /** Os status de uma peça, na ordem em que o jogo mostra (AtributoItem). */
  const ATRIBUTOS_ITEM = ['ataque_fisico', 'ataque_magico', 'defesa_fisica', 'defesa_magica', 'hp'];

  const statusItem = (j = {}) => Object.fromEntries(ATRIBUTOS_ITEM.map((a) => [a, j[a] ?? 0]));

  /** Atributos com valor acima de zero, na ordem de ATRIBUTOS_ITEM. */
  const atributosPresentes = (status) => ATRIBUTOS_ITEM.filter((a) => status[a] > 0);

  /** Deduzido do texto do tipo (PecaConjunto.tipoPeca). */
  function tipoPeca(tipo) {
    const texto = tipo.trim().toLowerCase();
    if (texto.startsWith('acessório')) return 'acessorio';
    const tipos = {
      'parte de cima': 'parteDeCima',
      'parte de baixo': 'parteDeBaixo',
      luvas: 'luvas',
      sapatos: 'sapatos',
      arma: 'arma',
    };
    return tipos[texto] ?? 'outro';
  }

  /** Sets de conjuntos.json com os valores padrão do model `Conjunto`. */
  const conjuntos = DADOS.conjuntos.map((j) => ({
    id: j.id,
    nome: j.nome,
    categoria: j.categoria,
    regiao: j.regiao ?? null,
    comoObter: j.como_obter ?? null,
    nivelItem: j.nivel_item ?? null,
    nivelNecessario: j.nivel_necessario ?? null,
    pecas: j.pecas.map((p) => ({
      nome: p.nome,
      tipo: p.tipo,
      status: statusItem(p.status),
      variantes: p.variantes ?? [],
      tipoPeca: tipoPeca(p.tipo),
    })),
    bonus: (j.bonus ?? []).map((b) => ({ pecas: b.pecas, efeitos: b.efeitos })),
  }));

  /** Ordem do enum CategoriaConjunto. */
  const CATEGORIAS = ['secreta', 'henir', 'raid'];

  /** Um grupo por categoria; categorias sem sets ficam de fora (ConjuntosCubit). */
  function agruparConjuntos(lista) {
    return CATEGORIAS.map((categoria) => ({
      categoria,
      conjuntos: lista.filter((conjunto) => conjunto.categoria === categoria),
    })).filter((grupo) => grupo.conjuntos.length > 0);
  }

  /**
   * Regra do servidor (regra_calculo_aprimoramento.txt): status final =
   * piso(status do +0 × multiplicador), para os cinco status da peça. Os
   * multiplicadores ficam em porcentagem inteira: `valor * percentual` é
   * inteiro, então o piso da divisão por 100 sai exato (com 1.16, 100 × 1.16
   * daria 115.999… e o piso erraria).
   */
  const PERCENTUAIS_APRIMORAMENTO = [100, 103, 106, 109, 116, 123, 130, 145, 160, 175, 215, 255, 295];
  const NIVEL_MAXIMO_APRIMORAMENTO = PERCENTUAIS_APRIMORAMENTO.length - 1;

  function calcularAprimoramento(base, nivel) {
    const percentual = PERCENTUAIS_APRIMORAMENTO[nivel];
    const status = Object.fromEntries(ATRIBUTOS_ITEM.map((a) => [a, Math.floor((base[a] * percentual) / 100)]));
    const ganho = Object.fromEntries(ATRIBUTOS_ITEM.map((a) => [a, status[a] - base[a]]));
    return { nivel, percentual, status, ganho };
  }

  const calcularTodosOsNiveis = (base) =>
    PERCENTUAIS_APRIMORAMENTO.map((_, nivel) => calcularAprimoramento(base, nivel));

  const guiaUp = {
    partes: DADOS.guiaUp.partes.map((parte) => ({
      nome: parte.nome,
      regioes: parte.regioes.map((regiao) => ({
        id: regiao.id,
        nome: regiao.nome,
        etapas: regiao.etapas.map((etapa) => ({
          nivelMinimo: etapa.nivel_minimo,
          nivelMaximo: etapa.nivel_maximo,
          onde: etapa.onde,
          local: etapa.local,
          marcos: etapa.marcos ?? [],
        })),
      })),
    })),
    tempos: DADOS.guiaUp.tempos_ate_nivel_maximo ?? [],
    dicaGrupo: DADOS.guiaUp.dica_grupo ?? null,
  };

  /** Todas as etapas, na ordem do guia, com a cidade e a parte (GuiaUp.passos). */
  const passosGuia = [];
  for (const parte of guiaUp.partes) {
    for (const regiao of parte.regioes) {
      for (const etapa of regiao.etapas) passosGuia.push({ indice: passosGuia.length, parte, regiao, etapa });
    }
  }

  const NIVEL_MINIMO_GUIA = 1;
  const nivelMaximoGuia = passosGuia.length === 0 ? 1 : passosGuia[passosGuia.length - 1].etapa.nivelMaximo;

  /**
   * O último passo que começa no nível ou antes. As faixas se encostam ("9~12"
   * e "12~13"), então no nível 12 já vale a etapa seguinte.
   */
  function indicePassoDoNivel(nivel) {
    let indice = 0;
    for (const passo of passosGuia) {
      if (passo.etapa.nivelMinimo <= nivel) indice = passo.indice;
    }
    return indice;
  }

  /** Próxima etapa, depois da atual, que tem algum marco (classe, pet...). */
  const proximoPassoComMarco = (indiceAtual) =>
    passosGuia.slice(indiceAtual + 1).find((passo) => passo.etapa.marcos.length > 0) ?? null;

  const personagens = DADOS.personagens.map((p) => ({
    id: p.id,
    nome: p.nome,
    classes: p.classes.map((c) => ({ primeira: c.primeira, segunda: c.segunda })),
  }));

  /** Os 21 números do painel de status, na ordem do painel (AtributoPersonagem). */
  const ATRIBUTOS = [
    ['hp', 'HP', 'HP', 'HP'],
    ['ataque_fisico', 'Ataque Físico', 'Ataque Físico', 'Physical Attack'],
    ['ataque_magico', 'Ataque Mágico', 'Ataque Mágico', 'Magical Attack'],
    ['defesa_fisica', 'Defesa Física', 'Defesa Física', 'Physical Defense'],
    ['defesa_magica', 'Defesa Mágica', 'Defesa Mágica', 'Magical Defense'],
    ['critico', 'Crítico', 'Crítico', 'Critical'],
    ['dano_adicional', 'Dano Adicional', 'Dano Adicional', 'Add. Damage'],
    ['precisao', 'Precisão', 'Precisão', 'Accuracy'],
    ['carga_despertar', 'Carga do Despertar', 'Carga Despertar', 'Awk. Charge'],
    ['tempo_despertar', 'Tempo do Despertar (%)', 'Tempo Despertar', 'Awk. Time'],
    ['evasao', 'Evasão', 'Evasão', 'Evasion'],
    ['reducao_dano', 'Redução de Dano', 'Redução de Dano', 'Red. Damage'],
    ['velocidade_ataque', 'Velocidade de Ataque', 'Vel. de Ataque', 'Attack Speed'],
    ['movimento', 'Movimento', 'Movimento', 'Movement'],
    ['velocidade_pulo', 'Velocidade do Pulo', 'Vel. do Pulo', 'Jump Speed'],
    ['resistencia_fogo', 'Resistência a Fogo', 'Fogo', 'ícone de fogo (1º)'],
    ['resistencia_agua', 'Resistência a Água', 'Água', 'ícone de água (2º)'],
    ['resistencia_natureza', 'Resistência a Natureza', 'Natureza', 'ícone de folha (3º)'],
    ['resistencia_vento', 'Resistência a Vento', 'Vento', 'ícone de vento (4º)'],
    ['resistencia_luz', 'Resistência a Luz', 'Luz', 'ícone de sol (5º)'],
    ['resistencia_trevas', 'Resistência a Trevas', 'Trevas', 'ícone de lua (6º)'],
  ].map(([id, rotulo, rotuloCurto, rotuloNoJogo]) => ({ id, rotulo, rotuloCurto, rotuloNoJogo }));

  const atributo = (id) => ATRIBUTOS.find((a) => a.id === id);

  /** Blocos em que as telas separam os números do painel (GrupoAtributos). */
  const GRUPOS_ATRIBUTOS = [
    { titulo: 'Básicos', icone: 'favorite_border', atributos: ATRIBUTOS.slice(0, 5) },
    { titulo: 'Adicionais', icone: 'bolt', atributos: ATRIBUTOS.slice(5, 15) },
    { titulo: 'Resistências', icone: 'shield_outlined', atributos: ATRIBUTOS.slice(15) },
  ];

  /** Atributos sem valor, na ordem do painel (StatusPersonagem.atributosFaltando). */
  const atributosFaltando = (valores) => ATRIBUTOS.filter((a) => !(a.id in valores));

  const NOMES_EFEITO = {
    hp: 'hp',
    'ataque físico': 'ataque_fisico',
    'ataque mágico': 'ataque_magico',
    'defesa física': 'defesa_fisica',
    'defesa mágica': 'defesa_magica',
    crítico: 'critico',
    'dano adicional': 'dano_adicional',
    'redução de dano': 'reducao_dano',
    'velocidade de ataque': 'velocidade_ataque',
  };
  const RESISTENCIAS = ATRIBUTOS.slice(15).map((a) => a.id);

  /**
   * Quanto um efeito de bônus soma a cada atributo, ou null se ele não tem
   * valor fixo (porcentagem, chance, efeito temporário). Igual a EfeitoBonus.
   */
  function valoresEfeito(texto) {
    const limpo = texto.trim();
    const resistencia = /^\+(\d+) pontos de resistência a todos os atributos$/.exec(limpo);
    if (resistencia) return Object.fromEntries(RESISTENCIAS.map((a) => [a, Number(resistencia[1])]));

    const atributoMaisValor = /^(.+?) \+(\d+)$/.exec(limpo);
    if (!atributoMaisValor) return null;
    const id = NOMES_EFEITO[atributoMaisValor[1].toLowerCase()];
    return id ? { [id]: Number(atributoMaisValor[2]) } : null;
  }

  const efeitoSomavel = (texto) => valoresEfeito(texto) !== null;

  const ORDEM_TIPOS = ['parteDeCima', 'parteDeBaixo', 'luvas', 'sapatos', 'arma', 'acessorio', 'outro'];

  /**
   * Todas as peças dos sets, organizadas pelo lugar que ocupam (CatalogoPecas).
   * O encaixe é o texto do tipo, porque os acessórios ocupam lugares diferentes.
   * Uma peça equipada é `{ conjuntoId, nomePeca, nivel, extras: { atributo: valor } }`.
   */
  function criarCatalogo(listaConjuntos) {
    const pecas = listaConjuntos.flatMap((conjunto) =>
      conjunto.pecas.map((peca) => ({ conjunto, peca, encaixe: peca.tipo.trim() })),
    );

    const primeiras = [];
    for (const peca of pecas) {
      if (!primeiras.some((p) => p.encaixe === peca.encaixe)) primeiras.push(peca);
    }
    const encaixes = ORDEM_TIPOS.flatMap((tipo) =>
      primeiras.filter((p) => p.peca.tipoPeca === tipo).map((p) => p.encaixe),
    );

    const corresponde = (pecaCatalogo, equipada) =>
      equipada.conjuntoId === pecaCatalogo.conjunto.id && equipada.nomePeca === pecaCatalogo.peca.nome;
    const buscar = (equipada) => (equipada ? pecas.find((p) => corresponde(p, equipada)) ?? null : null);

    return {
      conjuntos: listaConjuntos,
      pecas,
      encaixes,
      corresponde,
      buscar,
      tipoDoEncaixe: (encaixe) => pecas.find((p) => p.encaixe === encaixe)?.peca.tipoPeca ?? 'outro',
      pecasDoEncaixe: (encaixe) => pecas.filter((p) => p.encaixe === encaixe),
      pecasDoConjunto: (conjuntoId) => pecas.filter((p) => p.conjunto.id === conjuntoId),

      /** Por encaixe; peças fora do catálogo ficam de fora e, no mesmo encaixe, vale a última. */
      porEncaixe(lista) {
        const resultado = {};
        for (const equipada of lista) {
          const peca = buscar(equipada);
          if (peca) resultado[peca.encaixe] = equipada;
        }
        return resultado;
      },

      /** O inverso de porEncaixe: as peças na ordem dos encaixes. */
      emLista: (porEncaixe) => encaixes.filter((encaixe) => porEncaixe[encaixe]).map((encaixe) => porEncaixe[encaixe]),
    };
  }

  const equipar = (pecaCatalogo, nivel = 0) => ({
    conjuntoId: pecaCatalogo.conjunto.id,
    nomePeca: pecaCatalogo.peca.nome,
    nivel,
    extras: {},
  });

  /** Mesma peça, mesmo nível e mesmos extras (a igualdade do Equatable). */
  function pecasIguais(a, b) {
    if (!a || !b) return a === b;
    if (a.conjuntoId !== b.conjuntoId || a.nomePeca !== b.nomePeca || a.nivel !== b.nivel) return false;
    const chavesA = Object.keys(a.extras);
    return chavesA.length === Object.keys(b.extras).length && chavesA.every((chave) => a.extras[chave] === b.extras[chave]);
  }

  const bonusAtivos = (conjuntoNaBuild) =>
    conjuntoNaBuild.conjunto.bonus.filter((bonus) => bonus.pecas <= conjuntoNaBuild.pecas);

  /**
   * O que um equipamento soma ao personagem (CalculadoraBuild.resumir): peças
   * no nível de aprimoramento, extras e bônus de set de valor fixo.
   */
  function resumirBuild(equipamento, catalogo) {
    const soma = {};
    const somar = (id, valor) => {
      soma[id] = (soma[id] ?? 0) + valor;
    };

    const pecasPorConjunto = new Map();
    for (const equipada of Object.values(equipamento)) {
      const peca = catalogo.buscar(equipada);
      if (!peca) continue;
      pecasPorConjunto.set(peca.conjunto.id, (pecasPorConjunto.get(peca.conjunto.id) ?? 0) + 1);

      const nivel = Math.min(Math.max(equipada.nivel, 0), NIVEL_MAXIMO_APRIMORAMENTO);
      const status = calcularAprimoramento(peca.peca.status, nivel).status;
      for (const id of ATRIBUTOS_ITEM) somar(id, status[id]);
      for (const [id, valor] of Object.entries(equipada.extras)) somar(id, valor);
    }

    const conjuntosNaBuild = catalogo.conjuntos
      .filter((conjunto) => pecasPorConjunto.has(conjunto.id))
      .map((conjunto) => ({ conjunto, pecas: pecasPorConjunto.get(conjunto.id) }));
    for (const conjuntoNaBuild of conjuntosNaBuild) {
      for (const bonus of bonusAtivos(conjuntoNaBuild)) {
        for (const efeito of bonus.efeitos) {
          for (const [id, valor] of Object.entries(valoresEfeito(efeito) ?? {})) somar(id, valor);
        }
      }
    }

    return { soma, conjuntos: conjuntosNaBuild };
  }

  /**
   * Status com o equipamento simulado no lugar do atual. O print mostra o total
   * do personagem, então a conta é por diferença: print − atual + simulado.
   */
  const simularBuild = (print, atual, simulado) =>
    Object.fromEntries(
      ATRIBUTOS.map(({ id }) => [id, (print[id] ?? 0) - (atual.soma[id] ?? 0) + (simulado.soma[id] ?? 0)]),
    );

  /** Número com ponto separando os milhares (258805 → "258.805"). */
  function formatarNumero(valor) {
    const digitos = String(Math.abs(valor));
    let texto = valor < 0 ? '-' : '';
    for (let i = 0; i < digitos.length; i++) {
      if (i > 0 && (digitos.length - i) % 3 === 0) texto += '.';
      texto += digitos[i];
    }
    return texto;
  }

  /** Diferença com sinal (+1.234, -56); zero fica "0". */
  const formatarDiferenca = (valor) => (valor > 0 ? `+${formatarNumero(valor)}` : formatarNumero(valor));

  return {
    bosses,
    agruparBosses,
    ATRIBUTOS_ITEM,
    atributosPresentes,
    conjuntos,
    CATEGORIAS,
    agruparConjuntos,
    PERCENTUAIS_APRIMORAMENTO,
    NIVEL_MAXIMO_APRIMORAMENTO,
    calcularAprimoramento,
    calcularTodosOsNiveis,
    guiaUp,
    passosGuia,
    NIVEL_MINIMO_GUIA,
    nivelMaximoGuia,
    indicePassoDoNivel,
    proximoPassoComMarco,
    personagens,
    ATRIBUTOS,
    atributo,
    GRUPOS_ATRIBUTOS,
    atributosFaltando,
    valoresEfeito,
    efeitoSomavel,
    criarCatalogo,
    equipar,
    pecasIguais,
    bonusAtivos,
    resumirBuild,
    simularBuild,
    formatarNumero,
    formatarDiferenca,
  };
})();
