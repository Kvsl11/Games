# Cérebro Express 🧠🥤

Arcade de sobrevivência para celular feito em **Godot 4**: você comanda o balcão de um fast food
no meio de um cemitério e precisa alimentar zumbis famintos antes que eles invadam o balcão.

Toda a arte e todo o som são gerados por código: o projeto não tem nenhuma imagem ou áudio externo.

## Como jogar
- **Toque numa fila** (ou nos números 1–4 à direita) para mover a cozinheira.
- **CÉREBRO** / **SUCO**: serve o item na fila atual. Cada zumbi mostra o pedido no balão.
- Acertou: o zumbi vai embora e às vezes **devolve o prato vazio**. Esteja na fila para pegar!
- Errou o pedido, desperdiçou comida ou deixou prato quebrar: o medidor da **HORDA** sobe.
  Horda cheia = vários zumbis de uma vez.
- Acertos seguidos aumentam o multiplicador de pontos (até x5).
- Zumbis especiais: **corredor** (rápido, depois de 25 s) e **grandão** (come 2 vezes, depois de 50 s).
- Se um zumbi chegar ao balcão, o expediente acaba.

Teclado (PC): setas/W-S movem, Z = cérebro, X = suco, Esc = pausa.

## Abrir no Godot do celular (Android)
1. No celular, baixe o ZIP do repositório (GitHub → botão **Code** → **Download ZIP**).
2. Extraia o ZIP (por exemplo com o app *Arquivos*) numa pasta como `Documentos/`.
3. Abra o **Godot Editor** → **Importar** → navegue até a pasta `cerebro_express` → selecione `project.godot`.
4. Toque em **Importar e editar** e depois no botão ▶ (Executar) no canto superior.

Precisa do Godot **4.2 ou superior**.

## Estrutura
| Arquivo | Função |
|---|---|
| `scripts/main.gd` | Lógica do jogo, telas (menu, como jogar, ajustes, pausa, fim), HUD e controles |
| `scripts/balance.gd` | **Todos os números de balanceamento**: velocidades, ritmo, pontos, horda |
| `scripts/draw_util.gd` | Desenho dos zumbis, cozinheira, itens e cenário |
| `scripts/sfx.gd` | Efeitos sonoros e música sintetizados em código |
| `scripts/save_data.gd` | Recorde e preferências salvos no aparelho |

Para deixar o jogo mais fácil ou mais difícil, mexa só em `scripts/balance.gd`.
