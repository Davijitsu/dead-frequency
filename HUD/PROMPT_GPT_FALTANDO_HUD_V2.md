Preciso completar o pacote do HUD V2 da Akemi Sato (pixel art 16-bit, mesmo estilo do hud_base.png e do preview.png que já te enviei). Já tenho: hud_base.png (2172×208, fundo transparente, barras vazias e sem números) e preview.png (2172×208, com valores de exemplo). Faltam os arquivos abaixo. Gere todos exatamente nas medidas pedidas, PNG RGBA com fundo transparente, sem antialiasing, sem sombra fora da área e sem texto extra.

1) hp_fill.png, parry_fill.png, ki_fill.png
- Cada um é SÓ o preenchimento da barra CHEIA (100%), recortado no retângulo do canal da barra no hud_base.png, sem moldura e sem fundo.
- HP vermelho, PARRY azul, KI dourado, com os mesmos segmentos inclinados do preview.png, mas indo até o fim do canal.
- O tamanho de cada PNG deve ser exatamente a largura × altura do canal da barra no hud_base.png, e o desenho deve encaixar pixel a pixel quando colado na posição (x, y) do canal.
- O jogo recorta o preenchimento da esquerda para a direita (mostra de 0 até largura × valor/100), então a textura não pode ter nada fora do formato do canal.

2) digits.png
- Uma tira com 11 caracteres na ordem: 0 1 2 3 4 5 6 7 8 9 :
- Cada caractere ocupa 5 px de largura × 7 px de altura, com 1 px transparente entre eles (passo de 6 px). Tamanho total: 65 × 7 px.
- Caractere n começa em x = n × 6. Os dois-pontos ficam na posição 10 (x = 60).
- Mesmo estilo dos números amarelos/dourados do preview.png (TIME 02:59, SCORE 00001250, COMBO x 03), cor sólida com contorno escuro se couber em 5×7.

3) hud_manifest.json (coordenadas no espaço 2172×208 do hud_base.png), exatamente neste formato:
{
  "base": "hud_base.png",
  "digits": "digits.png",
  "bars": {
    "hp":    {"file": "hp_fill.png",    "rect": [x, y, largura, altura], "max": 100},
    "parry": {"file": "parry_fill.png", "rect": [x, y, largura, altura], "max": 100},
    "ki":    {"file": "ki_fill.png",    "rect": [x, y, largura, altura], "max": 100}
  },
  "numbers": {
    "time":  {"center": [x, y], "scale": s},
    "score": {"center": [x, y], "scale": s},
    "combo": {"center": [x, y], "scale": s}
  }
}
- "rect" de cada barra = posição e tamanho do canal no hud_base.png (o mesmo tamanho do PNG de preenchimento correspondente).
- "center" = centro onde o texto deve ficar: tempo "MM:SS" dentro do torii (onde está 02:59 no preview), score com 8 dígitos à direita de "SCORE" (onde está 00001250) e combo com 2 dígitos depois de "COMBO x" (onde está 03).
- "scale" = número inteiro que multiplica os dígitos de 5×7 para ficarem do tamanho dos números do preview.png (o tempo é maior que o score).

Entregue os 5 arquivos (hp_fill.png, parry_fill.png, ki_fill.png, digits.png, hud_manifest.json) prontos para baixar, de preferência num zip, sem mudar o hud_base.png.
