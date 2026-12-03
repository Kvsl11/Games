"""Extrai a arte das colagens geradas pelo app do Gemini (componentes já identificados à mão)."""
import os, sys
import numpy as np
from PIL import Image, ImageFilter
from scipy import ndimage
import process as P

COL = sys.argv[1]
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
A = P.key_out(Image.open(os.path.join(COL, 'A.png')))
B = P.key_out(Image.open(os.path.join(COL, 'B.png')))
RAW_B = Image.open(os.path.join(COL, 'B.png')).convert('RGB')


def labels(rgba):
    solid = rgba[..., 3] > 128
    lab, n = ndimage.label(solid)
    return lab, ndimage.find_objects(lab)


LA, OA = labels(A)
LB, OB = labels(B)


BOXES_A = {12: (864, 937, 27, 120), 6: (965, 1039, 19, 124), 19: (860, 949, 132, 228), 18: (965, 1044, 131, 239), 7: (1067, 1247, 22, 239), 27: (9, 329, 267, 440), 28: (343, 440, 272, 384), 30: (451, 517, 273, 383), 25: (523, 631, 260, 383), 80: (360, 419, 392, 441), 81: (454, 510, 393, 441), 79: (525, 633, 388, 441), 36: (667, 718, 278, 348), 29: (757, 801, 272, 348), 24: (840, 887, 259, 349), 21: (929, 965, 253, 350), 32: (1001, 1033, 274, 349), 40: (1106, 1131, 288, 349), 71: (989, 1080, 365, 434), 68: (740, 822, 357, 436), 69: (841, 915, 364, 411), 73: (1092, 1184, 367, 436), 53: (1154, 1239, 312, 365), 74: (1195, 1245, 374, 434), 10: (401, 499, 27, 124), 11: (504, 602, 27, 124), 14: (401, 499, 130, 228), 15: (504, 602, 130, 228), 8: (630, 730, 26, 125), 9: (733, 829, 26, 125), 16: (630, 730, 131, 230), 17: (733, 829, 131, 230)}
BOXES_B = {15: (614, 721, 272, 450), 109: (1047, 1192, 645, 762), 16: (772, 871, 272, 450), 111: (1279, 1412, 658, 777), 20: (938, 1044, 275, 445), 110: (1484, 1641, 651, 778), 10: (1093, 1253, 267, 442), 8: (1299, 1429, 265, 450), 160: (18, 139, 806, 928), 9: (1505, 1634, 265, 444), 168: (180, 294, 816, 928), 63: (47, 133, 473, 617), 54: (200, 323, 467, 620), 172: (314, 417, 819, 928), 64: (423, 507, 473, 619), 176: (452, 531, 821, 927), 57: (605, 716, 471, 619), 161: (566, 682, 806, 927), 58: (786, 871, 471, 618), 173: (708, 804, 819, 926), 56: (951, 1049, 469, 619), 171: (837, 949, 818, 928), 75: (1139, 1245, 504, 615), 182: (990, 1086, 826, 928), 65: (1328, 1442, 473, 618), 178: (1115, 1226, 824, 928), 59: (1515, 1634, 471, 617), 179: (1249, 1342, 824, 926), 107: (37, 147, 636, 788), 159: (1363, 1442, 804, 933), 106: (209, 355, 635, 787), 163: (1466, 1564, 814, 928), 108: (413, 518, 636, 787), 174: (1580, 1663, 819, 926)}


def resolve(lab, box):
    x0, x1, y0, y1 = box
    sub = lab[y0:y1, x0:x1]
    ids, counts = np.unique(sub[sub > 1], return_counts=True)
    return int(ids[np.argmax(counts)])


def cut(rgba, lab, objs, key, pad=14):
    boxes = BOXES_A if lab is LA else BOXES_B
    main = resolve(lab, boxes[key])
    s = objs[main - 1]
    y0, y1, x0, x1 = s[0].start, s[0].stop, s[1].start, s[1].stop
    Y0, Y1, X0, X1 = max(0, y0 - pad), y1 + pad, max(0, x0 - pad), x1 + pad
    keep = np.zeros(lab.shape, bool)
    keep[lab == main] = True
    # pedaços soltos (arma, efeito do golpe) dentro da caixa, menos o rótulo "#N" acima do personagem
    sub = lab[Y0:Y1, X0:X1]
    for l in np.unique(sub):
        if l in (0, 1, main):
            continue
        o = objs[l - 1]
        if o[0].stop <= y0 + 2:
            continue
        # rótulos "#N" do Gemini: pedacinhos no canto superior esquerdo da célula
        if (o[0].stop - o[0].start) < 22 and o[1].start < x0 + (x1 - x0) * 0.35 and o[0].start < y0 + (y1 - y0) * 0.3:
            continue
        if o[0].start >= Y0 and o[0].stop <= Y1 and o[1].start >= X0 and o[1].stop <= X1:
            keep[lab == l] = True
    ys, xs = np.where(keep)
    part = rgba[ys.min():ys.max() + 1, xs.min():xs.max() + 1].copy()
    part[..., 3] = np.where(keep[ys.min():ys.max() + 1, xs.min():xs.max() + 1], part[..., 3], 0)
    return Image.fromarray(part)


def save_char(img, path, height=330):
    k = height / img.height
    im = img.resize((max(1, round(img.width * k)), height), Image.LANCZOS).filter(ImageFilter.UnsharpMask(1.2, 60, 2))
    a = np.asarray(im)[..., 3] > 128
    xs = np.where(a[int(a.shape[0] * 0.85):].any(0))[0]
    cx = (xs[0] + xs[-1]) / 2 if len(xs) else im.width / 2
    W = max(420, int(im.width + 2 * abs(im.width / 2 - cx)) + 20)
    canvas = Image.new('RGBA', (W, 390), (0, 0, 0, 0))
    canvas.alpha_composite(im, (int(round(W / 2 - cx)), 378 - height))
    canvas.save(path)


CHARS = {  # id: (pose, ataque)
    'hunter_m': (15, 109), 'hunter_f': (16, 111), 'zombie_m': (20, 110), 'werewolf': (10, None),
    'vampire_lord': (8, 160), 'witch_old': (9, 168), 'priestess': (63, None), 'duelist_m': (54, 172),
    'duelist_f': (64, 176), 'occult_m': (57, 161), 'occult_f': (58, 173), 'zombie_f': (56, 171),
    'thrall': (75, 182), 'vampire_lady': (65, 178), 'vampire_bride': (59, 179), 'vampire_elder': (107, 159),
    'vampire_brute': (106, 163), 'witch_young': (108, 174),
}
cd = os.path.join(ROOT, 'assets', 'chars')
os.makedirs(cd, exist_ok=True)
for cid, (pose, atk) in CHARS.items():
    p = cut(B, LB, OB, pose)
    save_char(p, os.path.join(cd, cid + '_pose.png'))
    if atk:
        a = cut(B, LB, OB, atk, pad=30)
        # pose de ataque na mesma escala da pose parada
        k = 330 / p.height
        a2 = a.resize((max(1, round(a.width * k)), max(1, round(a.height * k))), Image.LANCZOS)
        save_char(a2, os.path.join(cd, cid + '_attack.png'), height=a2.height if a2.height < 378 else 370)
    print('ok', cid)

PROPS = {'house_a': 12, 'house_b': 6, 'house_c': 19, 'crypt': 18, 'cathedral': 7, 'manor': 27,
         'tree_dead': 28, 'tree_pine': 30, 'tree_oak': 25, 'bush': 80, 'rock': 81, 'hedge': 79,
         'grave_a': 36, 'grave_b': 29, 'grave_c': 24, 'statue': 21, 'lamp_post': 32, 'checkpoint': 40,
         'fence': 71, 'fountain': 68, 'bench': 69, 'carriage': 73, 'barrels': 53, 'candles': 74}
pd = os.path.join(ROOT, 'assets', 'props')
os.makedirs(pd, exist_ok=True)
for name, comp in PROPS.items():
    im = cut(A, LA, OA, comp, pad=4)
    k = 2.0
    im = im.resize((im.width * 2, im.height * 2), Image.LANCZOS).filter(ImageFilter.UnsharpMask(1.5, 70, 2))
    im.save(os.path.join(pd, name + '.png'))
print('props ok')

GROUND = {'cobble': 10, 'cobble_dark': 11, 'grave_soil': 14, 'cathedral_floor': 15,
          'manor_garden': 8, 'forest_floor': 9, 'grass': 16, 'dirt': 17}
gd = os.path.join(ROOT, 'assets', 'ground')
os.makedirs(gd, exist_ok=True)
rawA = Image.open(os.path.join(COL, 'A.png')).convert('RGB')
for name, comp in GROUND.items():
    s = OA[resolve(LA, BOXES_A[comp]) - 1]
    q = rawA.crop((s[1].start + 3, s[0].start + 3, s[1].stop - 3, s[0].stop - 3))
    P.make_seamless(q, 256).save(os.path.join(gd, name + '.jpg'), quality=92)
print('chão ok')

ud = os.path.join(ROOT, 'assets', 'ui')
os.makedirs(ud, exist_ok=True)
t = RAW_B.crop((42, 26, 385, 219)).resize((1600, 900), Image.LANCZOS).filter(ImageFilter.UnsharpMask(2, 80, 2))
t.save(os.path.join(ud, 'title.jpg'), quality=90)
c = RAW_B.crop((620, 632, 940, 790)).resize((1600, 900), Image.LANCZOS).filter(ImageFilter.GaussianBlur(3))
c.save(os.path.join(ud, 'creator.jpg'), quality=90)
print('ui ok')
