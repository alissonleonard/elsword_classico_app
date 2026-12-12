'use strict';

/** Textos, ícone e cor de cada categoria de set (CategoriaConjuntoVisual). */
const CATEGORIA_VISUAL = {
  secreta: { titulo: 'Dungeons secretas', rotulo: 'Secreta', icone: 'lock_outline', cor: UI.CORES.secreta },
  henir: { titulo: 'Henir', rotulo: 'Henir', icone: 'hourglass_bottom', cor: UI.CORES.henir },
  raid: { titulo: 'Raids', rotulo: 'Raid', icone: 'groups', cor: UI.CORES.bossFinal },
};

/** Nomes de cada status de peça (AtributoItemVisual). */
const ATRIBUTO_ITEM_VISUAL = {
  ataque_fisico: { rotulo: 'Ataque Físico', curto: 'Atq. Físico', sigla: 'ATQ FÍS' },
  ataque_magico: { rotulo: 'Ataque Mágico', curto: 'Atq. Mágico', sigla: 'ATQ MÁG' },
  defesa_fisica: { rotulo: 'Defesa Física', curto: 'Def. Física', sigla: 'DEF FÍS' },
  defesa_magica: { rotulo: 'Defesa Mágica', curto: 'Def. Mágica', sigla: 'DEF MÁG' },
  hp: { rotulo: 'HP', curto: 'HP', sigla: 'HP' },
};

/** Status da peça que não são zero, como etiquetas lado a lado. */
const statusPeca = (status) =>
  h('div.etiquetas',
    Regras.atributosPresentes(status).map((atributo) =>
      h('span.etiqueta', h('span.etiqueta-rotulo', `${ATRIBUTO_ITEM_VISUAL[atributo].curto} `), h('strong', `+${status[atributo]}`))));

/** Círculo colorido com o escudo da categoria do set. */
const iconeConjunto = (categoria, tamanho, tamanhoIcone) => {
  const cor = CATEGORIA_VISUAL[categoria].cor;
  return h('span.icone-redondo', {
    style: { width: `${tamanho}px`, height: `${tamanho}px`, color: cor, background: UI.rgba(cor, 0.15), 'border-color': UI.rgba(cor, 0.6) },
  }, UI.icone('shield', tamanhoIcone));
};

const naoEncontrado = (titulo, pai, texto) => ({
  titulo,
  elemento: UI.pagina(UI.barraTopo({ titulo, pai }), UI.conteudo(UI.estadoVazio({ icone: 'search_off', texto }))),
});

Telas.conjuntos = () => {
  const grupos = Regras.agruparConjuntos(Regras.conjuntos);

  const card = (conjunto) => {
    const resumo = [
      conjunto.regiao,
      conjunto.nivelNecessario !== null ? `Nível ${conjunto.nivelNecessario}` : null,
      `${conjunto.pecas.length} peças`,
    ].filter(Boolean).join(' · ');
    return h('a.card.card-linha', { href: `#/conjunto/${encodeURIComponent(conjunto.id)}` },
      iconeConjunto(conjunto.categoria, 48, 24),
      h('span.card-textos', h('span.card-titulo', conjunto.nome), h('span.card-descricao', resumo)),
      UI.icone('chevron_right', 24, { class: 'seta' }));
  };

  return {
    titulo: 'Itens e Sets',
    elemento: UI.pagina(
      UI.barraTopo({ titulo: 'Itens e Sets' }),
      UI.conteudo(
        grupos.length
          ? [
              h('p.descricao', 'Abra um set para ver as peças, o bônus e simular o aprimoramento.'),
              grupos.map((grupo) => {
                const visual = CATEGORIA_VISUAL[grupo.categoria];
                return [
                  h('h2.cabecalho-categoria', { style: { color: visual.cor } }, UI.icone(visual.icone, 20), h('span', visual.titulo.toUpperCase())),
                  h('div.lista-cards', grupo.conjuntos.map(card)),
                ];
              }),
            ]
          : UI.estadoVazio({ icone: 'search_off', texto: 'Nenhum set cadastrado ainda.' }))),
  };
};

Telas.conjunto = (id) => {
  const conjunto = Regras.conjuntos.find((c) => c.id === id);
  if (!conjunto) return naoEncontrado('Itens e Sets', '/conjuntos', 'Esse set não está no guia.');

  const visual = CATEGORIA_VISUAL[conjunto.categoria];
  const niveis = [
    conjunto.nivelItem !== null ? `Item nível ${conjunto.nivelItem}` : null,
    conjunto.nivelNecessario !== null ? `Requer nível ${conjunto.nivelNecessario}` : null,
  ].filter(Boolean).join(' · ');

  const cardPeca = (peca, indice) =>
    h('a.card.card-peca', { href: `#/aprimoramento/${encodeURIComponent(conjunto.id)}/${indice}`, title: 'Simular o aprimoramento' },
      h('span.card-linha-interna',
        UI.iconePeca(peca.tipoPeca, 48),
        h('span.card-textos', h('span.card-titulo', peca.nome), h('span.card-descricao', peca.tipo)),
        UI.icone('trending_up', 24, { cor: UI.CORES.dourado })),
      statusPeca(peca.status));

  return {
    titulo: conjunto.nome,
    elemento: UI.pagina(
      UI.barraTopo({ titulo: conjunto.nome, pai: '/conjuntos' }),
      UI.conteudo(
        h('section.card.cabecalho-detalhe.gradiente-itens',
          UI.icone('shield', 64, { cor: visual.cor }),
          h('h2.detalhe-nome', conjunto.nome),
          conjunto.regiao ? h('p.detalhe-info', conjunto.regiao) : null,
          niveis ? h('p.detalhe-info', niveis) : null,
          h('div.detalhe-selos', UI.selo(visual.rotulo, visual.cor))),
        conjunto.comoObter ? [UI.tituloSecao('Como obter', 'construction'), h('p.paragrafo', conjunto.comoObter)] : null,
        UI.tituloSecao('Peças', 'checkroom'),
        h('p.descricao', 'Status no +0. Abra uma peça para simular o aprimoramento.'),
        h('div.lista-cards', conjunto.pecas.map(cardPeca)),
        conjunto.pecas
          .filter((peca) => peca.variantes.length)
          .map((peca) => [UI.tituloSecao(`${peca.tipo} de cada classe`, 'people_outline'), peca.variantes.map(UI.topico)]),
        conjunto.bonus.length
          ? [
              UI.tituloSecao('Bônus do set', 'auto_awesome'),
              conjunto.bonus.map((bonus) =>
                h('div.bloco-bonus', UI.selo(`${bonus.pecas} peças`, UI.CORES.dourado), bonus.efeitos.map(UI.topico))),
            ]
          : null)),
  };
};

Telas.aprimoramento = (conjuntoId, indicePeca) => {
  const conjunto = Regras.conjuntos.find((c) => c.id === conjuntoId);
  const peca = conjunto?.pecas[indicePeca];
  if (!peca) return naoEncontrado('Simulador de aprimoramento', '/conjuntos', 'Essa peça não está no guia.');

  const niveis = Regras.calcularTodosOsNiveis(peca.status);
  const nivelMaximo = niveis.length - 1;
  const atributos = Regras.atributosPresentes(peca.status);
  let nivel = 0;

  const textoNivel = h('span.nivel-grande');
  const textoPercentual = h('p.descricao.centro');
  const botaoMenos = UI.botaoIcone({ icone: 'remove', titulo: 'Diminuir nível', tonal: true, aoClicar: () => selecionar(nivel - 1) });
  const botaoMais = UI.botaoIcone({ icone: 'add', titulo: 'Aumentar nível', tonal: true, aoClicar: () => selecionar(nivel + 1) });
  const slider = h('input.slider', {
    type: 'range', min: 0, max: nivelMaximo, step: 1, value: 0, 'aria-label': 'Nível de aprimoramento',
    onInput: (evento) => selecionar(Number(evento.target.value)),
  });

  const tituloQuadro = h('div');
  const quadro = h('div.card.card-plano.quadro-aprimorado');

  const linhasTabela = niveis.map((resultado) =>
    h('button.linha-tabela', { type: 'button', onClick: () => selecionar(resultado.nivel) },
      h('span', `+${resultado.nivel}`),
      h('span', `${resultado.percentual}%`),
      atributos.map((atributo) => h('span.numero', String(resultado.status[atributo])))));

  function selecionar(novo) {
    if (novo < 0 || novo > nivelMaximo) return;
    nivel = novo;
    const resultado = niveis[nivel];
    textoNivel.textContent = `+${nivel}`;
    textoPercentual.textContent = `${resultado.percentual}% do status do +0`;
    botaoMenos.disabled = nivel === 0;
    botaoMais.disabled = nivel === nivelMaximo;
    slider.value = nivel;
    slider.style.setProperty('--progresso', `${(nivel / nivelMaximo) * 100}%`);

    tituloQuadro.replaceChildren(UI.tituloSecao(`Status no +${nivel}`, 'bar_chart'));
    quadro.replaceChildren(...atributos.map((atributo) => {
      const ganho = resultado.ganho[atributo];
      return h('div.linha-aprimorado',
        h('span.linha-aprimorado-nome', h('span', ATRIBUTO_ITEM_VISUAL[atributo].rotulo), h('small', `no +0: ${peca.status[atributo]}`)),
        h('span.linha-aprimorado-valor', String(resultado.status[atributo])),
        h('span.linha-aprimorado-ganho', { style: { color: ganho > 0 ? UI.CORES.ganho : UI.CORES.textoSecundario } }, `+${ganho}`));
    }));
    linhasTabela.forEach((linha, i) => {
      linha.classList.toggle('selecionada', i === nivel);
      linha.setAttribute('aria-pressed', String(i === nivel));
    });
  }
  selecionar(0);

  const colunas = `2fr 2fr ${atributos.map(() => '3fr').join(' ')}`;

  return {
    titulo: `${peca.nome} · Aprimoramento`,
    elemento: UI.pagina(
      UI.barraTopo({ titulo: 'Simulador de aprimoramento', pai: `/conjunto/${encodeURIComponent(conjunto.id)}` }),
      UI.conteudo(
        h('section.card.cabecalho-detalhe.compacto.gradiente-itens',
          UI.iconePeca(peca.tipoPeca, 72),
          h('h2.detalhe-nome.menor', peca.nome),
          h('p.detalhe-info', peca.tipo)),
        h('section.card.card-plano.seletor-nivel',
          h('p.rotulo-secao.centro', 'NÍVEL DE APRIMORAMENTO'),
          h('div.seletor-nivel-linha', botaoMenos, textoNivel, botaoMais),
          textoPercentual,
          slider),
        tituloQuadro,
        quadro,
        UI.tituloSecao('Todos os níveis', 'table_rows_outlined'),
        h('div.card.card-plano.tabela-niveis', { style: { '--colunas': colunas } },
          h('div.linha-tabela.cabecalho',
            h('span', 'NÍVEL'),
            h('span', '%'),
            atributos.map((atributo) => h('span.numero', ATRIBUTO_ITEM_VISUAL[atributo].sigla))),
          linhasTabela))),
  };
};
