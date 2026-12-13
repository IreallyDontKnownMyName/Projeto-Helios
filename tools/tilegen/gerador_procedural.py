# =====================================================================
#  Gerador procedural de tiles 64x64 - Apagão Solar
#
#  COMO USAR (Google Colab ou computador com: pip install pillow)
#  1) Deixe ESCOLHAS vazio e rode: o script cria folhas de amostra
#     numeradas em amostras/ (paredes, bordas e obstáculos).
#  2) Olhe as folhas, anote os números de que gostou e preencha ESCOLHAS
#     por estágio (veja o exemplo abaixo, que são as escolhas atuais da equipe).
#  3) Rode de novo: os escolhidos são exportados em tiles/.
#
#  Mesma SEMENTE_BASE = mesmos candidatos. Troque a semente para ver outros.
# =====================================================================
from PIL import Image, ImageDraw
import random, math, os, colorsys

SEMENTE_BASE = 2026
QUANTIDADE = 24          # candidatos por tipo
# Escolhas da equipe para os tiles em assets/tiles/. Deixe {} para gerar amostras.
ESCOLHAS = {
    "cinturao": {"parede": [14, 17], "borda": [5], "obstaculo": [21]},
    "coroa":    {"parede": [9, 10],  "borda": [15], "obstaculo": [10]},
    "fornalha": {"parede": [23, 21], "borda": [4], "obstaculo": [16]},
}
TAM = 64

# ---------------------------------------------------------------------
# PALETAS GERADAS POR REGRA
# Cada estágio só define um tom (matiz), a saturação e o brilho máximo.
# A rampa de 5 cores sai de uma regra: do escuro ao claro, girando o tom
# para o azul nas sombras e para o amarelo nos brilhos.
# ---------------------------------------------------------------------
ESTAGIOS = {
    #            matiz (0-360)  saturação  brilho máx.  matiz do detalhe
    "cinturao": (225,           0.22,      0.62,        20),
    "coroa":    (200,           0.45,      0.72,        45),
    "fornalha": (8,             0.70,      0.70,        42),
}
# Obstáculos usam OUTRA paleta, de material diferente da parede, para não se
# confundirem com ela: rocha quente no Cinturão, cristal claro na Coroa e
# basalto escuro com brasas na Fornalha.
ESTAGIOS_OBSTACULO = {
    "cinturao": (28,            0.38,      0.70,        200),
    "coroa":    (45,            0.28,      0.95,        190),
    "fornalha": (250,           0.18,      0.48,        30),
}
PAPEIS = ["contorno", "sombra", "base", "luz", "brilho"]


def gerar_paleta(matiz, sat, brilho_max, matiz_detalhe):
    paleta = {}
    for i, papel in enumerate(PAPEIS):
        t = i / (len(PAPEIS) - 1)                  # 0 = mais escuro, 1 = mais claro
        h = (matiz + (-12 * (1 - t)) + (10 * t)) % 360
        s = sat * (0.75 + 0.35 * math.sin(t * math.pi))
        v = 0.09 + (brilho_max - 0.09) * (t ** 1.1)
        paleta[papel] = colorsys.hsv_to_rgb(h / 360, min(s, 1), v)
    paleta["detalhe"] = colorsys.hsv_to_rgb(matiz_detalhe / 360, 0.75, 0.55)
    paleta["respiro"] = colorsys.hsv_to_rgb(matiz_detalhe / 360, 0.85, 0.85)
    cores = {k: tuple(int(c * 255) for c in v) + (255,) for k, v in paleta.items()}
    cores["projetada"] = (0, 0, 0, 110)   # sombra semitransparente no chão
    return cores


# ---------------------------------------------------------------------
# FERRAMENTAS
# Um tile é uma grade 64x64 com o PAPEL da cor em cada pixel (None = vazio).
# ---------------------------------------------------------------------
def grade(valor=None):
    return [[valor] * TAM for _ in range(TAM)]


def px(g, x, y, papel):
    if 0 <= x < TAM and 0 <= y < TAM:
        g[y][x] = papel


def ret(g, x0, y0, x1, y1, papel):
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            px(g, x, y, papel)


def sombrear(mascara, g, sorteio, borda_luz=2, borda_sombra=3):
    """Regra de luz para qualquer forma: contorno por fora, luz em cima/esquerda,
    sombra embaixo/direita, base no meio."""
    def dentro(x, y):
        return 0 <= x < TAM and 0 <= y < TAM and mascara[y][x]
    for y in range(TAM):
        for x in range(TAM):
            if not mascara[y][x]:
                continue
            if not (dentro(x - 1, y) and dentro(x + 1, y) and dentro(x, y - 1) and dentro(x, y + 1)):
                g[y][x] = "contorno"
            elif not dentro(x, y - borda_luz) or not dentro(x - borda_luz, y):
                g[y][x] = "luz"
            elif not dentro(x, y + borda_sombra) or not dentro(x + borda_sombra, y):
                g[y][x] = "sombra"
            else:
                g[y][x] = "base"


# ---------------------------------------------------------------------
# REGRAS DA PAREDE
# A parede é dividida em placas por subdivisão aleatória (64 -> 32 -> 16).
# Cada placa sorteia: chanfro, rebites, grade de ventilação, riscos, manchas.
# As frestas ficam sempre na direita/embaixo de cada placa, então o tile
# emenda sozinho quando repetido.
# ---------------------------------------------------------------------
def dividir(x, y, tam, sorteio, chance, placas):
    if tam > 16 and sorteio.random() < chance:
        meio = tam // 2
        if sorteio.random() < 0.3:        # divisão só em faixas horizontais
            dividir_ret(x, y, tam, meio, sorteio, placas)
            dividir_ret(x, y + meio, tam, meio, sorteio, placas)
            return
        for dy in (0, meio):
            for dx in (0, meio):
                dividir(x + dx, y + dy, meio, sorteio, chance * 0.6, placas)
    else:
        placas.append((x, y, tam, tam))


def dividir_ret(x, y, w, h, sorteio, placas):
    placas.append((x, y, w, h))


def desenhar_placa(g, x, y, w, h, sorteio, estilo):
    ret(g, x, y, x + w - 1, y + h - 1, "base")
    c = estilo["chanfro"]
    ret(g, x, y, x + w - 1, y + c - 1, "luz")
    ret(g, x, y, x + c - 1, y + h - 1, "luz")
    ret(g, x, y + h - 1 - c, x + w - 1, y + h - 2, "sombra")
    ret(g, x + w - 1 - c, y, x + w - 2, y + h - 2, "sombra")
    ret(g, x, y + h - 1, x + w - 1, y + h - 1, "contorno")
    ret(g, x + w - 1, y, x + w - 1, y + h - 1, "contorno")
    px(g, x, y, "brilho")
    m = c + 2
    if estilo["rebites"] == "cantos" and w >= 16 and h >= 16:
        for rx, ry in [(m, m), (w - m - 3, m), (m, h - m - 3), (w - m - 3, h - m - 3)]:
            px(g, x + rx, y + ry, "brilho"); px(g, x + rx + 1, y + ry + 1, "contorno")
    elif estilo["rebites"] == "linha" and h >= 16:
        for rx in range(m, w - m - 2, 6):
            px(g, x + rx, y + m, "brilho"); px(g, x + rx + 1, y + m + 1, "contorno")
    if w >= 32 and h >= 16 and sorteio.random() < estilo["chance_ventilacao"]:
        vx, vy = x + w // 2 - 8, y + h // 2 - 4
        for i in range(0, 8, 2):
            ret(g, vx, vy + i, vx + 15, vy + i, "contorno")
            ret(g, vx, vy + i + 1, vx + 15, vy + i + 1, "sombra")
    if sorteio.random() < estilo["chance_risco"] and w >= 16:
        rx, ry = x + sorteio.randint(3, max(3, w - 12)), y + sorteio.randint(3, max(3, h - 8))
        passo = sorteio.choice([1, 2])
        for i in range(sorteio.randint(3, 6)):
            for k in range(passo):
                px(g, rx + i * passo + k, ry + i, "sombra")
    if sorteio.random() < estilo["chance_mancha"]:
        mx, my = x + sorteio.randint(3, max(3, w - 6)), y + sorteio.randint(3, max(3, h - 6))
        for _ in range(sorteio.randint(3, 7)):
            px(g, mx + sorteio.randint(0, 2), my + sorteio.randint(0, 2), "detalhe")


def estilo_parede(sorteio):
    return {
        "chance_divisao": sorteio.uniform(0.3, 0.95),
        "chanfro": sorteio.choice([1, 1, 2]),
        "rebites": sorteio.choice(["cantos", "cantos", "linha", "nenhum"]),
        "chance_ventilacao": sorteio.uniform(0.0, 0.5),
        "chance_risco": sorteio.uniform(0.1, 0.6),
        "chance_mancha": sorteio.uniform(0.0, 0.5),
    }


def parede(semente):
    sorteio = random.Random(semente)
    estilo = estilo_parede(sorteio)
    placas = []
    dividir(0, 0, TAM, sorteio, estilo["chance_divisao"], placas)
    g = grade()
    for (x, y, w, h) in placas:
        desenhar_placa(g, x, y, w, h, sorteio, estilo)
    return g


# ---------------------------------------------------------------------
# REGRAS DA BORDA (parede em cima, arena embaixo)
# Corpo da parede + beirada com altura, nervuras e, às vezes, faixa de aviso.
# ---------------------------------------------------------------------
def borda(semente):
    sorteio = random.Random(semente)
    g = parede(semente)
    topo = sorteio.choice([40, 44, 48])
    frente = sorteio.choice([8, 10, 12])
    for y in range(topo, TAM):
        for x in range(TAM):
            g[y][x] = None
    ret(g, 0, topo, 63, topo, "brilho")
    ret(g, 0, topo + 1, 63, topo + 2, "luz")
    ret(g, 0, topo + 3, 63, topo + 3, "contorno")
    y0, y1 = topo + 4, min(topo + 3 + frente, 62)
    ret(g, 0, y0, 63, y1, "sombra")
    espaco = sorteio.choice([4, 8, 16])
    for x in range(espaco // 2, TAM, espaco):
        ret(g, x, y0, x, y1, "contorno")
        px(g, x + 1, y0, "base")
    if sorteio.random() < 0.35:            # faixa de aviso diagonal
        for y in range(y0 + 2, y0 + 5):
            for x in range(TAM):
                if ((x + y) // 4) % 2 == 0:
                    px(g, x, y, "detalhe")
    if sorteio.random() < 0.4:             # luzes de sinalização
        for x in range(sorteio.choice([8, 16]), TAM, 32):
            px(g, x, y1 - 2, "respiro"); px(g, x + 1, y1 - 2, "respiro")
    ret(g, 0, y1 + 1, 63, 63, "contorno")
    return g


# ---------------------------------------------------------------------
# REGRAS DOS OBSTÁCULOS: rocha, destroço angular ou aglomerado de cristais.
# ---------------------------------------------------------------------
def mascara_rocha(sorteio):
    n = sorteio.randint(7, 11)
    raios = [sorteio.uniform(14, 25) for _ in range(n)]
    def dentro(x, y):
        dx, dy = x - 32, y - 32
        a = (math.atan2(dy, dx) % (2 * math.pi)) / (2 * math.pi) * n
        i, t = int(a), a - int(a)
        r = raios[i % n] * (1 - t) + raios[(i + 1) % n] * t
        return dx * dx + dy * dy <= r * r
    return [[dentro(x + 0.5, y + 0.5) for x in range(TAM)] for y in range(TAM)]


def dentro_poligono(pontos, x, y):
    c = False
    for i in range(len(pontos)):
        x1, y1 = pontos[i]; x2, y2 = pontos[(i + 1) % len(pontos)]
        if (y1 > y) != (y2 > y) and x < x1 + (y - y1) * (x2 - x1) / (y2 - y1):
            c = not c
    return c


def mascara_destroco(sorteio):
    n = sorteio.randint(5, 8)
    angulos = sorted(sorteio.uniform(0, 2 * math.pi) for _ in range(n))
    pontos = [(32 + math.cos(a) * sorteio.uniform(15, 27), 32 + math.sin(a) * sorteio.uniform(15, 27)) for a in angulos]
    pontos = [(round(x / 4) * 4, round(y / 4) * 4) for x, y in pontos]   # ângulos "de máquina"
    return [[dentro_poligono(pontos, x + 0.5, y + 0.5) for x in range(TAM)] for y in range(TAM)]


def mascara_cristais(sorteio):
    m = [[False] * TAM for _ in range(TAM)]
    for _ in range(sorteio.randint(3, 5)):
        bx, by = sorteio.randint(22, 42), sorteio.randint(30, 44)
        ang = sorteio.uniform(-1.0, 1.0) - math.pi / 2
        comp, larg = sorteio.uniform(14, 24), sorteio.uniform(4, 7)
        d = (math.cos(ang), math.sin(ang)); n = (-d[1], d[0])
        pontos = [(bx + n[0] * larg, by + n[1] * larg), (bx + d[0] * comp, by + d[1] * comp),
                  (bx - n[0] * larg, by - n[1] * larg), (bx - d[0] * 4, by - d[1] * 4)]
        for y in range(TAM):
            for x in range(TAM):
                if dentro_poligono(pontos, x + 0.5, y + 0.5):
                    m[y][x] = True
    return m


def obstaculo(semente):
    sorteio = random.Random(semente)
    tipo = sorteio.choice(["rocha", "destroco", "cristais"])
    mascara = {"rocha": mascara_rocha, "destroco": mascara_destroco, "cristais": mascara_cristais}[tipo](sorteio)
    g = grade()
    sombrear(mascara, g, sorteio, borda_luz=sorteio.choice([1, 2]), borda_sombra=sorteio.choice([2, 3, 4]))
    internos = [(x, y) for y in range(TAM) for x in range(TAM) if g[y][x] == "base"]
    if tipo == "destroco" and internos and sorteio.random() < 0.6:          # painel embutido
        x0, y0 = sorteio.choice(internos)
        w, h = sorteio.choice([(12, 8), (16, 12), (8, 12)])
        for y in range(y0, y0 + h):
            for x in range(x0, x0 + w):
                if 0 <= x < TAM and 0 <= y < TAM and g[y][x] == "base":
                    g[y][x] = "contorno" if (x - x0) % 4 == 3 or (y - y0) % 4 == 3 else "sombra"
    if tipo == "cristais":                                                  # veio brilhante
        for (x, y) in internos:
            if sorteio.random() < 0.08:
                g[y][x] = "brilho"
    for _ in range(sorteio.randint(0, 6)):                                  # manchas
        if internos:
            x, y = sorteio.choice(internos)
            g[y][x] = "detalhe"
    for y in range(TAM - 1, -1, -1):                                        # sombra projetada
        for x in range(TAM - 1, -1, -1):
            if mascara[y][x]:
                for d in (2, 3):
                    if x + d < TAM and y + d < TAM and g[y + d][x + d] is None:
                        g[y + d][x + d] = "projetada"
    return g


# ---------------------------------------------------------------------
# SAÍDA
# ---------------------------------------------------------------------
GERADORES = {"parede": parede, "borda": borda, "obstaculo": obstaculo}


def para_imagem(g, paleta):
    img = Image.new("RGBA", (TAM, TAM), (0, 0, 0, 0))
    for y in range(TAM):
        for x in range(TAM):
            if g[y][x] is not None:
                img.putpixel((x, y), paleta[g[y][x]])
    return img


def girar(g, vezes):
    for _ in range(vezes):
        g = [list(linha) for linha in zip(*g[::-1])]
    return g


def semente_de(tipo, numero):
    return SEMENTE_BASE * 1000 + list(GERADORES).index(tipo) * 100 + numero


def paleta_para(tipo, estagio):
    tabela = ESTAGIOS_OBSTACULO if tipo == "obstaculo" else ESTAGIOS
    return gerar_paleta(*tabela[estagio])


def folha_de_amostras(tipo, paleta, caminho, parede_fundo=None):
    """Folha numerada. Paredes aparecem repetidas 2x2 para conferir a emenda."""
    colunas, escala = 6, 3
    lado = TAM * 2 if tipo == "parede" else TAM
    celula = lado * escala + 30
    linhas = math.ceil(QUANTIDADE / colunas)
    folha = Image.new("RGBA", (colunas * celula + 10, linhas * celula + 10), (12, 12, 20, 255))
    desenho = ImageDraw.Draw(folha)
    for n in range(1, QUANTIDADE + 1):
        img = para_imagem(GERADORES[tipo](semente_de(tipo, n)), paleta)
        if tipo == "parede":
            grande = Image.new("RGBA", (lado, lado))
            for dx in (0, TAM):
                for dy in (0, TAM):
                    grande.paste(img, (dx, dy))
            img = grande
        if parede_fundo is not None:
            fundo = parede_fundo.copy()
            fundo.alpha_composite(img)
            img = fundo
        img = img.resize((lado * escala, lado * escala), Image.NEAREST)
        cx, cy = 10 + ((n - 1) % colunas) * celula, 10 + ((n - 1) // colunas) * celula
        folha.alpha_composite(img, (cx, cy + 20))
        desenho.text((cx, cy + 4), f"#{n}", fill=(255, 220, 120, 255))
    folha.save(caminho)


def exportar_escolhas():
    os.makedirs("tiles", exist_ok=True)
    for estagio, escolhas_do_estagio in ESCOLHAS.items():
        for tipo, numeros in escolhas_do_estagio.items():
            paleta = paleta_para(tipo, estagio)
            for k, n in enumerate(numeros, start=1):
                g = GERADORES[tipo](semente_de(tipo, n))
                sufixo = "" if len(numeros) == 1 else f"_{k}"
                if tipo == "borda":
                    for lado, vezes in [("cima", 0), ("dir", 1), ("baixo", 2), ("esq", 3)]:
                        para_imagem(girar(g, vezes), paleta).save(f"tiles/{estagio}_borda{sufixo}_{lado}.png")
                else:
                    para_imagem(g, paleta).save(f"tiles/{estagio}_{tipo}{sufixo}.png")
    print("Tiles exportados em tiles/")


if __name__ == "__main__":
    if ESCOLHAS:
        exportar_escolhas()
    else:
        os.makedirs("amostras", exist_ok=True)
        for estagio in ESTAGIOS:
            # obstáculos aparecem sobre um pedaço de parede para conferir o contraste
            fundo = para_imagem(parede(semente_de("parede", 1)), paleta_para("parede", estagio))
            for tipo in GERADORES:
                folha_de_amostras(tipo, paleta_para(tipo, estagio), f"amostras/{estagio}_{tipo}.png",
                                  fundo if tipo == "obstaculo" else None)
        print("Folhas de amostra em amostras/. Escolha os números e preencha ESCOLHAS.")
