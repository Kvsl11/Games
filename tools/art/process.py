"""Pós-processamento da arte gerada: recorte do fundo magenta, normalização das folhas de sprite,
separação de objetos e texturas de chão sem emenda."""
import numpy as np
from PIL import Image, ImageFilter
from scipy import ndimage

CELL = 192
FEET_Y = 180
TARGET_H = 166


def strip_grid(a):
    """Apaga linhas de grade (colunas/linhas quase inteiras que não são magenta), pintando-as de magenta."""
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    mag = (r > 120) & (b > 120) & (g < np.minimum(r, b) * 0.6)
    H, W = mag.shape
    cols = (~mag).mean(0) > 0.95
    rows = (~mag).mean(1) > 0.95
    for x in np.where(cols)[0]:
        a[:, max(0, x - 1):x + 2] = (255, 0, 255)
    for y in np.where(rows)[0]:
        a[max(0, y - 1):y + 2, :] = (255, 0, 255)
    return a


def key_out(img: Image.Image, grid=False):
    """Remove o fundo magenta (ligado às bordas + bolsões grandes). Retorna RGBA (numpy uint8)."""
    a = np.asarray(img.convert('RGB')).astype(np.float32)
    if grid:
        a = strip_grid(a.copy())
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    mag = (r > 120) & (b > 120) & (g < np.minimum(r, b) * 0.6) & (np.abs(r - b) < 110)
    lab, n = ndimage.label(mag)
    edge = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))) - {0}
    bg = np.isin(lab, list(edge))
    sizes = ndimage.sum(np.ones_like(lab), lab, range(1, n + 1))
    for l in range(1, n + 1):
        if l not in edge and sizes[l - 1] > 3:
            bg |= lab == l
    alpha = (~bg).astype(np.float32)
    soft = np.asarray(Image.fromarray((alpha * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.7))) / 255.0
    alpha = np.minimum(alpha, soft * 1.2).clip(0, 1)
    # tira o reflexo magenta nas bordas
    spill = np.clip(np.minimum(r, b) - g, 0, None)
    near = ndimage.binary_dilation(bg, iterations=3)
    k = np.where(near, 0.85, 0.25)[..., None]
    a[..., 0] -= spill * k[..., 0]
    a[..., 2] -= spill * k[..., 0]
    out = np.dstack([a.clip(0, 255), alpha * 255]).astype(np.uint8)
    return out


def _components(rgba, min_frac=0.0006):
    solid = rgba[..., 3] > 128
    lab, n = ndimage.label(solid)
    if n == 0:
        return lab, []
    sizes = ndimage.sum(solid, lab, range(1, n + 1))
    keep = [i + 1 for i in range(n) if sizes[i] >= solid.size * min_frac]
    return lab, keep


def split_grid(rgba, cols, rows):
    """Atribui cada pedaço recortado à célula da grade onde fica seu centro. Retorna lista de máscaras por célula."""
    H, W = rgba.shape[:2]
    lab, keep = _components(rgba)
    cells = [np.zeros((H, W), bool) for _ in range(cols * rows)]
    for l in keep:
        cy, cx = ndimage.center_of_mass(lab == l)
        c = min(cols - 1, int(cx / (W / cols)))
        r = min(rows - 1, int(cy / (H / rows)))
        cells[r * cols + c] |= lab == l
    # pedacinhos (armas, gotas) que ficaram de fora: vão para a célula mais próxima
    solid = rgba[..., 3] > 128
    lab2, n2 = ndimage.label(solid)
    for l in range(1, n2 + 1):
        m = lab2 == l
        if any((m & cm).any() for cm in cells):
            continue
        cy, cx = ndimage.center_of_mass(m)
        c = min(cols - 1, int(cx / (W / cols)))
        r = min(rows - 1, int(cy / (H / rows)))
        cells[r * cols + c] |= m
    return cells


def normalize_sheet(src_path, out_path, standing_rows=(0, 1, 2)):
    """Folha 4x3 da IA -> grade 4x3 de células 192x192, mesma escala, pés em (96,180)."""
    rgba = key_out(Image.open(src_path), grid=True)
    cells = split_grid(rgba, 4, 3)
    boxes = []
    for m in cells:
        m2 = ndimage.binary_dilation(m, iterations=2) & (rgba[..., 3] > 8)
        if not m2.any():
            boxes.append(None)
            continue
        ys, xs = np.where(m2)
        boxes.append((xs.min(), ys.min(), xs.max() + 1, ys.max() + 1, m2))
    heights = [b[3] - b[1] for i, b in enumerate(boxes) if b and (i // 4) in standing_rows]
    if not heights:
        raise RuntimeError('nenhum quadro encontrado em ' + src_path)
    s = TARGET_H / float(np.median(heights))
    for b in boxes:
        if b:
            s = min(s, 186.0 / (b[2] - b[0]), 178.0 / (b[3] - b[1]))
    sheet = Image.new('RGBA', (CELL * 4, CELL * 3), (0, 0, 0, 0))
    for i, b in enumerate(boxes):
        if not b:
            continue
        x0, y0, x1, y1, m = b
        part = rgba[y0:y1, x0:x1].copy()
        part[..., 3] = np.where(m[y0:y1, x0:x1], part[..., 3], 0)
        ys, xs = np.where(part[..., 3] > 128)
        cx = xs.mean() if len(xs) else (x1 - x0) / 2
        im = Image.fromarray(part)
        w, h = max(1, round(im.width * s)), max(1, round(im.height * s))
        im = im.resize((w, h), Image.LANCZOS)
        col, row = i % 4, i // 4
        px = col * CELL + round(CELL / 2 - cx * s)
        py = row * CELL + FEET_Y - h
        tile = Image.new('RGBA', (CELL * 4, CELL * 3), (0, 0, 0, 0))
        tile.alpha_composite(im, (max(0, px), max(0, py)))
        # corta o que vazar da célula
        cell_mask = Image.new('L', tile.size, 0)
        cell_mask.paste(255, (col * CELL, row * CELL, (col + 1) * CELL, (row + 1) * CELL))
        tile.putalpha(Image.fromarray(np.minimum(np.asarray(tile)[..., 3], np.asarray(cell_mask))))
        sheet.alpha_composite(tile)
    sheet.save(out_path)
    return s


def slice_props(src_path, cols, rows, names, out_dir, min_frac=0.002):
    """Separa os objetos de uma folha em PNGs individuais (base no centro inferior), em ordem de leitura."""
    rgba = key_out(Image.open(src_path))
    cells = split_grid(rgba, cols, rows) if cols * rows > 1 else [rgba[..., 3] > 128]
    for name, m in zip(names, cells):
        m2 = ndimage.binary_dilation(m, iterations=2) & (rgba[..., 3] > 8)
        if not m2.any():
            print('  aviso: objeto vazio', name)
            continue
        ys, xs = np.where(m2)
        x0, y0, x1, y1 = xs.min(), ys.min(), xs.max() + 1, ys.max() + 1
        part = rgba[y0:y1, x0:x1].copy()
        part[..., 3] = np.where(m2[y0:y1, x0:x1], part[..., 3], 0)
        im = Image.fromarray(part)
        if im.width > 1024:
            k = 1024 / im.width
            im = im.resize((1024, max(1, round(im.height * k))), Image.LANCZOS)
        im.save(f'{out_dir}/{name}.png')


def make_seamless(img: Image.Image, size=512):
    """Textura ladrilhável: mistura a imagem com ela mesma deslocada, escondendo as emendas."""
    img = img.convert('RGB').resize((size, size), Image.LANCZOS)
    a = np.asarray(img).astype(np.float32)
    shifted = np.roll(np.roll(a, size // 2, 0), size // 2, 1)
    y, x = np.mgrid[0:size, 0:size] / (size - 1)
    wx = 1 - np.abs(x - 0.5) * 2
    wy = 1 - np.abs(y - 0.5) * 2
    w = np.clip(np.minimum(wx, wy) * 3.0, 0, 1)[..., None]
    out = a * w + shifted * (1 - w)
    return Image.fromarray(out.clip(0, 255).astype(np.uint8))


def split_ground(src_path, names, out_dir):
    img = Image.open(src_path).convert('RGB')
    W, H = img.size
    for i, name in enumerate(names):
        c, r = i % 2, i // 2
        q = img.crop((c * W // 2 + 8, r * H // 2 + 8, (c + 1) * W // 2 - 8, (r + 1) * H // 2 - 8))
        make_seamless(q).save(f'{out_dir}/{name}.jpg', quality=90)
