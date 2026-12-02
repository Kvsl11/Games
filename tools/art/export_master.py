"""Gera docs/PROMPT_MESTRE_GEMINI.md: um único prompt para colar no Gemini e gerar toda a arte, uma imagem por vez."""
import os
import catalog as C

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, '..', '..', 'docs', 'PROMPT_MESTRE_GEMINI.md')

KEY_NOTE = " ★"


def strip_keys(desc):
    return desc.replace(' ' + C.KEYS, '').strip()


items = []
items.append(('ui_title', '16:9 wide image, no grid', C.UI['title'][1]))
for name, names, desc in C.GROUND_SHEETS:
    items.append((name, '[TEXTURE]', desc))
for name, (cols, rows), names, desc in C.PROP_SHEETS:
    items.append((name, f'[OBJECTS] grid {cols} columns x {rows} rows', desc))
order_walk = ['hunter_m', 'hunter_f', 'zombie_m', 'werewolf', 'vampire_lord', 'witch_old', 'priestess',
              'duelist_m', 'duelist_f', 'occult_m', 'occult_f', 'zombie_f', 'thrall', 'vampire_lady',
              'vampire_bride', 'vampire_elder', 'vampire_brute', 'witch_young']
walk_num = {}
for cid in order_walk:
    if cid in C.PLAYERS:
        desc = strip_keys(C.PLAYERS[cid][0]) + KEY_NOTE
    elif cid in C.ENEMIES:
        desc = C.ENEMIES[cid][0]
    else:
        desc = C.NPCS[cid]
    items.append((cid + '_walk', '[WALK]', desc))
    walk_num[cid] = len(items)
items.append(('ui_creator', '16:9 wide image, no grid', C.UI['creator'][1]))
for cid in order_walk:
    if cid in C.PLAYERS:
        atk = C.PLAYERS[cid][1]
    elif cid in C.ENEMIES:
        atk = C.ENEMIES[cid][1]
    else:
        continue
    items.append((cid + '_act', '[ACTION]', f'same character as #{walk_num[cid]}; attack style: {atk}'))

head = f"""You are the art director and artist for my 2D mobile game "Noite Escarlate", a top-down dark gothic Victorian horror action RPG. Generate ALL 44 images of the list below IN THIS SAME REPLY, one after another, in the exact order of the list, without stopping to ask me anything and without waiting for my confirmation.
- Before each image, write only its number and ID (example: "#9 hunter_m_walk"), then the image. No other explanations.
- Every item is a separate image. Never merge two items into one image.
- Never draw any text, letters, numbers, labels or watermarks inside the images (the only exception is the game title in #1).
- If you reach your output limit before #44, stop after a complete image and write "CONTINUE FROM #N". When I write "continue", resume from that number and keep generating until #44.

GLOBAL STYLE (every image): {C.STYLE}
CAMERA (characters and objects): {C.CAMERA}.

IMAGE TYPES:
[WALK] Square 1:1 sprite sheet of ONE character: an exact grid of 4 columns x 3 rows of equal square cells. The character is centered in every cell at the same size, feet at the same height in every cell, with empty space around it. Row 1: walking toward the camera (facing down), 4 frames of a smooth walk cycle. Row 2: walking to the RIGHT (facing right), 4 frames. Row 3: walking away from the camera (back view, facing up), 4 frames. Identical design, colors and size in every frame.
[ACTION] Square 1:1 sprite sheet of the SAME character as the WALK sheet indicated (copy its exact design, colors, proportions, size and style from that earlier image in this chat). Exact grid of 4 columns x 3 rows. Row 1: attack wind-up facing down, attack strike facing down, attack wind-up facing right, attack strike facing right. Row 2: attack wind-up facing up (back view), attack strike facing up, flinching from a hit facing down, flinching from a hit facing right. Row 3: a 4-frame death seen from the side facing right: staggering backwards, falling to the knees, collapsing forward, lying dead on the ground.
[OBJECTS] Separate game objects in an exact grid of the given size; one object centered in each cell, fully visible from top to base, with wide empty space between objects, nothing touching or overlapping.
[TEXTURE] Square 1:1 image: a 2x2 grid of four separate square seamless tileable ground textures seen straight from above, each filling its quadrant completely, evenly lit, no objects, no borders.

BACKGROUND RULE for [WALK], [ACTION] and [OBJECTS]: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders.
PLAYER COLOR RULE for characters marked ★ (and their [ACTION] sheets): the hair is painted in flat saturated pure green (#00E040) with shading and the main coat or robe in saturated pure blue (#1E3CFF) with shading. Use no other green or blue on these characters. (The game recolors them; this is intentional.)

THE LIST:"""

lines = [head]
for i, (name, kind, desc) in enumerate(items, 1):
    lines.append(f"#{i} {name} — {kind} — {desc}")
prompt = '\n'.join(lines)

doc = ['# Prompt mestre para o Gemini', '',
       'Cole o bloco abaixo inteiro numa conversa nova do **Gemini** (com geração de imagem).',
       'Ele tenta gerar as 44 imagens seguidas na mesma resposta. Se parar no meio, escreva **continue**.',
       'São 44 imagens. Baixe cada uma e mande aqui no chat do Claude (o Gemini escreve o nome de cada uma).', '',
       '```', prompt, '```', '']
os.makedirs(os.path.dirname(OUT), exist_ok=True)
open(OUT, 'w', encoding='utf-8').write('\n'.join(doc))
open(os.path.join(HERE, 'raw_prompt_mestre.txt'), 'w', encoding='utf-8').write(prompt)
print('itens:', len(items), 'caracteres do prompt:', len(prompt))
