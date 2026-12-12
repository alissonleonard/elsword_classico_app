# Elsword Clássico

Guia do servidor Elsword Clássico: bosses, itens e sets, guia de up e simulador de build. Existe em duas versões com o mesmo conteúdo e as mesmas regras:

- **App Android** (Flutter), nesta raiz. Veja o [CLAUDE.md](CLAUDE.md) para os comandos e a arquitetura.
- **Site estático**, na pasta [site/](site/).

## Site

Abra `site/index.html` no navegador. Não precisa de servidor nem de instalar nada.

Para publicar, copie a pasta `site/` inteira para qualquer hospedagem de arquivos estáticos (GitHub Pages, Netlify, Cloudflare Pages ou outra).

Diferenças em relação ao app:

- O site lê o print do painel de status com um leitor próprio, que funciona sem internet, mas ainda não lê as resistências (a linha de ícones embaixo do painel): essas seis são digitadas à mão.
- Os perfis ficam salvos só no navegador em que foram criados. Limpar os dados do navegador apaga os perfis.

Depois de mudar qualquer arquivo de `assets/conteudo/`, dos ícones das peças, do emblema ou o print de exemplo (`imagem_status/imagem1.png`, de onde o leitor tira o desenho dos números), atualize o site:

```bash
dart run tool/gerar_site.dart
```

O teste `flutter test test/conteudo/` avisa se o site ficou desatualizado.
