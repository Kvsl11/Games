sym = open('sticker.svg.part').read()
cell = '<div class="c"><svg viewBox="0 0 200 200"><use href="#st"/></svg></div>'

def page(n):
    return f'<section class="page"><div class="grid">{cell * n}</div></section>'

css = """
@page{size:A4;margin:0} *{margin:0;padding:0;box-sizing:border-box}
body{background:#fff}
.page{width:210mm;height:297mm;padding:9mm;page-break-after:always;overflow:hidden}
.grid{display:grid;grid-template-columns:repeat(5,38.4mm);grid-auto-rows:55.8mm;width:192mm}
.c{display:flex;align-items:center;justify-content:center}
.c svg{width:37mm;height:37mm}
"""
html = ('<!doctype html><html><head><meta charset="utf-8"><title>Broches Boas Férias</title>'
        '<link href="https://fonts.googleapis.com/css2?family=Fredoka:wght@600;700&family=Pacifico&display=swap" rel="stylesheet">'
        f'<style>{css}</style></head><body>'
        f'<svg width="0" height="0" style="position:absolute">{sym}</svg>'
        f'{page(25)}{page(25)}</body></html>')
open('broches.html', 'w').write(html)
