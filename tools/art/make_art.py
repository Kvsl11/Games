"""Gera (com o Nano Banana via API do Gemini) e processa toda a arte do jogo.

uso: python3 make_art.py [grupo ...]   grupos: players enemies npcs props ground ui  (padrão: todos)
     --only id1,id2   gera só esses itens
A chave vem da variável de ambiente GEMINI_API_KEY. Imagens já geradas ficam em tools/art/raw/ e não são refeitas.
"""
import argparse, os, subprocess, sys
from PIL import Image
import catalog as C
import process as P

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
RAW = os.path.join(HERE, 'raw')
ASSETS = os.path.join(ROOT, 'assets')
MODEL = os.environ.get('ART_MODEL', 'gemini-3-pro-image')
OFFLINE = False  # --offline: só processa imagens que já estão em raw/ (ex.: geradas no app do Gemini)


def gen(name, prompt, aspect='1:1', refs=(), size='2K'):
    out = os.path.join(RAW, name + '.png')
    if os.path.exists(out):
        return out
    if OFFLINE:
        return None
    pf = os.path.join(RAW, name + '.txt')
    open(pf, 'w', encoding='utf-8').write(prompt)
    cmd = [sys.executable, '-I', os.path.join(HERE, 'gen.py'), pf, out, '--model', MODEL, '--aspect', aspect, '--size', size]
    for r in refs:
        cmd += ['--ref', r]
    print('gerando', name, '...', flush=True)
    res = subprocess.run(cmd, capture_output=True, text=True)
    if res.returncode != 0:
        raise RuntimeError(f'{name}: {res.stdout[-300:]} {res.stderr[-500:]}')
    print(' ', res.stdout.strip())
    return out


def character(cid, desc, attack):
    walk = gen(cid + '_walk', C.WALK.format(camera=C.CAMERA, style=C.STYLE, bg=C.BG, desc=desc))
    if walk is None:
        return
    P.normalize_sheet(walk, os.path.join(ASSETS, 'chars', cid + '_walk.png'))
    print('ok', cid + '_walk')
    if attack:
        act = gen(cid + '_act', C.ACT.format(camera=C.CAMERA, style=C.STYLE, bg=C.BG, attack=attack), refs=[walk])
        if act is not None:
            P.normalize_sheet(act, os.path.join(ASSETS, 'chars', cid + '_act.png'), standing_rows=(0, 1))
            print('ok', cid + '_act')


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('groups', nargs='*')
    ap.add_argument('--only', default='')
    ap.add_argument('--offline', action='store_true')
    a = ap.parse_args()
    global OFFLINE
    OFFLINE = a.offline
    groups = a.groups or ['players', 'enemies', 'npcs', 'props', 'ground', 'ui']
    only = set(filter(None, a.only.split(',')))
    for d in ['chars', 'props', 'ground', 'ui']:
        os.makedirs(os.path.join(ASSETS, d), exist_ok=True)
    os.makedirs(RAW, exist_ok=True)
    ok = lambda k: not only or k in only
    if 'players' in groups:
        for cid, (desc, atk) in C.PLAYERS.items():
            if ok(cid):
                character(cid, desc, atk)
    if 'enemies' in groups:
        for cid, (desc, atk) in C.ENEMIES.items():
            if ok(cid):
                character(cid, desc, atk)
    if 'npcs' in groups:
        for cid, desc in C.NPCS.items():
            if ok(cid):
                character(cid, desc, None)
    if 'props' in groups:
        for name, (cols, rows), names, desc in C.PROP_SHEETS:
            if ok(name):
                raw = gen(name, C.PROPS.format(camera=C.CAMERA, style=C.STYLE, bg=C.BG, cols=cols, rows=rows, desc=desc),
                          aspect='1:1' if cols == rows else '4:3')
                if raw:
                    P.slice_props(raw, cols, rows, names, os.path.join(ASSETS, 'props'))
                    print('ok', name)
    if 'ground' in groups:
        for name, names, desc in C.GROUND_SHEETS:
            if ok(name):
                raw = gen(name, C.GROUND.format(style=C.STYLE, desc=desc))
                if raw:
                    P.split_ground(raw, names, os.path.join(ASSETS, 'ground'))
                    print('ok', name)
    if 'ui' in groups:
        for name, (aspect, prompt) in C.UI.items():
            if ok(name):
                raw = gen('ui_' + name, prompt, aspect=aspect)
                if not raw:
                    continue
                Image.open(raw).convert('RGB').resize((1600, 900), Image.LANCZOS).save(
                    os.path.join(ASSETS, 'ui', name + '.jpg'), quality=90)
    print('pronto')


if __name__ == '__main__':
    main()
