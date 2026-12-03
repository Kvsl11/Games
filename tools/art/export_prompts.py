"""Gera docs/PROMPTS_GEMINI.md: a lista de prompts para gerar a arte à mão no app do Gemini."""
import os
import catalog as C

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, '..', '..', 'docs', 'PROMPTS_GEMINI.md')

items = []  # (fase, nome do arquivo, prompt, anexar, formato)
fmt_c = 'quadrado (1:1)'
items.append((1, 'ui_title', C.UI['title'][1], None, 'paisagem 16:9'))
for name, names, desc in C.GROUND_SHEETS:
    items.append((1, name, C.GROUND.format(style=C.STYLE, desc=desc), None, fmt_c))
for name, (cols, rows), names, desc in C.PROP_SHEETS:
    items.append((1, name, C.PROPS.format(camera=C.CAMERA, style=C.STYLE, bg=C.BG, cols=cols, rows=rows, desc=desc), None,
                  fmt_c if cols == rows else 'paisagem 4:3'))
first_players = ['hunter_m', 'hunter_f']
first_enemies = ['zombie_m', 'werewolf', 'vampire_lord', 'witch_old']
for cid in first_players:
    desc, atk = C.PLAYERS[cid]
    items.append((1, cid + '_walk', C.WALK.format(camera=C.CAMERA, style=C.STYLE, bg=C.BG, desc=desc), None, fmt_c))
for cid in first_enemies:
    desc, atk = C.ENEMIES[cid]
    items.append((1, cid + '_walk', C.WALK.format(camera=C.CAMERA, style=C.STYLE, bg=C.BG, desc=desc), None, fmt_c))
items.append((1, 'priestess_walk', C.WALK.format(camera=C.CAMERA, style=C.STYLE, bg=C.BG, desc=C.NPCS['priestess']), None, fmt_c))
for cid, (desc, atk) in C.PLAYERS.items():
    if cid not in first_players:
        items.append((2, cid + '_walk', C.WALK.format(camera=C.CAMERA, style=C.STYLE, bg=C.BG, desc=desc), None, fmt_c))
for cid, (desc, atk) in C.ENEMIES.items():
    if cid not in first_enemies:
        items.append((2, cid + '_walk', C.WALK.format(camera=C.CAMERA, style=C.STYLE, bg=C.BG, desc=desc), None, fmt_c))
items.append((2, 'ui_creator', C.UI['creator'][1], None, 'paisagem 16:9'))
for cid, (desc, atk) in list(C.PLAYERS.items()) + list(C.ENEMIES.items()):
    items.append((3, cid + '_act', C.ACT.format(camera=C.CAMERA, style=C.STYLE, bg=C.BG, attack=atk), cid + '_walk', fmt_c))

phases = {1: 'Fase 1 — o essencial (o jogo já fica bonito com isto)',
          2: 'Fase 2 — as outras classes, monstros e a tela de criação',
          3: 'Fase 3 — animações de ataque, dano e morte (uma por personagem)'}
lines = ['# Prompts para gerar a arte no Gemini (Nano Banana)', '',
         'Como usar:',
         '1. Abra o app do **Gemini**, escolha gerar imagem e cole o prompt (em inglês, funciona melhor).',
         '2. Se o item pedir para **anexar** uma imagem, anexe a imagem indicada que você gerou antes '
         '(isso mantém o mesmo personagem).',
         '3. Mande as imagens geradas no chat do Claude **dizendo o nome do item** (ex.: "hunter_m_walk"). '
         'Pode mandar várias de uma vez.',
         '4. O fundo magenta e as cores verde/azul no cabelo e no casaco são de propósito: o jogo recorta o fundo '
         'e troca essas cores pela sua escolha na criação de personagem.', '',
         'Dica: se a imagem vier com o personagem cortado, grudado em outro quadro ou com texto, gere de novo.', '']
n = 0
for ph in (1, 2, 3):
    lines += ['## ' + phases[ph], '']
    for fase, name, prompt, attach, fmt in items:
        if fase != ph:
            continue
        n += 1
        lines.append(f'### {n}. `{name}`  ·  formato {fmt}')
        if attach:
            lines.append(f'**Anexe:** a imagem `{attach}` que você gerou.')
        lines += ['', '```', prompt.strip(), '```', '']
os.makedirs(os.path.dirname(OUT), exist_ok=True)
open(OUT, 'w', encoding='utf-8').write('\n'.join(lines))
print('itens:', n, '->', os.path.abspath(OUT))
