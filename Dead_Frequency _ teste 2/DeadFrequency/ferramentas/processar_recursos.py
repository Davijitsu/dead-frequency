"""Prepara os recursos definitivos do Dead Frequency para o Godot.

- Cenário: reduz para 960x540 (resolução interna).
- Akemi: remove o fundo xadrez "desenhado" (o PNG original não tem alfa),
  limpa a franja clara do contorno, recorta e reduz para ~220 px de altura
  com alfa binário (bordas duras de pixel art).

Uso: python3 processar_recursos.py <cenario.png> <akemi.png> <pasta_do_projeto>
"""
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage as ndi

cen_src, akemi_src, root = Path(sys.argv[1]), Path(sys.argv[2]), Path(sys.argv[3])
ALTURA_AKEMI = 220

# ---------- Cenário ----------
bg = Image.open(cen_src).convert("RGB")
bg = bg.resize((960, 540), Image.Resampling.LANCZOS)
(root / "assets/backgrounds").mkdir(parents=True, exist_ok=True)
bg.save(root / "assets/backgrounds/academia.png")

# ---------- Akemi ----------
img = Image.open(akemi_src).convert("RGBA")
rgb = np.asarray(img.convert("RGB")).astype(int)
alfa_original = np.asarray(img.getchannel("A"))
mx, mn = rgb.max(2), rgb.min(2)

if alfa_original.min() < 255:
    fundo = alfa_original < 128  # já tinha transparência real
else:
    # Xadrez falso: tons neutros claros (branco ~254 e cinza ~226)
    neutro_claro = (mx - mn <= 10) & (mn >= 200)
    lab, n = ndi.label(neutro_claro)
    borda = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))) - {0}
    fundo = np.isin(lab, list(borda))

    # Buracos internos que também são xadrez (mistura dos dois tons)
    for i in range(1, n + 1):
        if i in borda:
            continue
        reg = lab == i
        if reg.sum() < 300:
            continue
        v = mn[reg]
        if (v >= 245).mean() > 0.2 and (v < 235).mean() > 0.2:
            fundo |= reg

    # Franja clara antisserrilhada colada ao fundo
    franja = (mx - mn <= 16) & (mn >= 185)
    for _ in range(3):
        fundo |= ndi.binary_dilation(fundo) & franja

alfa = np.where(fundo, 0, 255).astype(np.uint8)
# remove pontinhos soltos
lab, n = ndi.label(alfa > 0)
if n > 1:
    tam = ndi.sum(alfa > 0, lab, range(1, n + 1))
    maior = int(np.argmax(tam)) + 1
    alfa[(lab != maior) & (lab > 0) & np.isin(lab, [i + 1 for i, t in enumerate(tam) if t < 200])] = 0

rgba = np.dstack([rgb.astype(np.uint8), alfa])
akemi = Image.fromarray(rgba, "RGBA")
akemi = akemi.crop(akemi.getbbox())

escala = ALTURA_AKEMI / akemi.height
novo = (round(akemi.width * escala), ALTURA_AKEMI)
peq = akemi.convert("RGBa").resize(novo, Image.Resampling.BOX).convert("RGBA")
a = np.asarray(peq).copy()
a[..., 3] = np.where(a[..., 3] >= 128, 255, 0)
a[a[..., 3] == 0, :3] = 0
peq = Image.fromarray(a, "RGBA")
peq = peq.crop(peq.getbbox())

(root / "assets/characters/akemi").mkdir(parents=True, exist_ok=True)
peq.save(root / "assets/characters/akemi/idle.png")

# Centro entre os pés: média horizontal das 6 linhas de baixo
base = np.asarray(peq)[..., 3][-6:] > 0
xs = np.where(base.any(0))[0]
info = {
    "largura": peq.width,
    "altura": peq.height,
    "pes_esq": int(xs.min()),
    "pes_dir": int(xs.max()),
    "centro_pes": (int(xs.min()) + int(xs.max())) / 2,
}
print(json.dumps(info))
