"""Extrai os ícones do Material Icons usados no site para site/js/icones.js.

Os desenhos saem da fonte que vem com o Flutter SDK, a mesma que o app usa,
então o site mostra os mesmos ícones. Só é preciso rodar ao usar um ícone novo
no site: acrescente o nome (o mesmo de `Icons.<nome>` no Flutter) em ICONES e
rode, na raiz do projeto:

    python -m pip install fonttools
    python tool/extrair_icones_site.py

A fonte é procurada em <flutter>/bin/cache/artifacts/material_fonts/, com o
flutter achado no PATH.
"""

import json
import shutil
import sys
from pathlib import Path

from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont

ICONES = [
    "add", "add_circle_outline", "arrow_back", "arrow_right", "assignment_turned_in",
    "auto_awesome", "badge_outlined", "bar_chart", "bolt", "castle", "check",
    "check_circle", "check_circle_outline", "checkroom", "chevron_right", "close",
    "construction", "cottage", "delete_outline", "edit_note", "edit_outlined",
    "emoji_events", "error_outline", "favorite_border", "flag", "flash_on", "forest",
    "groups", "hourglass_bottom", "hourglass_empty", "info_outline", "insights",
    "inventory_2_outlined", "lightbulb_outline", "local_fire_department",
    "lock_outline", "military_tech", "more_vert", "my_location", "people_outline",
    "person", "person_add_alt_1", "person_outline", "person_search", "pets",
    "photo_camera", "photo_library_outlined", "place", "precision_manufacturing", "refresh", "remove",
    "remove_circle_outline", "restart_alt", "save_outlined", "search_off", "shield",
    "shield_moon_outlined", "shield_outlined", "swap_horiz", "table_rows_outlined",
    "temple_buddhist", "terrain", "timer_outlined", "trending_up", "volcano", "water",
    "wb_sunny",
]

RAIZ = Path(__file__).resolve().parent.parent
SAIDA = RAIZ / "site" / "js" / "icones.js"


def pasta_fontes() -> Path:
    flutter = shutil.which("flutter")
    if flutter is None:
        sys.exit("flutter não está no PATH.")
    return Path(flutter).resolve().parent.parent / "bin" / "cache" / "artifacts" / "material_fonts"


def codepoints(pasta: Path) -> dict:
    nomes = {}
    for linha in (pasta / "codepoints").read_text(encoding="utf-8").splitlines():
        nome, _, codigo = linha.partition(" ")
        if codigo:
            nomes[nome] = int(codigo, 16)
    return nomes


def numero(valor: float) -> str:
    texto = f"{valor:.2f}".rstrip("0").rstrip(".")
    return "0" if texto in ("", "-0") else texto


def main() -> None:
    pasta = pasta_fontes()
    fonte = TTFont(pasta / "materialicons-regular.otf")
    glifos = fonte.getGlyphSet()
    mapa = fonte.getBestCmap()
    unidades = fonte["head"].unitsPerEm
    escala = 24 / unidades
    nomes = codepoints(pasta)

    caminhos = {}
    faltando = []
    for icone in ICONES:
        # No Flutter, Icons.<nome> é o estilo "baseline" quando ele existe.
        codigo = nomes.get(f"{icone}_baseline", nomes.get(icone))
        if codigo is None or codigo not in mapa:
            faltando.append(icone)
            continue
        caneta = SVGPathPen(glifos, ntos=numero)
        # A fonte tem o y para cima e 512 unidades; o SVG, y para baixo e 24.
        glifos[mapa[codigo]].draw(TransformPen(caneta, (escala, 0, 0, -escala, 0, 24)))
        caminhos[icone] = caneta.getCommands()

    if faltando:
        sys.exit(f"Ícones não encontrados na fonte: {', '.join(faltando)}")

    linhas = [
        "/*! Material Icons, Google, licença Apache 2.0 */",
        "const ICONES = {",
        *(f"  {json.dumps(nome)}: {json.dumps(caminho)}," for nome, caminho in sorted(caminhos.items())),
        "};",
        "",
    ]
    SAIDA.write_text("\n".join(linhas), encoding="utf-8", newline="\n")
    print(f"{len(caminhos)} ícones em {SAIDA.relative_to(RAIZ)}")


if __name__ == "__main__":
    main()
