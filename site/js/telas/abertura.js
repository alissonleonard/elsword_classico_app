'use strict';

/**
 * Quanto de um trecho da vinheta já passou: 0 antes de `inicio`, 1 depois de
 * `fim`, com a curva aplicada no meio (faseAbertura).
 */
const faseAbertura = (progresso, inicio, fim, curva = Curvas.linear) =>
  curva(Math.min(Math.max((progresso - inicio) / (fim - inicio), 0), 1));

/**
 * Efeitos em volta do emblema (AberturaPainter): aura, raios girando, o
 * lampejo da lâmina, anéis de choque, brasas subindo e o escurecido das bordas.
 */
function pintarAbertura(ctx, largura, altura, t, centro) {
  const ROXO = '#3A2F86';
  const CIANO = '#7FE9FF';
  const DOURADO = UI.CORES.dourado;
  const alcance = Math.max(largura, altura);
  const comFiltro = 'filter' in ctx;

  ctx.clearRect(0, 0, largura, altura);

  const aura = faseAbertura(t, 0.08, 0.5, Curvas.easeOut);
  if (aura > 0) {
    const raio = alcance * (0.3 + 0.25 * aura);
    const gradiente = ctx.createRadialGradient(centro.x, centro.y, 0, centro.x, centro.y, raio);
    gradiente.addColorStop(0, UI.rgba(ROXO, 0.6 * aura));
    gradiente.addColorStop(1, UI.rgba(ROXO, 0));
    ctx.fillStyle = gradiente;
    ctx.beginPath();
    ctx.arc(centro.x, centro.y, raio, 0, Math.PI * 2);
    ctx.fill();
  }

  const raios = faseAbertura(t, 0.15, 0.5);
  if (raios > 0) {
    const comprimento = alcance * 0.7;
    ctx.save();
    ctx.translate(centro.x, centro.y);
    ctx.rotate(t * 0.9);
    const gradiente = ctx.createRadialGradient(0, 0, 0, 0, 0, comprimento);
    gradiente.addColorStop(0, UI.rgba(DOURADO, 0.14 * raios));
    gradiente.addColorStop(1, UI.rgba(DOURADO, 0));
    ctx.fillStyle = gradiente;
    for (let i = 0; i < 12; i++) {
      const angulo = (i * 2 * Math.PI) / 12;
      ctx.beginPath();
      ctx.moveTo(0, 0);
      ctx.lineTo(Math.cos(angulo - 0.07) * comprimento, Math.sin(angulo - 0.07) * comprimento);
      ctx.lineTo(Math.cos(angulo + 0.07) * comprimento, Math.sin(angulo + 0.07) * comprimento);
      ctx.closePath();
      ctx.fill();
    }
    ctx.restore();
  }

  const corte = faseAbertura(t, 0, 0.16, Curvas.easeOutCubic);
  const corteSome = 1 - faseAbertura(t, 0.18, 0.32);
  if (corte > 0 && corteSome > 0) {
    const larguraFaixa = largura * 0.9 * corte;
    const esquerda = centro.x - larguraFaixa / 2;
    const brilho = ctx.createLinearGradient(esquerda, 0, esquerda + larguraFaixa, 0);
    [UI.rgba(DOURADO, 0), UI.rgba(DOURADO, corteSome), `rgba(255, 255, 255, ${corteSome})`, UI.rgba(DOURADO, corteSome), UI.rgba(DOURADO, 0)]
      .forEach((cor, i) => brilho.addColorStop(i / 4, cor));
    ctx.fillStyle = brilho;
    if (comFiltro) {
      ctx.filter = 'blur(8px)';
      ctx.fillRect(esquerda - 6, centro.y - 1.5 - 6, larguraFaixa + 12, 3 + 12);
      ctx.filter = 'none';
    }
    ctx.fillRect(esquerda, centro.y - 1.5, larguraFaixa, 3);
  }

  const anel = (fase, cor, alcanceAnel) => {
    if (fase <= 0 || fase >= 1) return;
    ctx.beginPath();
    ctx.arc(centro.x, centro.y, 70 + alcanceAnel * fase, 0, Math.PI * 2);
    ctx.lineWidth = 0.5 + 3.5 * (1 - fase);
    ctx.strokeStyle = UI.rgba(cor, 0.85 * (1 - fase));
    ctx.stroke();
  };
  anel(faseAbertura(t, 0.16, 0.5, Curvas.easeOutCubic), DOURADO, 240);
  anel(faseAbertura(t, 0.24, 0.62, Curvas.easeOutCubic), CIANO, 300);

  const aleatorio = (indice, semente) => {
    const valor = Math.sin(indice * 12.9898 + semente * 78.233) * 43758.5453;
    return Math.abs(valor - Math.floor(valor));
  };
  const brasas = faseAbertura(t, 0.05, 0.3);
  if (brasas > 0) {
    for (let i = 0; i < 36; i++) {
      const velocidade = 0.35 + aleatorio(i, 2) * 0.6;
      const subida = (aleatorio(i, 3) + t * velocidade * 1.4) % 1;
      const y = altura * (1.05 - subida * 1.15);
      const x = aleatorio(i, 1) * largura + Math.sin(t * 7 + i) * 12 * aleatorio(i, 4);
      const raio = 1.2 + aleatorio(i, 5) * 2.4;
      const opacidade = brasas * (0.35 + 0.65 * aleatorio(i, 6)) * Math.min(1, Math.max(0, y) / (altura * 0.3));
      if (opacidade <= 0) continue;
      const cor = i % 3 === 0 ? CIANO : DOURADO;
      const brilho = ctx.createRadialGradient(x, y, 0, x, y, raio * 3 + 12);
      brilho.addColorStop(0, UI.rgba(cor, opacidade * 0.35 * 0.6));
      brilho.addColorStop(1, UI.rgba(cor, 0));
      ctx.fillStyle = brilho;
      ctx.beginPath();
      ctx.arc(x, y, raio * 3 + 12, 0, Math.PI * 2);
      ctx.fill();
      ctx.fillStyle = UI.rgba(cor, opacidade);
      ctx.beginPath();
      ctx.arc(x, y, raio, 0, Math.PI * 2);
      ctx.fill();
    }
  }

  const raioVinheta = 1.1 * Math.min(largura, altura);
  const vinheta = ctx.createRadialGradient(largura / 2, centro.y, 0, largura / 2, centro.y, raioVinheta);
  vinheta.addColorStop(0.5, 'rgba(0, 0, 0, 0)');
  vinheta.addColorStop(1, 'rgba(0, 0, 0, 0.6)');
  ctx.fillStyle = vinheta;
  ctx.fillRect(0, 0, largura, altura);
}

/** Toca a vinheta uma vez por cima da página e some sozinha (AberturaPage). */
Telas.abertura = () => {
  const DURACAO = 3600;
  const TAMANHO_EMBLEMA = 196;

  const tela = h('canvas.abertura-pintura');
  const emblema = UI.emblema(TAMANHO_EMBLEMA, { reflexo: true });
  const caixaEmblema = h('div.abertura-emblema', emblema.elemento);
  const titulo = UI.tituloMarca(42, 28);
  const subtitulo = UI.subtituloMarca(17);
  const linha = h('div.abertura-linha');
  const lema = h('div.abertura-lema', 'GUIA DO SERVIDOR');
  const textos = h('div.abertura-textos', titulo, subtitulo, linha, lema);
  const dica = h('div.abertura-dica', 'clique ou toque para pular');
  const camada = h('div.abertura', { 'aria-hidden': 'true' }, tela, caixaEmblema, textos, dica);

  const ctx = tela.getContext('2d');
  let largura = 0;
  let altura = 0;
  let inicio = null;
  let quadro = 0;
  let saindo = false;

  function medir() {
    largura = window.innerWidth;
    altura = window.innerHeight;
    const densidade = window.devicePixelRatio || 1;
    tela.width = Math.round(largura * densidade);
    tela.height = Math.round(altura * densidade);
    ctx.setTransform(densidade, 0, 0, densidade, 0, 0);
  }

  function desenhar(t) {
    const centro = { x: largura / 2, y: altura * 0.38 };
    pintarAbertura(ctx, largura, altura, t, centro);

    const surgir = faseAbertura(t, 0.1, 0.42, Curvas.easeOutBack);
    caixaEmblema.style.left = `${centro.x - TAMANHO_EMBLEMA / 2}px`;
    caixaEmblema.style.top = `${centro.y - TAMANHO_EMBLEMA / 2}px`;
    caixaEmblema.style.opacity = faseAbertura(t, 0.1, 0.24);
    caixaEmblema.style.transform = `scale(${0.4 + 0.6 * surgir})`;
    emblema.definirReflexo(faseAbertura(t, 0.32, 0.6, Curvas.easeInOut));

    const fasesTexto = {
      titulo: faseAbertura(t, 0.38, 0.62, Curvas.easeOutCubic),
      subtitulo: faseAbertura(t, 0.5, 0.7, Curvas.easeOutCubic),
      linha: faseAbertura(t, 0.56, 0.76, Curvas.easeOutCubic),
      lema: faseAbertura(t, 0.64, 0.82),
    };
    const espacamento = 28 + (7 - 28) * fasesTexto.titulo;
    textos.style.top = `${centro.y + TAMANHO_EMBLEMA / 2 + 16}px`;
    titulo.style.opacity = fasesTexto.titulo;
    titulo.style.letterSpacing = `${espacamento}px`;
    titulo.style.paddingLeft = `${espacamento}px`;
    subtitulo.style.opacity = fasesTexto.subtitulo;
    subtitulo.style.transform = `translateY(${(1 - fasesTexto.subtitulo) * 16}px)`;
    linha.style.width = `${170 * fasesTexto.linha}px`;
    lema.style.opacity = fasesTexto.lema;
    dica.style.opacity = faseAbertura(t, 0.35, 0.5) * (1 - faseAbertura(t, 0.9, 1)) * 0.55;
  }

  function animar(agora) {
    inicio ??= agora;
    const t = Math.min((agora - inicio) / DURACAO, 1);
    desenhar(t);
    if (t >= 1) sair();
    else quadro = requestAnimationFrame(animar);
  }

  /** Some com um fade de 700 ms, deixando a tela inicial no lugar. */
  function sair() {
    if (saindo) return;
    saindo = true;
    camada.classList.add('saindo');
    document.documentElement.classList.remove('em-abertura');
    window.removeEventListener('keydown', pularComTecla);
    setTimeout(() => {
      cancelAnimationFrame(quadro);
      window.removeEventListener('resize', aoRedimensionar);
      camada.remove();
    }, 700);
  }

  function pularComTecla(evento) {
    if (['Escape', 'Enter', ' '].includes(evento.key)) {
      evento.preventDefault();
      sair();
    }
  }

  function aoRedimensionar() {
    medir();
  }

  camada.addEventListener('click', sair);
  window.addEventListener('keydown', pularComTecla);
  window.addEventListener('resize', aoRedimensionar);
  document.documentElement.classList.add('em-abertura');
  document.body.append(camada);
  medir();
  desenhar(0);
  quadro = requestAnimationFrame(animar);
};
