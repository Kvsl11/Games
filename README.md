# Taverna Carmesim 🍷🐺🧛

Arcade de sobrevivência para celular feito em **Godot 4**, com clima de horror gótico vitoriano.
Você é a taverneira de uma taverna numa cidade gótica sob a lua de sangue. Monstros famintos
avançam pelas ruas de pedra e você precisa servir cada um antes que ele invada a taverna.

![Tela inicial](docs/previa_menu.jpg)
![Partida](docs/previa_gameplay.jpg)

## Como jogar
- **Toque numa rua** (ou nos números 1–3 à direita) para mover a taverneira.
- **SANGUE / CARNE / POÇÃO**: serve o pedido na rua atual. Cada monstro mostra o que quer num balão.
- Acertou: o monstro vai embora e às vezes **devolve o prato vazio**. Esteja na rua certa para pegar!
- Errou o pedido: o monstro fica furioso e mais rápido.
- Erros, desperdício e pratos perdidos enchem o medidor da **HORDA**. Horda cheia = vários monstros de uma vez.
- Acertos seguidos aumentam o multiplicador de pontos (até x5).
- Se um monstro chegar à taverna, a noite acaba.

### Monstros
| Monstro | Aparece | Comportamento |
|---|---|---|
| Zumbi | desde o início | lento e constante |
| Lobisomem | 20 s | muito rápido |
| Vampiro | 35 s | de vez em quando vira morcegos e avança de repente |
| Fantasma | 50 s | fica intangível por instantes: o pedido atravessa ele |
| Bruxa | 65 s | lenta, mas precisa ser servida 2 vezes |

Teclado (PC): setas/W-S movem, Z = sangue, X = carne, C = poção, Esc = pausa.

## Abrir no Godot do celular (Android)
1. No celular, baixe o ZIP do repositório (GitHub → botão **Code** → **Download ZIP**).
2. Extraia o ZIP (por exemplo com o app *Arquivos*) numa pasta como `Documentos/`.
3. Abra o **Godot Editor** → **Importar** → navegue até a pasta extraída → selecione `project.godot`.
4. Toque em **Importar e editar** e depois no botão ▶ (Executar) no canto superior.

Precisa do Godot **4.2 ou superior**.

## Arte e créditos
- Cenário, tela inicial, personagens e itens gerados com IA no **Higgsfield** (Nano Banana 2);
  personagens e itens recortados do fundo para virar sprites.
- Logo e placa da taverna desenhados com as fontes Pirata One e Cinzel (licença OFL, incluída em `assets/fonts/`).
- Efeitos sonoros e música sintetizados por código.

## Estrutura
| Arquivo | Função |
|---|---|
| `scripts/main.gd` | Lógica do jogo, telas (menu, como jogar, ajustes, pausa, fim), HUD e controles |
| `scripts/balance.gd` | **Todos os números de balanceamento**: velocidades, monstros, ritmo, pontos, horda |
| `scripts/draw_util.gd` | Desenho da interface (painéis, botões, textos) |
| `scripts/sfx.gd` | Efeitos sonoros e música sintetizados em código |
| `scripts/save_data.gd` | Recorde e preferências salvos no aparelho |
| `assets/sprites/` | Cenário, tela inicial, personagens, itens e logo |
| `assets/fonts/` | Fontes Pirata One e Cinzel com as licenças |

Para deixar o jogo mais fácil ou mais difícil, mexa só em `scripts/balance.gd`.
