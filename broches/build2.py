import base64,sys
A=sys.argv[1]
def d(n,mime='image/png'): return f"data:{mime};base64,"+base64.b64encode(open(f"{A}/{n}",'rb').read()).decode()
img=lambda n,x,y,s,r=0: f'<image href="{d(n+".png")}" x="{x}" y="{y}" width="{s}" height="{s}" transform="rotate({r} {x+s/2} {y+s/2})"/>'
sym=f'''<symbol id="st" viewBox="0 0 200 200">
<defs><clipPath id="cc"><circle cx="100" cy="100" r="94"/></clipPath>
<radialGradient id="glow" cx=".5" cy=".55" r=".5"><stop offset="0" stop-color="#fff" stop-opacity=".35"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient>
<linearGradient id="txt" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ff8a3d"/><stop offset="1" stop-color="#ff3f6c"/></linearGradient>
<filter id="sh" x="-20%" y="-20%" width="140%" height="140%"><feDropShadow dx="0" dy="1.2" stdDeviation="1.2" flood-color="#000" flood-opacity=".35"/></filter></defs>
<g clip-path="url(#cc)">
<image href="{d('beach.jpg','image/jpeg')}" x="-62" y="0" width="301" height="200" preserveAspectRatio="xMidYMid slice"/>
<rect width="200" height="200" fill="url(#glow)"/>
<g filter="url(#sh)">
{img('flipflop',150,58,46,18)}
{img('ball',150,108,30)}
{img('umbrella',-4,62,58,-8)}
{img('sunglasses',76,8,48,-6)}
{img('crab',34,150,30)}
{img('icecream',136,146,32,14)}
{img('shell',8,128,22,-10)}
</g></g>
<g font-family="'Fredoka', sans-serif" text-anchor="middle" paint-order="stroke" stroke-linejoin="round">
<text x="100" y="82" font-size="30" font-weight="700" fill="#fff" stroke="#0b6e99" stroke-width="6.5">Boas</text>
<text x="100" y="114" font-size="36" font-weight="700" fill="url(#txt)" stroke="#fff" stroke-width="7.5">Férias!</text>
<text x="100" y="136" font-family="'Pacifico', cursive" font-size="13.5" fill="#fff" stroke="#0b6e99" stroke-width="4">Com carinho,</text>
<text x="100" y="155" font-size="15" font-weight="700" fill="#0b6e99" stroke="#fff" stroke-width="4.5">Prof. Andressa</text>
<text x="100" y="185" font-size="17" font-weight="700" fill="#ff6b2c" stroke="#fff" stroke-width="4.5" letter-spacing="1">2026</text>
</g>
<circle cx="100" cy="100" r="94" fill="none" stroke="#fff" stroke-width="5"/>
<circle cx="100" cy="100" r="97" fill="none" stroke="#0b9fd1" stroke-width="2.5"/>
</symbol>'''
open('sticker.svg.part','w').write(sym)
