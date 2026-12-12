'use strict';

/** A simulação sobrevive à ida até a edição, se o perfil não mudar lá. */
let simulacaoGuardada = null;

Telas.simulador = (id) => {
  const TITULO = 'Meu Personagem';
  let perfil;
  try {
    perfil = ArmazemPerfis.buscar(id);
  } catch {
    return erroPerfil(TITULO, '/perfis', MENSAGEM_PERFIS_INVALIDOS);
  }
  if (!perfil) {
    return {
      titulo: TITULO,
      elemento: UI.pagina(UI.barraTopo({ titulo: TITULO, pai: '/perfis' }),
        UI.conteudo(UI.estadoVazio({ icone: 'search_off', texto: 'Esse perfil não existe mais neste navegador.' }))),
    };
  }

  const catalogo = Regras.criarCatalogo(Regras.conjuntos);
  const equipamentoAtual = catalogo.porEncaixe(perfil.equipamento);
  const resumoAtual = Regras.resumirBuild(equipamentoAtual, catalogo);
  const reaproveitar = simulacaoGuardada?.id === id && ArmazemPerfis.iguais(simulacaoGuardada.perfil, perfil);
  let simulado = reaproveitar ? simulacaoGuardada.simulado : { ...equipamentoAtual };
  let aba = reaproveitar ? simulacaoGuardada.aba : 0;
  let resumoSimulado;
  let statusSimulado;

  const valorAtual = (atributo) => perfil.status[atributo] ?? 0;
  const diferenca = (atributo) => statusSimulado[atributo] - valorAtual(atributo);
  const encaixeMudou = (encaixe) => !Regras.pecasIguais(simulado[encaixe], equipamentoAtual[encaixe]);
  const simulacaoMudou = () => catalogo.encaixes.some(encaixeMudou);
  const pecasDoConjunto = (resumo, conjuntoId) => resumo.conjuntos.find((c) => c.conjunto.id === conjuntoId)?.pecas ?? 0;

  /** Bônus que estavam ativos no equipamento atual e a simulação desativa. */
  const bonusPerdidos = () =>
    resumoAtual.conjuntos.flatMap((naBuild) =>
      Regras.bonusAtivos(naBuild)
        .filter((bonus) => pecasDoConjunto(resumoSimulado, naBuild.conjunto.id) < bonus.pecas)
        .map((bonus) => ({ conjunto: naBuild.conjunto, bonus })));

  /**
   * A peça para o encaixe. Se é a que o personagem já vestia, vem com o nível
   * e os extras dela. Se não, entra sem extras e com o nível da peça simulada
   * que estava no encaixe (ou +0).
   */
  function equiparNoEncaixe(base, encaixe, pecaCatalogo) {
    const vestida = equipamentoAtual[encaixe];
    if (vestida && catalogo.corresponde(pecaCatalogo, vestida)) return vestida;
    const simulada = base[encaixe];
    if (simulada && catalogo.corresponde(pecaCatalogo, simulada)) return simulada;
    return Regras.equipar(pecaCatalogo, simulada?.nivel ?? 0);
  }

  function definirPeca(encaixe, pecaCatalogo) {
    const novo = { ...simulado };
    if (pecaCatalogo) novo[encaixe] = equiparNoEncaixe(simulado, encaixe, pecaCatalogo);
    else delete novo[encaixe];
    simular(novo);
  }

  function alterarNivel(encaixe, nivel) {
    const peca = simulado[encaixe];
    if (!peca || nivel < 0 || nivel > Regras.NIVEL_MAXIMO_APRIMORAMENTO) return;
    simular({ ...simulado, [encaixe]: { ...peca, nivel } });
  }

  /** Veste todas as peças do set de uma vez, cada uma no seu encaixe. */
  function equiparConjunto(conjuntoId) {
    const novo = { ...simulado };
    for (const peca of catalogo.pecasDoConjunto(conjuntoId)) novo[peca.encaixe] = equiparNoEncaixe(simulado, peca.encaixe, peca);
    simular(novo);
  }

  function simular(novo) {
    simulado = novo;
    calcular();
    desenhar();
  }

  function calcular() {
    resumoSimulado = Regras.resumirBuild(simulado, catalogo);
    statusSimulado = Regras.simularBuild(perfil.status, resumoAtual, resumoSimulado);
    simulacaoGuardada = { id, perfil, simulado, aba };
  }

  const etiquetaDiferenca = (rotulo, valor) =>
    h('span.etiqueta-diferenca', { style: { background: UI.rgba(corDiferenca(valor), 0.12) } },
      `${rotulo} `, h('strong', { style: { color: corDiferenca(valor) } }, Regras.formatarDiferenca(valor)));

  function resumoMudancas() {
    const alterados = Regras.ATRIBUTOS.filter((atributo) => diferenca(atributo.id) !== 0);
    if (!alterados.length) {
      return UI.aviso('Os números partem dos status que você salvou. Troque peças, mude o aprimoramento ou vista um '
        + 'set para ver quanto cada status muda.');
    }
    return h('div.resumo-mudancas',
      h('p.rotulo-secao', { style: { color: UI.CORES.dourado } }, 'Em relação ao atual'),
      h('div.etiquetas', alterados.map((atributo) => etiquetaDiferenca(atributo.rotuloCurto, diferenca(atributo.id)))));
  }

  function cardEncaixe(encaixe) {
    const equipada = simulado[encaixe];
    const peca = catalogo.buscar(equipada);
    const opcoes = catalogo.pecasDoEncaixe(encaixe);
    const mudou = encaixeMudou(encaixe);
    const vestida = catalogo.buscar(equipamentoAtual[encaixe]);
    return h('section.card.card-plano.card-encaixe', { class: mudou ? 'mudou' : '' },
      linhaEncaixe({
        encaixe,
        tipo: catalogo.tipoDoEncaixe(encaixe),
        peca,
        textoVazio: 'Vazio',
        opcoes,
        aoEscolher: async () => {
          const escolhida = await escolherPeca({ encaixe, opcoes, selecionada: peca });
          if (escolhida) definirPeca(encaixe, escolhida);
        },
        aoTirar: () => definirPeca(encaixe, null),
      }),
      equipada ? seletorNivelPeca(equipada.nivel, (nivel) => alterarNivel(encaixe, nivel)) : null,
      mudou
        ? h('p.nota-encaixe', vestida ? `Atual: ${vestida.peca.nome} +${equipamentoAtual[encaixe]?.nivel ?? 0}` : 'Atual: nenhuma peça do catálogo')
        : null);
  }

  const abaPecas = () => [
    resumoMudancas(),
    UI.tituloSecao('Peças', 'checkroom'),
    h('div.lista-cards', catalogo.encaixes.map(cardEncaixe)),
    UI.tituloSecao('Vestir set completo', 'auto_awesome'),
    h('div.chips', catalogo.conjuntos.map((conjunto) =>
      h('button.chip', { type: 'button', onClick: () => equiparConjunto(conjunto.id) }, UI.icone('add', 18), h('span', conjunto.nome)))),
  ];

  const abaStatus = () => [
    UI.aviso('Conta feita por diferença: o total dos seus status, menos as peças que você vestia, mais as peças da '
      + 'simulação. Bônus de set em % e efeitos com chance não entram na soma.'),
    Regras.GRUPOS_ATRIBUTOS.map((grupo) =>
      h('section.card.card-plano.tabela-status',
        h('h3.cabecalho-grupo', UI.icone(grupo.icone, 20), h('span', grupo.titulo.toUpperCase())),
        h('div.linha-status.cabecalho', h('span'), h('span', 'Atual'), h('span', 'Simulado'), h('span', 'Dif.')),
        grupo.atributos.map((atributo) => {
          const dif = diferenca(atributo.id);
          return h('div.linha-status',
            h('span.linha-status-nome', atributo.rotuloCurto),
            h('span.secundario', Regras.formatarNumero(valorAtual(atributo.id))),
            h('strong', { style: { color: dif === 0 ? UI.CORES.texto : corDiferenca(dif) } }, Regras.formatarNumero(statusSimulado[atributo.id])),
            h('span', { style: { color: corDiferenca(dif) } }, dif === 0 ? '—' : Regras.formatarDiferenca(dif)));
        }))),
  ];

  const efeitoBonus = (efeito, cor = UI.CORES.dourado) =>
    h('div.efeito-bonus', UI.icone('arrow_right', 20, { cor }),
      h('span', efeito, Regras.efeitoSomavel(efeito) ? null : h('em.nao-somado', '  não somado')));

  function cardBonus(naBuild) {
    const pecasAntes = pecasDoConjunto(resumoAtual, naBuild.conjunto.id);
    return h('section.card.card-plano.card-bonus',
      h('div.card-bonus-topo',
        h('h3.card-titulo', naBuild.conjunto.nome),
        UI.selo(naBuild.pecas === 1 ? '1 peça' : `${naBuild.pecas} peças`, UI.CORES.dourado)),
      naBuild.conjunto.bonus.length ? null : h('p.descricao', 'Este set não tem bônus cadastrado.'),
      naBuild.conjunto.bonus.map((bonus) => {
        const ativo = bonus.pecas <= naBuild.pecas;
        const novo = ativo && bonus.pecas > pecasAntes;
        const faltam = bonus.pecas - naBuild.pecas;
        return h('div.bloco-bonus-simulador', { class: ativo ? '' : 'inativo' },
          h('div.card-selos',
            UI.selo(`${bonus.pecas} peças`, ativo ? UI.CORES.dourado : UI.CORES.textoSecundario),
            novo ? UI.selo('Novo', UI.CORES.ganho) : null,
            ativo ? null : h('span.descricao.pequena', faltam === 1 ? 'falta 1 peça' : `faltam ${faltam} peças`)),
          bonus.efeitos.map((efeito) => efeitoBonus(efeito)));
      }));
  }

  function abaBonus() {
    const perdidos = bonusPerdidos();
    return [
      UI.aviso('Os efeitos marcados com "não somado" (em % ou com chance) aparecem aqui, mas ficam fora da conta dos status.'),
      resumoSimulado.conjuntos.length
        ? null
        : [h('div.espaco'), UI.aviso('Nenhuma peça de set na simulação. Escolha peças na aba "Peças".', { icone: 'inventory_2_outlined' })],
      resumoSimulado.conjuntos.length ? h('div.lista-cards.cards-bonus', resumoSimulado.conjuntos.map(cardBonus)) : null,
      perdidos.length
        ? [
            UI.tituloSecao('Bônus que você perde', 'remove_circle_outline'),
            h('div.lista-cards', perdidos.map(({ conjunto, bonus }) =>
              h('section.card.card-plano.card-perdido',
                h('h3', `${conjunto.nome} · ${bonus.pecas} peças`),
                bonus.efeitos.map((efeito) => efeitoBonus(efeito, UI.CORES.bossFinal))))),
          ]
        : null,
    ];
  }

  const ABAS = [
    { titulo: 'Peças', montar: abaPecas },
    { titulo: 'Status', montar: abaStatus },
    { titulo: 'Bônus de set', montar: abaBonus },
  ];
  const botoesAba = ABAS.map((item, i) =>
    h('button.aba', { type: 'button', role: 'tab', onClick: () => escolherAba(i) }, item.titulo));
  const areaAba = h('div.area-aba', { role: 'tabpanel' });
  const botaoRestaurar = UI.botaoIcone({ icone: 'restart_alt', titulo: 'Voltar ao equipamento atual', aoClicar: () => simular({ ...equipamentoAtual }) });
  const botaoEditar = UI.botaoIcone({ icone: 'edit_outlined', titulo: 'Editar perfil', aoClicar: () => Rotas.navegar(`/perfil/${encodeURIComponent(id)}/editar`) });

  function escolherAba(indice) {
    aba = indice;
    simulacaoGuardada = { id, perfil, simulado, aba };
    desenhar();
    window.scrollTo(0, 0);
  }

  function desenhar() {
    botoesAba.forEach((botao, i) => {
      botao.classList.toggle('ativa', i === aba);
      botao.setAttribute('aria-selected', String(i === aba));
    });
    botaoRestaurar.disabled = !simulacaoMudou();
    areaAba.replaceChildren(...[ABAS[aba].montar()].flat(Infinity).filter(Boolean));
  }

  calcular();
  desenhar();

  return {
    titulo: perfil.nick,
    elemento: UI.pagina(
      UI.barraTopo({
        titulo: h('div.titulo-perfil',
          avatarPerfil(perfil, 36),
          h('div.titulo-perfil-textos', h('span.titulo-perfil-nick', perfil.nick), h('span.titulo-perfil-classe', classeEPersonagem(perfil)))),
        pai: '/perfis',
        acoes: [botaoRestaurar, botaoEditar],
        abaixo: h('nav.abas.cheias', { role: 'tablist', 'aria-label': 'Simulador' }, botoesAba),
      }),
      UI.conteudo(areaAba)),
  };
};
