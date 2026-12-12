'use strict';

const LeitorPainel = (() => {
  /** Atributos da grade, linha a linha, como no painel. */
  const GRADE = [
    ['hp', 'critico', 'evasao'],
    ['ataque_fisico', 'dano_adicional', 'reducao_dano'],
    ['ataque_magico', 'precisao', 'velocidade_ataque'],
    ['defesa_fisica', 'carga_despertar', 'movimento'],
    ['defesa_magica', 'tempo_despertar', 'velocidade_pulo'],
  ];

  /** Os 15 números da grade no print de exemplo, linha a linha. */
  const TEXTOS_DO_EXEMPLO = [
    '258305', '10688', '256',
    '22938', '16000', '5440',
    '23102', '768', '4352',
    '2891', '2560', '3200',
    '2548', '0%', '2688',
  ];

  /** Média mínima da cor (janela 3 × 3) para o pixel entrar numa mancha. */
  const LIMIAR_MANCHA = 20;
  /** Cor mínima, pixel a pixel, para o gabarito separar os dígitos (só no print sem perdas). */
  const LIMIAR_TRACO = 40;
  /** Altura da faixa lida, em pixels do gabarito: o dígito (11) mais contorno e folga. */
  const ALTURA_FAIXA = 15;
  /** Correlação a partir da qual um caractere soma pontos na leitura. */
  const LIMIAR_CARACTERE = 0.5;
  /** Folga, em pixels do gabarito, antes e depois da mancha. */
  const MARGEM = 4;
  /** Desconto por coluna inteira de contorno deixada fora da leitura. */
  const CUSTO_TINTA = 2;
  /**
   * Nota mínima (a pior correlação entre os caracteres do número) para o
   * valor ser aceito. Nos testes com prints comprimidos e reduzidos, as
   * leituras certas ficaram acima de 0,44 e a única errada em 0,17.
   */
  const NOTA_MINIMA = 0.35;
  /** Lado maior, em pixels, a partir do qual o print é reduzido antes da leitura. */
  const LADO_MAXIMO = 2560;

  const centro = (n) => (n.topo + n.base) / 2;
  const altura = (n) => n.base - n.topo;
  const mediana = (valores) => [...valores].sort((a, b) => a - b)[Math.floor(valores.length / 2)];

  /** Luz (0 a 255) e cor (máximo − mínimo dos canais) de cada pixel. */
  function mapas({ data, width, height }) {
    const luz = new Float32Array(width * height);
    const cor = new Float32Array(width * height);
    for (let i = 0, p = 0; i < luz.length; i++, p += 4) {
      const r = data[p];
      const g = data[p + 1];
      const b = data[p + 2];
      luz[i] = 0.299 * r + 0.587 * g + 0.114 * b;
      cor[i] = Math.max(r, g, b) - Math.min(r, g, b);
    }
    return { luz, cor, largura: width, altura: height };
  }

  /** 1 onde a média da cor na janela 3 × 3 passa do limiar. */
  function mascaraCor({ cor, largura, altura: alturaImagem }) {
    const horizontal = new Float32Array(largura * alturaImagem);
    for (let y = 0; y < alturaImagem; y++) {
      for (let x = 0; x < largura; x++) {
        let s = 0;
        for (let d = -1; d <= 1; d++) if (x + d >= 0 && x + d < largura) s += cor[y * largura + x + d];
        horizontal[y * largura + x] = s;
      }
    }
    const mascara = new Uint8Array(largura * alturaImagem);
    for (let y = 0; y < alturaImagem; y++) {
      for (let x = 0; x < largura; x++) {
        let s = 0;
        for (let d = -1; d <= 1; d++) if (y + d >= 0 && y + d < alturaImagem) s += horizontal[(y + d) * largura + x];
        mascara[y * largura + x] = s / 9 > LIMIAR_MANCHA ? 1 : 0;
      }
    }
    return mascara;
  }

  /** Componentes conexos (vizinhança de 8) da máscara: caixas { esquerda, direita, topo, base }. */
  function componentes(mascara, largura, alturaImagem) {
    const visto = new Uint8Array(largura * alturaImagem);
    const fila = new Int32Array(largura * alturaImagem);
    const lista = [];
    for (let i = 0; i < mascara.length; i++) {
      if (!mascara[i] || visto[i]) continue;
      let inicio = 0;
      let fim = 0;
      fila[fim++] = i;
      visto[i] = 1;
      const c = { esquerda: largura, direita: 0, topo: alturaImagem, base: 0 };
      while (inicio < fim) {
        const k = fila[inicio++];
        const x = k % largura;
        const y = (k - x) / largura;
        c.esquerda = Math.min(c.esquerda, x);
        c.direita = Math.max(c.direita, x + 1);
        c.topo = Math.min(c.topo, y);
        c.base = Math.max(c.base, y + 1);
        for (let dy = -1; dy <= 1; dy++) {
          for (let dx = -1; dx <= 1; dx++) {
            const xx = x + dx;
            const yy = y + dy;
            if (xx < 0 || yy < 0 || xx >= largura || yy >= alturaImagem) continue;
            const j = yy * largura + xx;
            if (mascara[j] && !visto[j]) {
              visto[j] = 1;
              fila[fim++] = j;
            }
          }
        }
      }
      lista.push(c);
    }
    return lista;
  }

  /** Junta componentes vizinhos na mesma altura em manchas (palavras). */
  function juntarEmManchas(lista) {
    const manchas = [];
    for (const c of [...lista].sort((a, b) => a.esquerda - b.esquerda)) {
      const mancha = manchas.find((m) => {
        const sobreposicao = Math.min(m.base, c.base) - Math.max(m.topo, c.topo);
        return sobreposicao >= 0.5 * Math.min(altura(c), altura(m)) && c.esquerda - m.direita <= 0.6 * Math.max(altura(c), altura(m));
      });
      if (mancha) {
        mancha.esquerda = Math.min(mancha.esquerda, c.esquerda);
        mancha.direita = Math.max(mancha.direita, c.direita);
        mancha.topo = Math.min(mancha.topo, c.topo);
        mancha.base = Math.max(mancha.base, c.base);
      } else {
        manchas.push({ ...c });
      }
    }
    return manchas;
  }

  /** Manchas coloridas da imagem. */
  function manchasColoridas(m) {
    const lista = componentes(mascaraCor(m), m.largura, m.altura).filter((c) => altura(c) >= 4 && altura(c) <= 80);
    return juntarEmManchas(lista);
  }

  /** Índice do primeiro elemento de `lista` (ordenada por centro) com centro >= y. */
  function primeiroAPartir(lista, y) {
    let a = 0;
    let b = lista.length;
    while (a < b) {
      const meio = (a + b) >> 1;
      if (centro(lista[meio]) < y) a = meio + 1;
      else b = meio;
    }
    return a;
  }

  /** Pares (i, j), i < j, de 0 a quantidade − 1. */
  function pares(quantidade) {
    const lista = [];
    for (let i = 0; i < quantidade; i++) for (let j = i + 1; j < quantidade; j++) lista.push([i, j]);
    return lista;
  }

  /**
   * Acha a grade 5 × 3 pelo desenho do painel guardado no gabarito: as bordas
   * direitas das três colunas (`colunas`) e o centro das cinco linhas
   * (`linhas`), relativos à primeira célula. Uma mancha A, outra B na mesma
   * linha e outra E na mesma coluna dão a escala e a posição da grade; vale a
   * hipótese que achar mais células. Devolve { celulas, escalaX, escalaY },
   * com as células não achadas só com a posição prevista, ou null.
   */
  function acharGrade(manchas, gabarito) {
    const { colunas, linhas, alturaMancha } = gabarito;
    const candidatas = manchas.filter((n) => altura(n) >= 5).sort((a, b) => centro(a) - centro(b));
    const perto = (x, y, tolerancia) => {
      let melhor = null;
      for (let i = primeiroAPartir(candidatas, y - tolerancia); i < candidatas.length && centro(candidatas[i]) <= y + tolerancia; i++) {
        const n = candidatas[i];
        if (Math.abs(n.direita - x) <= tolerancia && (!melhor || Math.abs(n.direita - x) < Math.abs(melhor.direita - x))) melhor = n;
      }
      return melhor;
    };
    const paresColunas = pares(colunas.length);
    const paresLinhas = pares(linhas.length);
    const total = colunas.length * linhas.length;
    let melhor = null;
    const completa = () => melhor?.achadas === total;

    for (const a of candidatas) {
      const h = altura(a);
      const tolerancia = Math.max(2, 0.3 * h);
      for (let ib = primeiroAPartir(candidatas, centro(a) - tolerancia); ib < candidatas.length && centro(candidatas[ib]) <= centro(a) + tolerancia && !completa(); ib++) {
        const b = candidatas[ib];
        if (b.direita <= a.direita || Math.abs(altura(b) - h) > 0.35 * h) continue;
        for (const [c0, c1] of paresColunas) {
          if (completa()) break;
          const escalaX = (b.direita - a.direita) / (colunas[c1] - colunas[c0]);
          const razao = h / alturaMancha / escalaX;
          if (razao < 0.6 || razao > 1.6) continue;
          const limite = centro(a) + (linhas[linhas.length - 1] - linhas[0]) * escalaX * 1.5;
          for (let ie = primeiroAPartir(candidatas, centro(a) + 2 * tolerancia); ie < candidatas.length && centro(candidatas[ie]) <= limite && !completa(); ie++) {
            const e = candidatas[ie];
            if (Math.abs(e.direita - a.direita) > tolerancia || Math.abs(altura(e) - h) > 0.35 * h) continue;
            for (const [k0, k1] of paresLinhas) {
              const escalaY = (centro(e) - centro(a)) / (linhas[k1] - linhas[k0]);
              if (escalaY / escalaX < 0.7 || escalaY / escalaX > 1.4) continue;
              const x0 = a.direita - colunas[c0] * escalaX;
              const y0 = centro(a) - linhas[k0] * escalaY;
              let achadas = 0;
              const celulas = linhas.map((linha) => colunas.map((coluna) => {
                const x = x0 + coluna * escalaX;
                const y = y0 + linha * escalaY;
                const n = perto(x, y, tolerancia);
                if (n) achadas++;
                return n ?? { prevista: true, direita: x, topo: y - h / 2, base: y + h / 2 };
              }));
              if (!melhor || achadas > melhor.achadas) melhor = { achadas, celulas };
              if (completa()) break;
            }
          }
        }
      }
      if (completa()) break;
    }
    if (!melhor || melhor.achadas < 12) return null;
    const achadas = melhor.celulas.flatMap((linha, k) => linha.map((n, c) => ({ n, k, c }))).filter(({ n }) => !n.prevista);
    const escalaX = mediana(achadas.flatMap((p) => achadas.filter((q) => q.c > p.c && q.k === p.k).map((q) => (q.n.direita - p.n.direita) / (colunas[q.c] - colunas[p.c]))));
    const escalaY = mediana(achadas.flatMap((p) => achadas.filter((q) => q.k > p.k && q.c === p.c).map((q) => (centro(q.n) - centro(p.n)) / (linhas[q.k] - linhas[p.k]))));
    const y0 = mediana(achadas.map(({ n, k }) => centro(n) - linhas[k] * escalaY));
    const celulas = melhor.celulas.map((linha, k) => linha.map((n) => ({ ...n, centroGrade: y0 + linhas[k] * escalaY })));
    return { celulas, escalaX, escalaY };
  }

  /** Recorte da luz reamostrado (média por área): cada pixel cobre escalaX × escalaY da imagem. */
  function reamostrar(m, x0, y0, escalaX, escalaY, largura, alturaRecorte) {
    const v = new Float32Array(largura * alturaRecorte);
    for (let j = 0; j < alturaRecorte; j++) {
      const ay = y0 + j * escalaY;
      for (let i = 0; i < largura; i++) {
        const ax = x0 + i * escalaX;
        let soma = 0;
        let peso = 0;
        for (let y = Math.floor(ay); y < Math.ceil(ay + escalaY); y++) {
          const py = Math.min(y + 1, ay + escalaY) - Math.max(y, ay);
          if (py <= 0 || y < 0 || y >= m.altura) continue;
          for (let x = Math.floor(ax); x < Math.ceil(ax + escalaX); x++) {
            const px = Math.min(x + 1, ax + escalaX) - Math.max(x, ax);
            if (px <= 0 || x < 0 || x >= m.largura) continue;
            soma += m.luz[y * m.largura + x] * px * py;
            peso += px * py;
          }
        }
        v[j * largura + i] = peso ? soma / peso : 0;
      }
    }
    return v;
  }

  /** Correlação normalizada entre a janela da faixa que começa na coluna `x` e o modelo. */
  function correlacaoJanela(faixa, larguraFaixa, x, modelo) {
    const { largura, valores } = modelo;
    let media = 0;
    for (let j = 0; j < ALTURA_FAIXA; j++) for (let i = 0; i < largura; i++) media += faixa[j * larguraFaixa + x + i];
    media /= largura * ALTURA_FAIXA;
    let produto = 0;
    let norma = 0;
    for (let j = 0; j < ALTURA_FAIXA; j++) {
      for (let i = 0; i < largura; i++) {
        const a = faixa[j * larguraFaixa + x + i] - media;
        produto += a * valores[j * largura + i];
        norma += a * a;
      }
    }
    return norma > 0 ? produto / Math.sqrt(norma) : 0;
  }

  /** Fração de cada coluna da faixa que é contorno (escura em relação ao fundo). */
  function tintaPorColuna(faixa, larguraFaixa) {
    const fundo = [...faixa].sort((a, b) => a - b)[Math.floor(faixa.length * 0.75)];
    const tinta = new Float32Array(larguraFaixa);
    for (let x = 0; x < larguraFaixa; x++) {
      let escuros = 0;
      for (let j = 0; j < ALTURA_FAIXA; j++) if (faixa[j * larguraFaixa + x] < fundo * 0.55) escuros++;
      tinta[x] = escuros / ALTURA_FAIXA;
    }
    return tinta;
  }

  /**
   * Trecho [a, b) da faixa com o número: a tinta em volta de [nucleoA, nucleoB),
   * aceitando buracos de até 3 colunas.
   */
  function trechoComTinta(tinta, nucleoA, nucleoB) {
    const temTinta = (x) => x >= 0 && x < tinta.length && tinta[x] > 0.05;
    let a = nucleoA;
    while ([1, 2, 3, 4].some((d) => temTinta(a - d))) a--;
    while (a < nucleoB && !temTinta(a)) a++;
    let b = nucleoB;
    while ([0, 1, 2, 3].some((d) => temTinta(b + d))) b++;
    while (b > a && !temTinta(b - 1)) b--;
    return [a, b];
  }

  /**
   * A sequência de caracteres que melhor cobre a faixa. Entre um caractere e o
   * seguinte o espaço vai de -1 a 2 colunas. Cada caractere soma
   * (correlação − limiar) × largura; a tinta deixada de fora, antes do
   * primeiro ou depois do último, desconta.
   */
  function decodificar(faixa, larguraFaixa, gabarito, tinta) {
    const caracteres = Object.entries(gabarito.caracteres);
    const notas = caracteres.map(([, modelo]) => {
      const lista = new Float32Array(larguraFaixa + 1).fill(-1);
      for (let x = 0; x + modelo.largura <= larguraFaixa; x++) lista[x] = correlacaoJanela(faixa, larguraFaixa, x, modelo);
      return lista;
    });
    const tintaAntes = new Float64Array(larguraFaixa + 1);
    for (let x = 0; x < larguraFaixa; x++) tintaAntes[x + 1] = tintaAntes[x] + tinta[x];
    const tintaTotal = tintaAntes[larguraFaixa];
    const pontos = new Float64Array(larguraFaixa + 1).fill(-Infinity);
    const volta = new Array(larguraFaixa + 1).fill(null);
    const colocar = (inicio, anterior, base) => {
      caracteres.forEach(([caractere, modelo], k) => {
        const fim = inicio + modelo.largura;
        if (inicio < 0 || fim > larguraFaixa) return;
        const nota = notas[k][inicio];
        const soma = base + (nota - LIMIAR_CARACTERE) * modelo.largura;
        if (soma > pontos[fim]) {
          pontos[fim] = soma;
          volta[fim] = { anterior, caractere, nota };
        }
      });
    };
    for (let p = 0; p <= larguraFaixa; p++) {
      colocar(p, null, -CUSTO_TINTA * tintaAntes[p]);
      if (pontos[p] === -Infinity) continue;
      for (let espaco = -1; espaco <= 2; espaco++) colocar(p + espaco, p, pontos[p]);
    }
    let fim = -1;
    let melhor = -Infinity;
    for (let p = 0; p <= larguraFaixa; p++) {
      const final = pontos[p] - CUSTO_TINTA * (tintaTotal - tintaAntes[p]);
      if (final > melhor) {
        melhor = final;
        fim = p;
      }
    }
    if (fim < 0) return null;
    const lidos = [];
    for (let p = fim; p !== null; p = volta[p].anterior) lidos.unshift(volta[p]);
    return {
      texto: lidos.map((l) => l.caractere).join(''),
      nota: Math.min(...lidos.map((l) => l.nota)),
      pontos: melhor,
    };
  }

  /**
   * Lê o número de uma célula, na escala do gabarito. A faixa vai além da
   * mancha (a cor de um "1" fino pode sumir no JPEG); o trecho com o número
   * sai do contorno escuro. Tenta meio pixel para cada lado e fica com a
   * leitura de mais pontos.
   */
  function lerCelula(m, celula, escalaX, escalaY, gabarito) {
    const esquerda = celula.prevista ? celula.direita - 64 * escalaX : celula.esquerda;
    const extra = celula.prevista ? 0 : 16;
    const largura = Math.round((celula.direita - esquerda) / escalaX) + 2 * MARGEM + extra;
    const x0 = esquerda - (MARGEM + extra) * escalaX;
    let melhor = null;
    for (const dx of [0, 0.5]) {
      for (const dy of [-1.5, -1, -0.5, 0, 0.5, 1, 1.5]) {
        const y0 = celula.centroGrade + (dy - ALTURA_FAIXA / 2) * escalaY;
        const faixa = reamostrar(m, x0 + dx * escalaX, y0, escalaX, escalaY, largura, ALTURA_FAIXA);
        const tinta = tintaPorColuna(faixa, largura);
        const [a, b] = trechoComTinta(tinta, MARGEM + extra, largura - MARGEM);
        if (b <= a) continue;
        const inicio = Math.max(0, a - 2);
        const fim = Math.min(largura, b + 2);
        const recorte = new Float32Array((fim - inicio) * ALTURA_FAIXA);
        for (let j = 0; j < ALTURA_FAIXA; j++) for (let i = inicio; i < fim; i++) recorte[j * (fim - inicio) + i - inicio] = faixa[j * largura + i];
        const lido = decodificar(recorte, fim - inicio, gabarito, tinta.slice(inicio, fim));
        if (lido && (!melhor || lido.pontos > melhor.pontos)) melhor = lido;
      }
    }
    return melhor;
  }

  /**
   * Lê a grade do painel: { textos, notas } por atributo, ou null se a grade
   * não for achada.
   */
  function lerPainel(imagem, gabarito) {
    const m = mapas(imagem);
    const grade = acharGrade(manchasColoridas(m), gabarito);
    if (!grade) return null;
    const resultado = { textos: {}, notas: {} };
    grade.celulas.forEach((linha, i) => linha.forEach((celula, j) => {
      const lido = lerCelula(m, celula, grade.escalaX, grade.escalaY, gabarito);
      if (!lido) return;
      resultado.textos[GRADE[i][j]] = lido.texto;
      resultado.notas[GRADE[i][j]] = lido.nota;
    }));
    return resultado;
  }

  /**
   * Grade 5 × 3 sem desenho conhecido, só para montar o gabarito no print de
   * exemplo: cinco linhas com espaçamento parecido (outras linhas no meio são
   * puladas) e três manchas em cada uma com a borda direita alinhada.
   */
  function acharGradePorLinhas(manchas) {
    const linhas = [];
    for (const n of manchas.filter((n) => altura(n) >= 5).sort((a, b) => centro(a) - centro(b))) {
      const ultima = linhas[linhas.length - 1];
      if (ultima && centro(n) - centro(ultima[0]) <= altura(ultima[0]) * 0.5) ultima.push(n);
      else linhas.push([n]);
    }
    for (const linha of linhas) linha.sort((a, b) => a.direita - b.direita);
    const centros = linhas.map((l) => mediana(l.map(centro)));
    for (let i = 0; i < linhas.length; i++) {
      for (let ultima = i + 4; ultima < linhas.length; ultima++) {
        const passo = (centros[ultima] - centros[i]) / 4;
        const indices = [i];
        for (let k = 1; k <= 3; k++) {
          const alvo = centros[i] + k * passo;
          const j = linhas.findIndex((_, j) => j > indices[k - 1] && j < ultima && Math.abs(centros[j] - alvo) <= passo * 0.15);
          if (j < 0) break;
          indices.push(j);
        }
        if (indices.length < 4) continue;
        const janela = [...indices, ultima].map((j) => linhas[j]);
        const n = janela[0].length;
        for (let a = 0; a < n; a++) {
          for (let b = a + 1; b < n; b++) {
            for (let c = b + 1; c < n; c++) {
              const bordas = [janela[0][a], janela[0][b], janela[0][c]].map((mancha) => mancha.direita);
              const celulas = janela.map((linha) => bordas.map((borda) => linha.find((mancha) => Math.abs(mancha.direita - borda) <= 3) ?? null));
              if (celulas.every((linha) => linha.every(Boolean))) return celulas;
            }
          }
        }
      }
    }
    return null;
  }

  /** Pedaços com cor (pixel a pixel) de uma faixa de linhas: [esquerda, direita). */
  function colunasComCor(m, esquerda, direita, topo, base) {
    const resultado = [];
    let inicio = -1;
    for (let x = esquerda; x <= direita; x++) {
      let tem = false;
      if (x < direita) for (let y = topo; y < base && !tem; y++) tem = m.cor[y * m.largura + x] > LIMIAR_TRACO;
      if (tem && inicio < 0) inicio = x;
      else if (!tem && inicio >= 0) {
        resultado.push([inicio, x]);
        inicio = -1;
      }
    }
    return resultado;
  }

  /**
   * Monta o gabarito a partir de um print sem perdas cujos números se
   * conhecem: `textos` são os 15 números da grade, linha a linha.
   */
  function criarGabarito(imagem, textos) {
    const m = mapas(imagem);
    const celulas = acharGradePorLinhas(manchasColoridas(m));
    if (!celulas) throw new Error('Grade não achada no print do gabarito.');
    const acumulado = {};
    celulas.flat().forEach((mancha, indice) => {
      const texto = [...textos[indice]];
      let topo = mancha.base;
      let base = mancha.topo;
      for (let y = mancha.topo; y < mancha.base; y++) {
        for (let x = mancha.esquerda; x < mancha.direita; x++) {
          if (m.cor[y * m.largura + x] > LIMIAR_TRACO) {
            topo = Math.min(topo, y);
            base = Math.max(base, y + 1);
          }
        }
      }
      const pedacos = colunasComCor(m, mancha.esquerda, mancha.direita, topo, base);
      if (pedacos.length !== texto.length) throw new Error(`"${textos[indice]}" separado em ${pedacos.length} pedaços no gabarito.`);
      const y0 = Math.round((topo + base) / 2 - ALTURA_FAIXA / 2);
      pedacos.forEach(([esquerda, direita], k) => {
        const largura = direita - esquerda + 2;
        const valores = reamostrar(m, esquerda - 1, y0, 1, 1, largura, ALTURA_FAIXA);
        (acumulado[texto[k]] ??= []).push({ largura, valores });
      });
    });
    const caracteres = {};
    for (const [caractere, lista] of Object.entries(acumulado)) {
      const largura = mediana(lista.map((l) => l.largura));
      const soma = new Float32Array(largura * ALTURA_FAIXA);
      for (const { valores } of lista.filter((l) => l.largura === largura)) for (let k = 0; k < soma.length; k++) soma[k] += valores[k];
      let media = 0;
      for (const a of soma) media += a;
      media /= soma.length;
      let norma = 0;
      for (let k = 0; k < soma.length; k++) {
        soma[k] -= media;
        norma += soma[k] * soma[k];
      }
      norma = Math.sqrt(norma) || 1;
      caracteres[caractere] = { largura, valores: Float32Array.from(soma, (a) => a / norma) };
    }
    const colunas = celulas[0].map((_, c) => mediana(celulas.map((linha) => linha[c].direita)) - mediana(celulas.map((linha) => linha[0].direita)));
    const linhas = celulas.map((linha) => mediana(linha.map(centro)) - mediana(celulas[0].map(centro)));
    return { caracteres, colunas, linhas, alturaMancha: mediana(celulas.flat().map(altura)) };
  }

  /** Erro com nome, como as exceptions do app (`erro.name`). */
  function falha(nome, mensagem) {
    const erro = new Error(mensagem);
    erro.name = nome;
    return erro;
  }

  function carregarScript(endereco) {
    return new Promise((resolver, rejeitar) => {
      const script = document.createElement('script');
      script.src = endereco;
      script.onload = resolver;
      script.onerror = () => {
        script.remove();
        rejeitar(new Error(`Não foi possível carregar ${endereco}.`));
      };
      document.head.append(script);
    });
  }

  function abrirImagem(endereco) {
    return new Promise((resolver, rejeitar) => {
      const imagem = new Image();
      imagem.onload = () => resolver(imagem);
      imagem.onerror = () => rejeitar(new Error('imagem inválida'));
      imagem.src = endereco;
    });
  }

  /**
   * Abre o arquivo escolhido. `createImageBitmap` lê o arquivo direto, sem
   * endereço `blob:`, que a política de segurança de algumas hospedagens barra.
   */
  async function abrirArquivo(arquivo) {
    if (typeof createImageBitmap === 'function') return createImageBitmap(arquivo);
    const endereco = URL.createObjectURL(arquivo);
    try {
      return await abrirImagem(endereco);
    } finally {
      URL.revokeObjectURL(endereco);
    }
  }

  /** Pixels da imagem (Image ou ImageBitmap), reduzida para caber em `ladoMaximo`. */
  function pixels(imagem, ladoMaximo = Infinity) {
    const largura = imagem.naturalWidth ?? imagem.width;
    const alturaImagem = imagem.naturalHeight ?? imagem.height;
    const escala = Math.min(1, ladoMaximo / Math.max(largura, alturaImagem));
    const tela = document.createElement('canvas');
    tela.width = Math.max(1, Math.round(largura * escala));
    tela.height = Math.max(1, Math.round(alturaImagem * escala));
    const contexto = tela.getContext('2d', { willReadFrequently: true });
    contexto.imageSmoothingQuality = 'high';
    contexto.drawImage(imagem, 0, 0, tela.width, tela.height);
    return contexto.getImageData(0, 0, tela.width, tela.height);
  }

  let gabaritoPronto = null;

  /** O gabarito, montado uma vez a partir do print de exemplo (js/print_exemplo.js). */
  function gabarito() {
    gabaritoPronto ??= (async () => {
      if (typeof PRINT_EXEMPLO === 'undefined') await carregarScript('js/print_exemplo.js');
      return criarGabarito(pixels(await abrirImagem(PRINT_EXEMPLO)), TEXTOS_DO_EXEMPLO);
    })();
    gabaritoPronto.catch(() => {
      gabaritoPronto = null;
    });
    return gabaritoPronto;
  }

  /**
   * Lê o print escolhido pelo jogador e devolve os status reconhecidos
   * ({ id do atributo: número }). O que não for reconhecido com segurança
   * fica de fora, para o jogador preencher. Erros (em `erro.name`):
   * `LeituraImagemFalhou` (a imagem não abre) e `PainelStatusNaoReconhecido`
   * (nenhum número do painel foi achado).
   */
  async function lerPrint(arquivo) {
    let imagem;
    try {
      imagem = await abrirArquivo(arquivo);
    } catch {
      throw falha('LeituraImagemFalhou', 'A imagem não abriu.');
    }
    const dados = pixels(imagem, LADO_MAXIMO);
    imagem.close?.();
    const lido = lerPainel(dados, await gabarito());
    const valores = {};
    for (const [atributo, texto] of Object.entries(lido?.textos ?? {})) {
      if (lido.notas[atributo] >= NOTA_MINIMA && /^\d+%?$/.test(texto)) valores[atributo] = Number(texto.replace('%', ''));
    }
    if (Object.keys(valores).length === 0) throw falha('PainelStatusNaoReconhecido', 'Nenhum número do painel foi achado.');
    return valores;
  }

  return { lerPrint, lerPainel, criarGabarito, GRADE, TEXTOS_DO_EXEMPLO };
})();
