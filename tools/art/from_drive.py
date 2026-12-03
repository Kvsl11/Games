"""Importa a arte gerada no ChatGPT (pasta do Drive) para o jogo."""
import os, sys
import numpy as np
from PIL import Image, ImageFilter
import process as P

SRC = sys.argv[1]
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
CH = os.path.join(ROOT, 'assets', 'chars')
s = lambda f: os.path.join(SRC, f)

WALK = {'hunter_m': '09_hunter_m_walk.jpg', 'hunter_f': '10_hunter_f_walk.jpg', 'zombie_m': '11_zombie_m_walk.jpg',
        'werewolf': '12_werewolf_walk.jpg', 'vampire_lord': '13_vampire_lord_walk.jpg', 'witch_old': '14_witch_old_walk.jpg',
        'priestess': '15_priestess_walk.jpg', 'duelist_m': '16_duelist_m_walk.jpg', 'duelist_f': '17_duelist_f_walk.jpg',
        'occult_m': '18_occult_m_walk.jpg', 'occult_f': '19_occult_f_walk.jpg', 'zombie_f': '20_zombie_f_walk.jpg',
        'thrall': '21_thrall_walk.jpg', 'vampire_lady': '22_vampire_lady_walk.jpg', 'witch_young': '32_asset.jpg'}
ACT = {'witch_old': 'x_1796304004572.jpg', 'duelist_m': 'x_1796304306844.jpg', 'duelist_f': 'x_1796304306844.jpg',
       'occult_m': 'x_1796304064035.jpg', 'occult_f': 'x_1796304083054.jpg', 'zombie_f': 'x_1796304100430.jpg',
       'thrall': 'x_1796304114520.jpg', 'vampire_lady': 'x_1796304129180.jpg', 'vampire_bride': 'x_1796304150637.jpg',
       'vampire_elder': 'x_1796304165216.jpg', 'vampire_brute': 'x_1796304185599.jpg', 'witch_young': 'x_1796304245908.jpg'}

for cid, f in WALK.items():
    P.normalize_sheet(s(f), os.path.join(CH, cid + '_walk.png'))
    for old in ('_pose.png', '_attack.png'):
        if os.path.exists(os.path.join(CH, cid + old)):
            os.remove(os.path.join(CH, cid + old))
    print('walk', cid)
for cid, f in ACT.items():
    out = os.path.join(CH, cid + '_act.png')
    P.normalize_sheet(s(f), out, standing_rows=(0, 1))
    print('act', cid)
    if cid not in WALK:
        # sem folha de caminhada: pose (preparo de ataque p/ baixo) e golpe vindos da folha de ação
        sheet = Image.open(out)
        for idx, name in ((0, '_pose.png'), (1, '_attack.png')):
            cell = sheet.crop((idx * 192, 0, idx * 192 + 192, 192)).resize((384, 384), Image.LANCZOS)
            canvas = Image.new('RGBA', (420, 390), (0, 0, 0, 0))
            canvas.alpha_composite(cell, (18, 378 - 360))
            canvas.save(os.path.join(CH, cid + name))
        os.remove(out)

PD = os.path.join(ROOT, 'assets', 'props')
P.slice_props(s('04_props_buildings.jpg'), 2, 2, ['house_a', 'house_b', 'house_c', 'crypt'], PD)
P.slice_props(s('05_props_cathedral.jpg'), 1, 1, ['cathedral'], PD)
P.slice_props(s('06_props_manor.jpg'), 1, 1, ['manor'], PD)
P.slice_props(s('07_props_nature.jpg'), 3, 2, ['tree_dead', 'tree_pine', 'tree_oak', 'bush', 'rock', 'hedge'], PD)
P.slice_props(s('08_props_street.jpg'), 4, 3, ['grave_a', 'grave_b', 'grave_c', 'statue', 'lamp_post', 'checkpoint',
                                               'fountain', 'bench', 'fence', 'carriage', 'barrels', 'candles'], PD)
print('props')
GD = os.path.join(ROOT, 'assets', 'ground')
P.split_ground(s('02_ground_a.jpg'), ['cobble', 'cobble_dark', 'grave_soil', 'cathedral_floor'], GD)
P.split_ground(s('03_ground_b.jpg'), ['manor_garden', 'forest_floor', 'dirt', 'grass'], GD)
print('chão')
Image.open(s('01_ui_title.jpg')).convert('RGB').resize((1600, 893), Image.LANCZOS).save(
    os.path.join(ROOT, 'assets', 'ui', 'title.jpg'), quality=92)
print('título')
