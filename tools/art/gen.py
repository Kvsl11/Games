"""Gera imagens com a API do Gemini (Nano Banana). A chave vem de GEMINI_API_KEY e nunca é exibida.

uso: python3 gen.py <arquivo_prompt.txt> <saida.png> [--model M] [--aspect 1:1] [--size 2K] [--ref img.png ...]
"""
import argparse, base64, json, os, sys, time, urllib.request, urllib.error

ap = argparse.ArgumentParser()
ap.add_argument('prompt_file')
ap.add_argument('out')
ap.add_argument('--model', default='gemini-3-pro-image')
ap.add_argument('--aspect', default='1:1')
ap.add_argument('--size', default='2K')
ap.add_argument('--ref', action='append', default=[])
a = ap.parse_args()

key = os.environ.get('GEMINI_API_KEY')
if not key:
    sys.exit('GEMINI_API_KEY ausente')
parts = [{'text': open(a.prompt_file, encoding='utf-8').read()}]
for r in a.ref:
    mime = 'image/jpeg' if r.lower().endswith(('.jpg', '.jpeg')) else 'image/png'
    parts.append({'inline_data': {'mime_type': mime, 'data': base64.b64encode(open(r, 'rb').read()).decode()}})
img_cfg = {'aspectRatio': a.aspect}
if a.size:
    img_cfg['imageSize'] = a.size
body = {'contents': [{'parts': parts}],
        'generationConfig': {'responseModalities': ['IMAGE'], 'imageConfig': img_cfg}}
url = f'https://generativelanguage.googleapis.com/v1beta/models/{a.model}:generateContent'
req = urllib.request.Request(url, data=json.dumps(body).encode(), headers={'Content-Type': 'application/json', 'x-goog-api-key': key})
t0 = time.time()
for attempt in range(3):
    try:
        with urllib.request.urlopen(req, timeout=300) as resp:
            d = json.load(resp)
        break
    except urllib.error.HTTPError as e:
        msg = e.read().decode()[:400]
        if e.code in (429, 500, 503) and attempt < 2:
            time.sleep(10 * (attempt + 1)); continue
        sys.exit(f'HTTP {e.code}: {msg}')
saved = False
for cand in d.get('candidates', []):
    for p in cand.get('content', {}).get('parts', []):
        data = p.get('inlineData') or p.get('inline_data')
        if data:
            open(a.out, 'wb').write(base64.b64decode(data['data']))
            saved = True
            break
    if saved:
        break
if not saved:
    sys.exit('sem imagem na resposta: ' + json.dumps(d)[:600])
u = d.get('usageMetadata', {})
print(f'ok {a.out} ({time.time() - t0:.0f}s) tokens_saida={u.get("candidatesTokenCount")}')
