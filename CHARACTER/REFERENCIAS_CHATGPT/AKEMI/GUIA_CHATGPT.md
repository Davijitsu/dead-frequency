# Akemi Sato: redesenhar os sprites no ChatGPT

> **Para usar: siga o `PROMPT_ETAPAS.md`** (o mesmo processo do Davi: guarda aprovada, regras, depois 8 etapas de 4 sheets, ZIP no fim).

Mesmo processo que deu certo com o Andread e o Davi: **uma aparência aprovada** primeiro, depois as animações **em alta definição**, sempre com a mesma aparência.

O que muda na Akemi:
- **Consistência**: hoje o cabelo, o rosto, o tom do kimono e até o tamanho dela mudam de uma animação para outra (compare as poses em `02_poses.png`).
- **Socos e chutes mais longos** (karate_jab, karate_punch, karate_kick, karate_kick_left, flying_kick, flying_punch, counter_soco, counter_chute): braço ou perna totalmente esticados, passo à frente, o golpe vai bem mais longe que hoje. Por isso esses golpes usam a grade larga (3x2) e alguns vêm em 2 partes.
- O resto do visual fica **igual**.

As imagens desta pasta saem dos sprites do jogo, na escala e com os pés alinhados como no jogo. Para gerar de novo:
`Godot_console.exe --headless --path . -s res://ferramentas/gerar_referencias.gd -- akemi`

| Arquivo | Para que serve |
|---|---|
| `00_lineup.png` | Davi, Andread e Akemi (à direita) em guarda, escala real |
| `01_identidade.png` | A guarda atual da Akemi ampliada: a "cara oficial" dela |
| `02_poses.png` | Poses que já existem (só consulta) |
| `<animação>.png` | O movimento atual, quadro a quadro (para consultar ou anexar se ele errar um golpe) |

## Regras para dar certo

1. **Uma conversa nova** no ChatGPT, só para a Akemi. Não misture personagens.
2. **Uma animação por imagem.** Quando ele junta várias, as personagens saem minúsculas.
3. Primeiro aprove a **guarda de karatê** (Mensagem 1). Ela vira a referência de todas as outras.
4. Corrija na mesma conversa, citando a sheet e o quadro (frases no fim do `PROMPT_ETAPAS.md`).
5. Salve o que ficar bom em `CHARACTER/AKEMI SATO/novos/<nome da lista>.png` (ou o ZIP `AKEMI_HD.zip` no fim) e me avise. Eu tiro o fundo, corto, alinho os pés, igualo a altura e mostro no jogo.
6. Se ele começar a mudar a personagem, abra uma conversa nova, cole a Mensagem 2 com a guarda aprovada e continue da etapa onde parou.
