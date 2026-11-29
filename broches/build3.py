import base64,sys
A=sys.argv[1]
def d(n,mime='image/png'): return f"data:{mime};base64,"+base64.b64encode(open(f"{A}/{n}",'rb').read()).decode()
img=lambda n,x,y,s,r=0: f'<image href="{d(n+".png")}" x="{x}" y="{y}" width="{s}" height="{s}" transform="rotate({r} {x+s/2} {y+s/2})"/>'
sym=f'''<symbol id="st" viewBox="0 0 200 200">
<defs><clipPath id="cc"><circle cx="100" cy="100" r="94"/></clipPath>
<radialGradient id="glow" cx=".5" cy=".55" r=".5"><stop offset="0" stop-color="#fff" stop-opacity=".35"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient>
<linearGradient id="txt" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ff8a3d"/><stop offset="1" stop-color="#ff3f6c"/></linearGradient>
<linearGradient id="sky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#3fb4ef"/><stop offset=".55" stop-color="#8fd8fb"/><stop offset="1" stop-color="#d8f4ff"/></linearGradient>
<linearGradient id="sea" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#1a9fd6"/><stop offset=".5" stop-color="#22c1d6"/><stop offset="1" stop-color="#5fe0d8"/></linearGradient>
<linearGradient id="sand" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#f7dca0"/><stop offset="1" stop-color="#eebd6e"/></linearGradient>
<linearGradient id="cloud" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff"/><stop offset="1" stop-color="#d6eefb"/></linearGradient>
<linearGradient id="hill" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#4caf50"/><stop offset="1" stop-color="#2e7d32"/></linearGradient>
<radialGradient id="sunG"><stop offset="0" stop-color="#fff7c2"/><stop offset=".35" stop-color="#ffe066"/><stop offset=".55" stop-color="#ffcf3a" stop-opacity=".55"/><stop offset="1" stop-color="#ffcf3a" stop-opacity="0"/></radialGradient>
<filter id="soft"><feGaussianBlur stdDeviation=".6"/></filter>
<filter id="sh" x="-20%" y="-20%" width="140%" height="140%"><feDropShadow dx="0" dy="1.2" stdDeviation="1.2" flood-color="#000" flood-opacity=".35"/></filter></defs>
<g clip-path="url(#cc)">
<rect width="200" height="200" fill="url(#sky)"/>
<circle cx="150" cy="34" r="34" fill="url(#sunG)"/>
<circle cx="150" cy="34" r="12" fill="#ffe873"/>
<g fill="url(#cloud)" filter="url(#soft)">
<path d="M18,58 a9,9 0 0 1 14,-8 a12,12 0 0 1 22,2 a8,8 0 0 1 6,14 h-40 a6,6 0 0 1 -2,-8z"/>
<path d="M122,72 a7,7 0 0 1 11,-6 a10,10 0 0 1 18,2 a6,6 0 0 1 4,11 h-31 a5,5 0 0 1 -2,-7z"/>
<path d="M150,16 a5,5 0 0 1 8,-4 a7,7 0 0 1 13,1 a4,4 0 0 1 3,8 h-22 a4,4 0 0 1 -2,-5z" opacity=".9"/>
</g>
<g fill="none" stroke="#2a5f80" stroke-width="1.3" stroke-linecap="round" opacity=".8"><path d="M96,46 q3,-3 6,0 q3,-3 6,0"/><path d="M110,54 q2,-2 4,0 q2,-2 4,0"/></g>
<path d="M-5,118 q20,-12 42,-4 q12,3 22,4z" fill="url(#hill)"/>
<path d="M30,112 q2,-10 -2,-18" stroke="#7a4a1e" stroke-width="1.6" fill="none"/>
<g fill="#2e7d32"><path d="M28,94 q-8,-3 -13,3 q7,-3 13,-3z"/><path d="M28,94 q8,-4 13,2 q-7,-2 -13,-2z"/><path d="M28,94 q-3,-7 2,-10 q-2,5 -2,10z"/></g>
<rect x="0" y="116" width="200" height="40" fill="url(#sea)"/>
<rect x="0" y="116" width="200" height="1.5" fill="#fff" opacity=".6"/>
<g stroke="#fff" stroke-linecap="round" fill="none" opacity=".55">
<path d="M20,124 q6,-2 12,0" stroke-width="1.2"/><path d="M70,128 q8,-2 16,0" stroke-width="1.2"/><path d="M120,123 q6,-2 12,0" stroke-width="1"/><path d="M160,130 q8,-2 16,0" stroke-width="1.2"/><path d="M40,136 q8,-2 16,0" stroke-width="1.3"/><path d="M100,139 q10,-3 20,0" stroke-width="1.4"/>
</g>
<path d="M0,152 q10,-6 20,-2 t22,0 t22,-1 t22,2 t22,-2 t22,1 t22,0 t22,-1 t22,1 V200 H0z" fill="#c9eef0" opacity=".9"/>
<path d="M0,156 q12,-6 24,-2 t24,0 t24,-1 t24,2 t24,-2 t24,1 t24,0 t24,0 V200 H0z" fill="url(#sand)"/>
<path d="M0,152 q10,-6 20,-2 t22,0 t22,-1 t22,2 t22,-2 t22,1 t22,0 t22,-1 t22,1" fill="none" stroke="#fff" stroke-width="2.6" stroke-linecap="round"/>
<g fill="#d9a55a" opacity=".55"><circle cx="20" cy="172" r=".9"/><circle cx="64" cy="186" r=".8"/><circle cx="90" cy="168" r=".7"/><circle cx="118" cy="190" r=".9"/><circle cx="170" cy="176" r=".8"/><circle cx="104" cy="178" r=".6"/><circle cx="76" cy="174" r=".7"/></g>
<g transform="translate(176,186) rotate(15)"><path d="M0,-7 L2,-2 7,-2 3,1 5,6 0,3 -5,6 -3,1 -7,-2 -2,-2z" fill="#ff8a65" stroke="#e5603d" stroke-width=".6" stroke-linejoin="round"/></g>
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
