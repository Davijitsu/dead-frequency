Preciso da barra de vida do inimigo ANDREAD para o HUD do meu beat 'em up (pixel art 16-bit, estilo arcade anos 90). Ela tem que combinar com o hud_base.png da Akemi Sato que você já fez (mesma paleta vinho/dourado, mesmas molduras douradas com cantos, mesmo tipo de letra pixelada do "1P AKEMI SATO", mesma espessura de pixel). A imagem anexa é o ANDREAD: use o rosto dele como retrato.

Layout (espelhado em relação ao da Akemi):
- O retrato pequeno do ANDREAD (só cabeça e ombros, olhando para a ESQUERDA) fica na ponta DIREITA, dentro de uma moldura dourada no mesmo estilo do retrato da Akemi.
- À esquerda do retrato: o nome "ANDREAD" escrito em letras pixeladas claras (igual ao "1P AKEMI SATO", sem o "1P"), e embaixo do nome um canal de vida comprido, com o mesmo estilo de segmentos inclinados da barra de HP da Akemi.
- A barra é só de HP (vermelha). Não precisa de PARRY, KI, tempo, score ou combo.
- Ela vai ficar no lado direito da tela, logo abaixo do HUD principal.

Entregue estes arquivos, PNG RGBA com fundo transparente, sem antialiasing, sem sombra fora da área e sem nenhum texto além de "ANDREAD":

1) andread_bar_base.png, 880 × 120 px
   - Moldura, retrato, nome e o canal da barra VAZIO (escuro, igual ao canal vazio do hud_base.png).
   - Sem números, sem valores, sem preenchimento vermelho.

2) andread_hp_fill.png
   - Só o preenchimento vermelho da barra CHEIA (100%), com os segmentos inclinados, recortado exatamente no formato do canal: sem moldura e sem fundo.
   - O tamanho do PNG deve ser exatamente a largura × altura do canal no andread_bar_base.png, e ele deve encaixar pixel a pixel quando colado na posição (x, y) do canal.
   - Fora do formato do canal tudo transparente, porque o jogo recorta esse PNG conforme a vida.

3) andread_bar_manifest.json, neste formato exato (coordenadas no espaço 880 × 120 do andread_bar_base.png):
{
  "base": "andread_bar_base.png",
  "bars": {
    "hp": {"file": "andread_hp_fill.png", "rect": [x, y, largura, altura], "max": 100, "fill_direction": "right_to_left"}
  }
}
   - "rect" = posição e tamanho do canal no andread_bar_base.png (o mesmo tamanho do andread_hp_fill.png).
   - "fill_direction" = "right_to_left": a vida fica presa no lado do retrato (direita) e, conforme ele apanha, a barra esvazia da esquerda para a direita.

Também quero um preview.png (880 × 120) com a barra em uns 60%, só para referência. Entregue tudo num zip, sem mudar o hud_base.png.
