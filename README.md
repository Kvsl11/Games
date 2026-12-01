# Noite Escarlate 🦇🐺🧛

RPG de ação gótico em **mundo aberto** para celular, feito em **Godot 4** (visão de cima).
Crie seu caçador e enfrente vampiros, lobisomens, zumbis e bruxas na cidade amaldiçoada de **Velmora**.

> Status: motor do jogo pronto; a arte (personagens, cenário, objetos e telas) é gerada pelo pipeline em
> `tools/art/` com o Nano Banana. Sem a arte, o jogo roda com silhuetas simples no lugar dos sprites.

## O que tem
- **Criação de personagem**: 3 classes (Caçador, Duelista, Ocultista), corpo masculino/feminino, tom de pele,
  cor do cabelo e cor do casaco (as cores são trocadas por shader, mantendo o sombreamento da arte).
- **Mundo aberto**: Praça da Lamparina, Bairro Velho, Cemitério, Catedral Profanada, Mansão Escarlate e Floresta Uivante.
- **Combate**: ataque, esquiva com invulnerabilidade, estamina, frascos de sangue, recuperar vida contra-atacando logo
  após levar dano, e a habilidade especial da classe (pistola, investida ou chama arcana).
- **Inimigos** com animação de andar, atacar, levar dano e morrer:
  zumbis (homem e mulher), lobisomem, bruxa anciã, bruxa jovem e seis vampiros
  (nobre, vampira, noiva, ancião, colosso e servo).
- **Chefes**: Lobisomem Alfa e Condessa Escarlate.
- **4 missões** dadas pela Sacerdotisa na praça.
- **Lamparinas**: descansar, subir de nível (Vigor, Resistência, Força) e viajar.
- **Morte**: seus ecos de sangue ficam onde você caiu; volte para recuperá-los.
- **Cenário vivo**: noite com luzes de lampiões e velas tremulando, chuva, névoa, relâmpagos, árvores ao vento,
  morcegos e corvos.

## Controles
- **Celular**: arraste no lado esquerdo para andar; botões Atacar, Esquivar, Especial e Frasco à direita;
  Interagir aparece perto de lamparinas, da Sacerdotisa e dos seus ecos.
- **Teclado**: WASD/setas, J atacar, K/Espaço esquivar, L especial, H/Q frasco, E interagir, Esc pausa.

## Abrir no Godot do celular (Android)
1. Baixe o ZIP do repositório (GitHub → **Code** → **Download ZIP**) e extraia.
2. No **Godot Editor** → **Importar** → selecione `project.godot` → **Importar e editar** → ▶.

Precisa do Godot **4.2 ou superior**.

## Gerar a arte
```
cd tools/art
GEMINI_API_KEY=... python3 make_art.py            # tudo
GEMINI_API_KEY=... python3 make_art.py enemies    # só um grupo
```
Requer `pillow`, `numpy` e `scipy`. O catálogo de prompts fica em `tools/art/catalog.py`.

## Estrutura
| Arquivo | Função |
|---|---|
| `scripts/rpg/main.gd` | Raiz: título, criação de personagem e mundo |
| `scripts/rpg/game_state.gd` | Estado global (autoload `G`): personagem, progresso, missões, salvamento |
| `scripts/rpg/data.gd` | **Balanceamento**: classes, inimigos, missões, mapa |
| `scripts/rpg/world.gd` | Mundo aberto, inimigos, luzes da noite, missões, morte e descanso |
| `scripts/rpg/player.gd` / `enemy.gd` / `actor.gd` | Jogador, IA dos inimigos e animação por folhas de sprite |
| `scripts/rpg/hud.gd` | HUD, controles de toque, minimapa e menus |
| `scripts/rpg/fx.gd` / `weather.gd` | Efeitos de combate e clima |
| `shaders/` | Troca de cores da customização, noite com luzes, balanço ao vento |
| `tools/art/` | Pipeline de geração e processamento da arte |
