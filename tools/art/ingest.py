"""Coloca uma imagem recebida (ex.: baixada do app do Gemini) no cache raw/ com o nome do item.

uso: python3 ingest.py <arquivo> <nome_do_item>     ex.: python3 ingest.py ~/Downloads/x.jpg hunter_m_walk
depois: python3 make_art.py --offline
"""
import os, sys
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
src, name = sys.argv[1], sys.argv[2]
os.makedirs(os.path.join(HERE, 'raw'), exist_ok=True)
Image.open(src).convert('RGB').save(os.path.join(HERE, 'raw', name + '.png'))
print('ok', name)
