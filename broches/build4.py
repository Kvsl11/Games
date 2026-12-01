import base64,sys
A=sys.argv[1]
def d(n): return "data:image/png;base64,"+base64.b64encode(open(f"{A}/{n}.png",'rb').read()).decode()
def obj(n,x,y,s,r=0,shadow=True,sw=None):
    sh=f'<ellipse cx="{x+s/2}" cy="{y+s*0.9}" rx="{(sw or s*0.42)}" ry="{s*0.09}" fill="#a8742c" opacity=".35"/>' if shadow else ''
    return sh+f'<image href="{d(n)}" x="{x}" y="{y}" width="{s}" height="{s}" transform="rotate({r} {x+s/2} {y+s/2})"/>'
H=86  # horizon
SH=124 # shoreline
sym=f'''<symbol id="st" viewBox="0 0 200 200">
<defs><clipPath id="cc"><circle cx="100" cy="100" r="94"/></clipPath>
<linearGradient id="sky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#3fb4ef"/><stop offset=".7" stop-color="#9bdcfb"/><stop offset="1" stop-color="#d8f4ff"/></linearGradient>
<linearGradient id="sea" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#1a9fd6"/><stop offset=".55" stop-color="#22c1d6"/><stop offset="1" stop-color="#6fe3da"/></linearGradient>
<linearGradient id="sand" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#f8dfa6"/><stop offset="1" stop-color="#eebd6e"/></linearGradient>
<linearGradient id="cloud" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff"/><stop offset="1" stop-color="#d6eefb"/></linearGradient>
<linearGradient id="hill" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#4caf50"/><stop offset="1" stop-color="#2e7d32"/></linearGradient>
<radialGradient id="sunG"><stop offset="0" stop-color="#fff7c2"/><stop offset=".35" stop-color="#ffe066"/><stop offset=".55" stop-color="#ffcf3a" stop-opacity=".55"/><stop offset="1" stop-color="#ffcf3a" stop-opacity="0"/></radialGradient>
<linearGradient id="txt" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ff8a3d"/><stop offset="1" stop-color="#ff3f6c"/></linearGradient>
<filter id="soft"><feGaussianBlur stdDeviation=".6"/></filter>
<filter id="sh" x="-20%" y="-20%" width="140%" height="140%"><feDropShadow dx="0" dy="1" stdDeviation=".8" flood-color="#000" flood-opacity=".25"/></filter></defs>
<g clip-path="url(#cc)">
<rect width="200" height="200" fill="url(#sky)"/>
<circle cx="152" cy="36" r="32" fill="url(#sunG)"/><circle cx="152" cy="36" r="11" fill="#ffe873"/>
<g fill="url(#cloud)" filter="url(#soft)">
<path d="M14,48 a9,9 0 0 1 14,-8 a12,12 0 0 1 22,2 a8,8 0 0 1 6,14 h-40 a6,6 0 0 1 -2,-8z"/>
<path d="M150,66 a6,6 0 0 1 10,-5 a9,9 0 0 1 16,2 a5,5 0 0 1 4,10 h-28 a4,4 0 0 1 -2,-7z"/>
</g>
<g fill="none" stroke="#2a5f80" stroke-width="1.2" stroke-linecap="round" opacity=".8"><path d="M118,24 q3,-3 6,0 q3,-3 6,0"/><path d="M130,32 q2,-2 4,0 q2,-2 4,0"/></g>
<path d="M-5,{H+1} q20,-12 42,-4 q12,3 22,4z" fill="url(#hill)"/>
<path d="M30,{H-5} q2,-10 -2,-18" stroke="#7a4a1e" stroke-width="1.6" fill="none"/>
<g fill="#2e7d32" transform="translate(28,{H-23})"><path d="M0,0 q-8,-3 -13,3 q7,-3 13,-3z"/><path d="M0,0 q8,-4 13,2 q-7,-2 -13,-2z"/><path d="M0,0 q-3,-7 2,-10 q-2,5 -2,10z"/></g>
<path d="M150,{H+1} q12,-6 26,-2 q8,1 30,2z" fill="#3f9e48"/>
<rect x="0" y="{H}" width="200" height="{SH-H+6}" fill="url(#sea)"/>
<rect x="0" y="{H}" width="200" height="1.4" fill="#fff" opacity=".6"/>
<g stroke="#fff" stroke-linecap="round" fill="none" opacity=".55">
<path d="M20,{H+8} q6,-2 12,0" stroke-width="1.1"/><path d="M160,{H+10} q8,-2 16,0" stroke-width="1.2"/><path d="M8,{H+22} q8,-2 16,0" stroke-width="1.3"/><path d="M172,{H+26} q8,-2 14,0" stroke-width="1.3"/>
</g>
<g transform="translate(0,{SH-152})">
<path d="M0,152 q10,-6 20,-2 t22,0 t22,-1 t22,2 t22,-2 t22,1 t22,0 t22,-1 t22,1 V260 H0z" fill="#c9eef0" opacity=".9"/>
<path d="M0,156 q12,-6 24,-2 t24,0 t24,-1 t24,2 t24,-2 t24,1 t24,0 t24,0 V260 H0z" fill="url(#sand)"/>
<path d="M0,152 q10,-6 20,-2 t22,0 t22,-1 t22,2 t22,-2 t22,1 t22,0 t22,-1 t22,1" fill="none" stroke="#fff" stroke-width="2.6" stroke-linecap="round"/>
</g>
<g fill="#d9a55a" opacity=".55"><circle cx="40" cy="150" r=".9"/><circle cx="64" cy="188" r=".8"/><circle cx="96" cy="158" r=".7"/><circle cx="132" cy="190" r=".9"/><circle cx="170" cy="160" r=".8"/><circle cx="104" cy="180" r=".6"/></g>
<g transform="translate(150,184) rotate(15)"><path d="M0,-6 L1.8,-1.8 6,-1.8 2.6,1 4.3,5.2 0,2.6 -4.3,5.2 -2.6,1 -6,-1.8 -1.8,-1.8z" fill="#ff8a65" stroke="#e5603d" stroke-width=".6" stroke-linejoin="round"/></g>
<g filter="url(#sh)">
{obj('umbrella',10,108,58,0,True,20)}
{obj('ball',62,160,22)}
{obj('flipflop',86,166,22,72,True,9)}
{obj('flipflop',96,170,22,60,True,9)}
{obj('sunglasses',118,166,22,-8,True,8)}
{obj('crab',148,140,28)}
{obj('shell',44,178,15,-10)}
</g></g>
<g font-family="'Fredoka', sans-serif" text-anchor="middle" paint-order="stroke" stroke-linejoin="round">
<text x="100" y="30" font-size="16" font-weight="700" fill="#ff6b2c" stroke="#fff" stroke-width="4.5" letter-spacing="1">2026</text>
<text x="100" y="64" font-size="30" font-weight="700" fill="#fff" stroke="#0b6e99" stroke-width="6.5">Boas</text>
<text x="100" y="97" font-size="36" font-weight="700" fill="url(#txt)" stroke="#fff" stroke-width="7.5">Férias!</text>
<text x="100" y="118" font-family="'Pacifico', cursive" font-size="13" fill="#fff" stroke="#0b6e99" stroke-width="4">Com carinho,</text>
<text x="104" y="139" font-size="14.5" font-weight="700" fill="#0b6e99" stroke="#fff" stroke-width="4.5">Prof. Andressa</text>
</g>
<circle cx="100" cy="100" r="94" fill="none" stroke="#fff" stroke-width="5"/>
<circle cx="100" cy="100" r="97" fill="none" stroke="#0b9fd1" stroke-width="2.5"/>
</symbol>'''
open('sticker.svg.part','w').write(sym)
