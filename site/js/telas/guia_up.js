'use strict';

/** Cor e ícone de cada cidade, pelo id da região (guia_up_visual.dart). */
const REGIAO_GUIA_VISUAL = {
  ruben: { cor: '#7BC67E', icone: 'forest' },
  elder: { cor: '#4FC3A1', icone: 'cottage' },
  besma: { cor: '#EF8A4C', icone: 'terrain' },
  altera: { cor: '#5EC8E5', icone: 'precision_manufacturing' },
  peyita: { cor: '#B39DDB', icone: 'temple_buddhist' },
  velder: { cor: '#F2C14E', icone: 'castle' },
  hamel: { cor: '#4F8EF7', icone: 'water' },
  sander: { cor: '#D8B46A', icone: 'wb_sunny' },
  ranox: { cor: '#E5544B', icone: 'volcano' },
};
const visualRegiaoGuia = (regiao) => REGIAO_GUIA_VISUAL[regiao.id] ?? { cor: UI.CORES.ganho, icone: 'place' };

const MARCO_GUIA_VISUAL = {
  classe: { icone: 'military_tech', cor: UI.CORES.dourado, rotulo: 'Classe' },
  pet: { icone: 'pets', cor: '#FF8FB1', rotulo: 'Pet' },
  missao: { icone: 'assignment_turned_in', cor: UI.CORES.henir, rotulo: 'Missão' },
  grupo: { icone: 'groups', cor: UI.CORES.ganho, rotulo: 'Grupo' },
};

/** Geometria do mapa (LayoutMapaGuia), para uma largura. */
function calcularLayoutGuia(largura) {
  const ALTURA_FAIXA_PARTE = 92;
  const ALTURA_EMBLEMA = 104;
  const ALTURA_ETAPA = 120;
  const ALTURA_CHEGADA = 150;

  const partes = [];
  const regioes = [];
  const etapas = [];
  const pontos = [];
  let y = 4;
  let indicePasso = 0;

  for (const parte of Regras.guiaUp.partes) {
    partes.push({ parte, topo: y });
    y += ALTURA_FAIXA_PARTE;

    for (const regiao of parte.regioes) {
      const topo = y;
      const centroEmblema = { x: largura / 2, y: y + ALTURA_EMBLEMA / 2 };
      const indicePrimeiroPasso = indicePasso;
      pontos.push(centroEmblema);
      y += ALTURA_EMBLEMA;

      for (let i = 0; i < regiao.etapas.length; i++) {
        const naEsquerda = indicePasso % 2 === 0;
        const centro = { x: largura * (naEsquerda ? 0.2 : 0.8), y: y + ALTURA_ETAPA / 2 };
        pontos.push(centro);
        etapas.push({ passo: Regras.passosGuia[indicePasso], centro, marcadorNaEsquerda: naEsquerda, indicePonto: pontos.length - 1 });
        indicePasso++;
        y += ALTURA_ETAPA;
      }

      regioes.push({ regiao, topo, base: y, centroEmblema, indicePrimeiroPasso });
    }
  }

  const chegada = { x: largura / 2, y: y + ALTURA_CHEGADA / 2 };
  pontos.push(chegada);
  y += ALTURA_CHEGADA + 8;

  const segmentos = [];
  for (let i = 1; i < pontos.length; i++) {
    const de = pontos[i - 1];
    const para = pontos[i];
    const meio = (para.y - de.y) / 2;
    segmentos.push([de, { x: de.x, y: de.y + meio }, { x: para.x, y: para.y - meio }, para]);
  }

  const AMOSTRAS = 48;
  const naCurva = ([p0, p1, p2, p3], t) => {
    const u = 1 - t;
    return {
      x: u * u * u * p0.x + 3 * u * u * t * p1.x + 3 * u * t * t * p2.x + t * t * t * p3.x,
      y: u * u * u * p0.y + 3 * u * u * t * p1.y + 3 * u * t * t * p2.y + t * t * t * p3.y,
    };
  };
  const tabelas = segmentos.map((segmento) => {
    const tabela = [0];
    let anterior = segmento[0];
    for (let k = 1; k <= AMOSTRAS; k++) {
      const atual = naCurva(segmento, k / AMOSTRAS);
      tabela.push(tabela[k - 1] + Math.hypot(atual.x - anterior.x, atual.y - anterior.y));
      anterior = atual;
    }
    return tabela;
  });
  const acumulado = [0];
  for (const tabela of tabelas) acumulado.push(acumulado[acumulado.length - 1] + tabela[AMOSTRAS]);

  const numero = (valor) => Math.round(valor * 100) / 100;
  const comando = ([, p1, p2, p3]) => `C${numero(p1.x)} ${numero(p1.y)} ${numero(p2.x)} ${numero(p2.y)} ${numero(p3.x)} ${numero(p3.y)}`;
  const inicio = `M${numero(pontos[0].x)} ${numero(pontos[0].y)}`;
  const caminho = `${inicio}${segmentos.map(comando).join('')}`;

  /** Distância na estrada para um ponto fracionado (3,5 = meio do trecho 3→4). */
  function comprimentoNoPonto(ponto) {
    if (acumulado.length < 2) return 0;
    const limitado = Math.min(Math.max(ponto, 0), acumulado.length - 1);
    const inteiro = Math.min(Math.floor(limitado), acumulado.length - 2);
    const fracao = limitado - inteiro;
    return acumulado[inteiro] + (acumulado[inteiro + 1] - acumulado[inteiro]) * fracao;
  }

  /** O pedaço da estrada do começo até `comprimento`, e onde ele termina. */
  function trechoAte(comprimento) {
    if (comprimento <= 0 || !segmentos.length) return null;
    let i = 0;
    while (i < segmentos.length - 1 && acumulado[i + 1] < comprimento) i++;
    const local = Math.min(comprimento - acumulado[i], acumulado[i + 1] - acumulado[i]);
    const tabela = tabelas[i];
    let k = 1;
    while (k < AMOSTRAS && tabela[k] < local) k++;
    const parte = tabela[k] - tabela[k - 1];
    const t = (k - 1 + (parte > 0 ? (local - tabela[k - 1]) / parte : 0)) / AMOSTRAS;

    const [p0, p1, p2, p3] = segmentos[i];
    const lerp = (a, b) => ({ x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t });
    const a = lerp(p0, p1);
    const b = lerp(p1, p2);
    const c = lerp(p2, p3);
    const d = lerp(a, b);
    const e = lerp(b, c);
    const fim = lerp(d, e);
    const parcial = `C${numero(a.x)} ${numero(a.y)} ${numero(d.x)} ${numero(d.y)} ${numero(fim.x)} ${numero(fim.y)}`;
    return { caminho: `${inicio}${segmentos.slice(0, i).map(comando).join('')}${parcial}`, ponta: fim };
  }

  return {
    largura,
    altura: y,
    partes,
    regioes,
    etapas,
    chegada,
    caminho,
    indicePontoChegada: pontos.length - 1,
    comprimentoNoPonto,
    trechoAte,
    ALTURA_FAIXA_PARTE,
    ALTURA_EMBLEMA,
    ALTURA_ETAPA,
    ALTURA_CHEGADA,
  };
}

Telas.guiaUp = () => {
  const passos = Regras.passosGuia;
  if (!passos.length) {
    return {
      titulo: 'Guia de Up',
      elemento: UI.pagina(UI.barraTopo({ titulo: 'Guia de Up' }),
        UI.conteudo(UI.estadoVazio({ icone: 'search_off', texto: 'O guia de up ainda não tem etapas.' }))),
    };
  }

  const NIVEL_MINIMO = Regras.NIVEL_MINIMO_GUIA;
  const NIVEL_MAXIMO = Regras.nivelMaximoGuia;
  let nivel = NIVEL_MINIMO;
  let indiceGrupo = 0;

  const indicePassoAtual = () => Regras.indicePassoDoNivel(nivel);
  const chegouAoFim = () => nivel >= NIVEL_MAXIMO;

  const tempos = Regras.guiaUp.tempos;
  const botoesGrupo = tempos.map((tempo, i) =>
    h('button.segmento', { type: 'button', onClick: () => selecionarGrupo(i) }, tempo.grupo));
  const resultadoTempo = h('div.tempo-resultado', { 'aria-live': 'polite' });

  function selecionarGrupo(indice) {
    indiceGrupo = indice;
    botoesGrupo.forEach((botao, i) => {
      botao.classList.toggle('selecionado', i === indice);
      botao.setAttribute('aria-pressed', String(i === indice));
    });
    const tempo = tempos[indice];
    if (!tempo) return;
    resultadoTempo.replaceChildren(h('div.tempo-troca',
      h('div.tempo-valor', `≈ ${tempo.tempo}`),
      h('div.tempo-legenda', `upando ${tempo.grupo.toLowerCase()}, do começo ao nível ${NIVEL_MAXIMO}`)));
  }

  const cardTempo = h('section.card.card-plano.card-tempo',
    h('div.card-tempo-titulo', UI.icone('timer_outlined', 24, { cor: UI.CORES.dourado }), h('h2', `Tempo até o nível ${NIVEL_MAXIMO}`)),
    tempos.length ? h('div.segmentos', { role: 'group', 'aria-label': 'Tamanho do grupo' }, botoesGrupo) : null,
    resultadoTempo,
    Regras.guiaUp.dicaGrupo
      ? h('div.dica-grupo', UI.icone('groups', 20, { cor: UI.CORES.ganho }), h('span', Regras.guiaUp.dicaGrupo))
      : null);
  selecionarGrupo(0);

  function abrirDetalhe(passo) {
    const { cor, icone } = visualRegiaoGuia(passo.regiao);
    const etapa = passo.etapa;
    const atual = passo.indice === indicePassoAtual();
    const etiqueta = (nomeIcone, texto) =>
      h('span.etiqueta-guia', { style: { background: UI.rgba(cor, 0.12), 'border-color': UI.rgba(cor, 0.4) } },
        UI.icone(nomeIcone, 16, { cor }), h('span', texto));

    UI.folha((fechar) =>
      h('div.detalhe-etapa',
        h('div.detalhe-etapa-topo',
          h('span.circulo-regiao', { style: { width: '52px', height: '52px', color: cor, background: UI.rgba(cor, 0.18), 'border-color': cor } }, UI.icone(icone)),
          h('div',
            h('p.detalhe-etapa-regiao', { style: { color: cor } }, `${passo.regiao.nome.toUpperCase()} · ${passo.parte.nome.toUpperCase()}`),
            h('h2.detalhe-etapa-local', etapa.local))),
        h('div.etiquetas', etiqueta('trending_up', `Nível ${etapa.nivelMinimo} a ${etapa.nivelMaximo}`), etiqueta('place', etapa.onde)),
        etapa.marcos.map((marco) => {
          const visual = MARCO_GUIA_VISUAL[marco.tipo];
          return h('div.marco-guia', { style: { background: UI.rgba(visual.cor, 0.1), 'border-color': UI.rgba(visual.cor, 0.45) } },
            UI.icone(visual.icone, 24, { cor: visual.cor }),
            h('div', h('p.marco-guia-tipo', { style: { color: visual.cor } }, visual.rotulo.toUpperCase()), h('p', marco.texto)));
        }),
        atual
          ? h('p.etapa-atual-aviso', UI.icone('flag'), h('span', 'Você está nesta etapa'))
          : UI.botao({
              texto: `Estou nesta etapa (Nv. ${etapa.nivelMinimo})`,
              icone: 'my_location',
              classe: 'largo',
              aoClicar: () => fechar('estou'),
            })))
      .then((resultado) => {
        if (resultado === 'estou') selecionarNivel(etapa.nivelMinimo);
      });
  }

  const mapa = h('div.mapa-guia');
  let layout = null;
  let elementosEtapas = [];
  let elementosRegioes = [];
  let elementoChegada = null;
  let trilha = null;
  let pontoTrilha = 0;
  let animacaoTrilha = 0;
  let ultimoIndice = indicePassoAtual();

  function marcadorEtapa(etapa) {
    const primeiroMarco = etapa.marcos[0];
    return h('span.marcador',
      h('span.marcador-circulo',
        primeiroMarco ? UI.icone(MARCO_GUIA_VISUAL[primeiroMarco.tipo].icone, 26) : h('span', String(etapa.nivelMinimo))),
      h('span.selo-concluida', UI.icone('check', 12)),
      h('span.plaquinha-voce', 'VOCÊ'));
  }

  function rotuloEtapa(etapa, cor) {
    const marco = etapa.marcos[0];
    const visual = marco ? MARCO_GUIA_VISUAL[marco.tipo] : null;
    return h('span.rotulo-etapa',
      h('span.faixa-nivel', { style: { color: cor, background: UI.rgba(cor, 0.18), 'border-color': UI.rgba(cor, 0.55) } },
        `Nv. ${etapa.nivelMinimo}–${etapa.nivelMaximo}`),
      h('span.rotulo-etapa-local', etapa.local),
      h('span.rotulo-etapa-onde', etapa.onde),
      visual ? h('span.rotulo-etapa-marco', { style: { color: visual.cor } }, UI.icone(visual.icone, 14), h('span', marco.texto)) : null);
  }

  function desenharMapa() {
    const largura = mapa.clientWidth;
    if (!largura || largura === layout?.largura) return;
    const primeiraVez = layout === null;
    layout = calcularLayoutGuia(largura);
    mapa.style.height = `${layout.altura}px`;

    const { s } = UI;
    const id = (nome) => `guia-${nome}`;
    const tela = { filterUnits: 'userSpaceOnUse', x: 0, y: 0, width: largura, height: layout.altura };
    const caminhoTrilha = s('path', { fill: 'none', stroke: `url(#${id('trilha')})`, 'stroke-width': 6, 'stroke-linecap': 'round' });
    const brilhoTrilha = s('path', { fill: 'none', stroke: UI.rgba(UI.CORES.dourado, 0.28), 'stroke-width': 18, 'stroke-linecap': 'round', filter: `url(#${id('brilho')})` });
    const ponta = s('g', { class: 'ponta-trilha' },
      s('circle', { r: 18, fill: UI.rgba(UI.CORES.dourado, 0.55), filter: `url(#${id('brilho-ponta')})` }),
      s('circle', { r: 7, fill: '#FFFFFF' }),
      s('circle', { r: 7, fill: 'none', stroke: UI.CORES.dourado, 'stroke-width': 2.5 }));
    trilha = { caminhoTrilha, brilhoTrilha, ponta };

    const fundo = s('svg', { class: 'mapa-fundo', width: largura, height: layout.altura, viewBox: `0 0 ${largura} ${layout.altura}`, 'aria-hidden': 'true' },
      s('defs', {},
        s('pattern', { id: id('pontos'), width: 26, height: 26, patternUnits: 'userSpaceOnUse' },
          s('circle', { cx: 13, cy: 13, r: 1.2, fill: 'rgba(255, 255, 255, 0.035)' })),
        layout.regioes.map((regiao, i) => {
          const cor = visualRegiaoGuia(regiao.regiao).cor;
          return s('linearGradient', { id: id(`faixa-${i}`), x1: 0, y1: 0, x2: 0, y2: 1 },
            [[0, 0], [0.15, 0.14], [0.85, 0.1], [1, 0]].map(([offset, alfa]) => s('stop', { offset, 'stop-color': cor, 'stop-opacity': alfa })));
        }),
        s('linearGradient', { id: id('trilha'), gradientUnits: 'userSpaceOnUse', x1: 0, y1: 0, x2: 0, y2: layout.altura },
          s('stop', { offset: 0, 'stop-color': '#FFE6A3' }),
          s('stop', { offset: 0.5, 'stop-color': UI.CORES.dourado }),
          s('stop', { offset: 1, 'stop-color': '#FFB347' })),
        s('filter', { id: id('brilho'), ...tela }, s('feGaussianBlur', { stdDeviation: 6 })),
        s('filter', { id: id('brilho-ponta'), ...tela }, s('feGaussianBlur', { stdDeviation: 8 }))),
      s('rect', { width: largura, height: layout.altura, fill: `url(#${id('pontos')})` }),
      layout.regioes.map((regiao, i) =>
        s('rect', { x: 0, y: regiao.topo, width: largura, height: regiao.base - regiao.topo, rx: 28, fill: `url(#${id(`faixa-${i}`)})` })),
      s('path', { d: layout.caminho, fill: 'none', stroke: 'rgba(0, 0, 0, 0.28)', 'stroke-width': 22, 'stroke-linecap': 'round' }),
      s('path', { d: layout.caminho, fill: 'none', stroke: '#2B2C4D', 'stroke-width': 14, 'stroke-linecap': 'round' }),
      s('path', { d: layout.caminho, fill: 'none', stroke: 'rgba(255, 255, 255, 0.22)', 'stroke-width': 2, 'stroke-linecap': 'round', 'stroke-dasharray': '9 9' }),
      brilhoTrilha,
      caminhoTrilha,
      ponta);

    const faixas = layout.partes.map(({ parte, topo }) => {
      const etapasDaParte = parte.regioes.flatMap((regiao) => regiao.etapas);
      const trajeto = parte.regioes.length
        ? [
            `${parte.regioes[0].nome} a ${parte.regioes[parte.regioes.length - 1].nome}`,
            etapasDaParte.length ? `Nv. ${etapasDaParte[0].nivelMinimo}–${etapasDaParte[etapasDaParte.length - 1].nivelMaximo}` : null,
          ].filter(Boolean).join(' · ')
        : '';
      return h('div.faixa-parte', { style: { top: `${topo}px`, height: `${layout.ALTURA_FAIXA_PARTE}px` } },
        h('span.faixa-parte-linha'),
        h('div.faixa-parte-placa', h('h2', parte.nome.toUpperCase()), trajeto ? h('p', trajeto) : null),
        h('span.faixa-parte-linha.invertida'));
    });

    elementosRegioes = layout.regioes.map((regiaoNoMapa) => {
      const { regiao } = regiaoNoMapa;
      const { cor, icone } = visualRegiaoGuia(regiao);
      const quantidade = regiao.etapas.length;
      const faixa = quantidade
        ? `Nv. ${regiao.etapas[0].nivelMinimo}–${regiao.etapas[quantidade - 1].nivelMaximo} · ${quantidade} ${quantidade === 1 ? 'etapa' : 'etapas'}`
        : '';
      const placa = h('div.placa-regiao', {
        style: {
          '--cor': cor,
          '--brilho': UI.rgba(cor, 0.45),
          background: `linear-gradient(to bottom right, ${UI.misturar(cor, '#000000', 0.25)}, ${UI.misturar(cor, '#000000', 0.6)})`,
          'border-color': UI.rgba(cor, 0.9),
        },
      },
        h('span.placa-regiao-icone', UI.icone(icone, 22)),
        h('span.placa-regiao-textos', h('span.placa-regiao-nome', regiao.nome.toUpperCase()), faixa ? h('span.placa-regiao-faixa', faixa) : null));
      const linha = h('div.linha-regiao', { style: { top: `${regiaoNoMapa.centroEmblema.y - layout.ALTURA_EMBLEMA / 2}px`, height: `${layout.ALTURA_EMBLEMA}px` } }, placa);
      return { linha, placa, indicePrimeiroPasso: regiaoNoMapa.indicePrimeiroPasso };
    });

    elementosEtapas = layout.etapas.map((etapaNoMapa) => {
      const { passo, centro, marcadorNaEsquerda } = etapaNoMapa;
      const { cor } = visualRegiaoGuia(passo.regiao);
      const raio = 28;
      const atraso = Math.min(passo.indice * 0.05, 0.55) * 1100;
      return h('button.etapa-mapa', {
        type: 'button',
        class: marcadorNaEsquerda ? 'marcador-esquerda' : 'marcador-direita',
        'aria-label': `Nível ${passo.etapa.nivelMinimo} a ${passo.etapa.nivelMaximo}: ${passo.etapa.local}. Ver detalhes`,
        style: {
          '--cor': cor,
          '--atraso': `${primeiraVez ? atraso : 0}ms`,
          '--duracao-entrada': primeiraVez ? '495ms' : '0ms',
          top: `${centro.y - layout.ALTURA_ETAPA / 2}px`,
          height: `${layout.ALTURA_ETAPA}px`,
          'padding-left': marcadorNaEsquerda ? `${centro.x - raio}px` : '8px',
          'padding-right': marcadorNaEsquerda ? '8px' : `${largura - centro.x - raio}px`,
        },
        onClick: () => abrirDetalhe(passo),
      }, marcadorEtapa(passo.etapa), rotuloEtapa(passo.etapa, cor));
    });

    elementoChegada = h('div.chegada-mapa', { style: { top: `${layout.chegada.y - layout.ALTURA_CHEGADA / 2}px`, height: `${layout.ALTURA_CHEGADA}px` } },
      h('span.trofeu', UI.icone('emoji_events', 40)),
      h('p.chegada-nivel', `NÍVEL ${NIVEL_MAXIMO}`),
      h('p.chegada-texto'));

    mapa.replaceChildren(fundo, ...faixas, ...elementosRegioes.map((r) => r.linha), ...elementosEtapas, elementoChegada);
    atualizarMapa();
    if (primeiraVez) animarTrilha();
    else desenharTrilha(alvoTrilha());
  }

  const alvoTrilha = () =>
    chegouAoFim() ? layout.indicePontoChegada : layout.etapas[Math.min(indicePassoAtual(), layout.etapas.length - 1)].indicePonto;

  function desenharTrilha(ponto) {
    pontoTrilha = ponto;
    const trecho = layout.trechoAte(layout.comprimentoNoPonto(ponto));
    trilha.caminhoTrilha.setAttribute('d', trecho?.caminho ?? '');
    trilha.brilhoTrilha.setAttribute('d', trecho?.caminho ?? '');
    trilha.ponta.style.display = trecho ? '' : 'none';
    if (trecho) trilha.ponta.setAttribute('transform', `translate(${trecho.ponta.x} ${trecho.ponta.y})`);
  }

  /** Anda com a trilha até a etapa atual, de onde ela estiver (900 ms). */
  function animarTrilha() {
    cancelAnimationFrame(animacaoTrilha);
    const de = pontoTrilha;
    const para = alvoTrilha();
    const inicio = performance.now();
    const passo = (agora) => {
      const t = Math.min((agora - inicio) / 900, 1);
      desenharTrilha(de + (para - de) * Curvas.easeInOutCubic(t));
      if (t < 1) animacaoTrilha = requestAnimationFrame(passo);
    };
    animacaoTrilha = requestAnimationFrame(passo);
  }

  function atualizarMapa() {
    const atual = indicePassoAtual();
    elementosEtapas.forEach((elemento, i) => {
      elemento.classList.toggle('concluida', i < atual);
      elemento.classList.toggle('atual', i === atual);
      elemento.classList.toggle('futura', i > atual);
    });
    for (const regiao of elementosRegioes) regiao.placa.classList.toggle('alcancada', atual >= regiao.indicePrimeiroPasso);
    elementoChegada.classList.toggle('alcancada', chegouAoFim());
    elementoChegada.querySelector('.chegada-texto').textContent = chegouAoFim() ? 'Guia completo!' : 'Fim do guia';
  }

  /** Rola até a etapa, no meio da parte da tela entre o topo e o painel. */
  function rolarAteEtapa(indice) {
    const elemento = elementosEtapas[indice];
    if (!elemento) return;
    const topo = document.querySelector('.barra-topo')?.offsetHeight ?? 0;
    const visivel = window.innerHeight - painel.offsetHeight - topo;
    const caixa = elemento.getBoundingClientRect();
    const semMovimento = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    window.scrollTo({ top: window.scrollY + caixa.top + caixa.height / 2 - topo - visivel / 2, behavior: semMovimento ? 'auto' : 'smooth' });
  }

  const numeroNivel = h('div.painel-numero', { 'aria-live': 'polite' });
  const botaoMenos = UI.botaoIcone({ icone: 'remove', titulo: 'Diminuir nível', tonal: true, aoClicar: () => selecionarNivel(nivel - 1) });
  const botaoMais = UI.botaoIcone({ icone: 'add', titulo: 'Aumentar nível', tonal: true, aoClicar: () => selecionarNivel(nivel + 1) });
  const slider = NIVEL_MAXIMO > NIVEL_MINIMO
    ? h('input.slider', {
        type: 'range', min: NIVEL_MINIMO, max: NIVEL_MAXIMO, step: 1, value: nivel, 'aria-label': 'Seu nível',
        onInput: (evento) => selecionarNivel(Number(evento.target.value)),
      })
    : null;
  const resumo = h('div.resumo-passo');
  let chaveResumo = null;

  function desenharResumo() {
    const fim = chegouAoFim();
    const chave = fim ? -1 : indicePassoAtual();
    if (chave === chaveResumo) return;
    chaveResumo = chave;

    const passo = passos[indicePassoAtual()];
    const cor = fim ? UI.CORES.dourado : visualRegiaoGuia(passo.regiao).cor;
    const proximo = fim ? null : Regras.proximoPassoComMarco(passo.indice);
    const proximoMarco = proximo?.etapa.marcos[0];
    const visualProximo = proximoMarco ? MARCO_GUIA_VISUAL[proximoMarco.tipo] : null;

    resumo.replaceChildren(h('div.resumo-passo-conteudo',
      h('span.circulo-regiao', { style: { width: '44px', height: '44px', color: cor, background: UI.rgba(cor, 0.18), 'border-color': cor } },
        UI.icone(fim ? 'emoji_events' : visualRegiaoGuia(passo.regiao).icone, 22)),
      h('div.resumo-passo-textos',
        h('p.resumo-passo-faixa', { style: { color: cor } },
          fim ? 'NÍVEL MÁXIMO' : `${passo.regiao.nome.toUpperCase()} · NV. ${passo.etapa.nivelMinimo}–${passo.etapa.nivelMaximo}`),
        h('p.resumo-passo-local', fim ? 'Você completou o guia de up!' : passo.etapa.local),
        fim ? null : h('p.resumo-passo-onde', passo.etapa.onde),
        visualProximo
          ? h('p.resumo-passo-proximo', { style: { color: visualProximo.cor } },
              UI.icone(visualProximo.icone, 14), h('span', `Próximo: ${proximoMarco.texto} (Nv. ${proximo.etapa.nivelMinimo})`))
          : null)));
  }

  function desenharPainel() {
    numeroNivel.replaceChildren(h('span.painel-numero-valor', String(nivel)));
    botaoMenos.disabled = nivel <= NIVEL_MINIMO;
    botaoMais.disabled = nivel >= NIVEL_MAXIMO;
    if (slider) {
      slider.value = nivel;
      slider.style.setProperty('--progresso', `${((nivel - NIVEL_MINIMO) / (NIVEL_MAXIMO - NIVEL_MINIMO)) * 100}%`);
    }
    desenharResumo();
  }

  const painel = h('div.painel-nivel',
    h('div.painel-nivel-interno',
      h('div.painel-nivel-linha', botaoMenos, h('div.painel-nivel-centro', h('p.painel-rotulo', 'SEU NÍVEL'), numeroNivel), botaoMais),
      slider,
      resumo));

  /** Ignora níveis fora do guia (GuiaUpCubit.selecionarNivel). */
  function selecionarNivel(novo) {
    if (novo < NIVEL_MINIMO || novo > NIVEL_MAXIMO || novo === nivel) return;
    nivel = novo;
    desenharPainel();
    if (!layout) return;
    atualizarMapa();
    animarTrilha();
    const atual = indicePassoAtual();
    if (atual !== ultimoIndice) rolarAteEtapa(atual);
    ultimoIndice = atual;
  }

  desenharPainel();
  const observador = new ResizeObserver(() => desenharMapa());

  return {
    titulo: 'Guia de Up',
    elemento: UI.pagina(
      UI.barraTopo({ titulo: 'Guia de Up' }),
      UI.conteudo(
        cardTempo,
        h('p.descricao.centro.dica-mapa',
          'Marque seu nível no painel de baixo: a trilha dourada mostra até onde você chegou. Abra uma etapa para ver os detalhes.'),
        mapa),
      painel),
    aoMontar: () => {
      desenharMapa();
      observador.observe(mapa);
    },
    aoSair: () => {
      observador.disconnect();
      cancelAnimationFrame(animacaoTrilha);
    },
  };
};
