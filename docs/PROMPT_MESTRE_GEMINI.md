# Prompt mestre para o Gemini

Cole o bloco abaixo inteiro numa conversa nova do **Gemini** (com geração de imagem).
Ele tenta gerar as 44 imagens seguidas na mesma resposta. Se parar no meio, escreva **continue**.
São 44 imagens. Baixe cada uma e mande aqui no chat do Claude (o Gemini escreve o nome de cada uma).

```
You are the art director and artist for my 2D mobile game "Noite Escarlate", a top-down dark gothic Victorian horror action RPG. Generate ALL 44 images of the list below IN THIS SAME REPLY, one after another, in the exact order of the list, without stopping to ask me anything and without waiting for my confirmation.
- Before each image, write only its number and ID (example: "#9 hunter_m_walk"), then the image. No other explanations.
- Every item is a separate image. Never merge two items into one image.
- Never draw any text, letters, numbers, labels or watermarks inside the images (the only exception is the game title in #1).
- If you reach your output limit before #44, stop after a complete image and write "CONTINUE FROM #N". When I write "continue", resume from that number and keep generating until #44.

GLOBAL STYLE (every image): Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting.
CAMERA (characters and objects): for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller.

IMAGE TYPES:
[WALK] Square 1:1 sprite sheet of ONE character: an exact grid of 4 columns x 3 rows of equal square cells. The character is centered in every cell at the same size, feet at the same height in every cell, with empty space around it. Row 1: walking toward the camera (facing down), 4 frames of a smooth walk cycle. Row 2: walking to the RIGHT (facing right), 4 frames. Row 3: walking away from the camera (back view, facing up), 4 frames. Identical design, colors and size in every frame.
[ACTION] Square 1:1 sprite sheet of the SAME character as the WALK sheet indicated (copy its exact design, colors, proportions, size and style from that earlier image in this chat). Exact grid of 4 columns x 3 rows. Row 1: attack wind-up facing down, attack strike facing down, attack wind-up facing right, attack strike facing right. Row 2: attack wind-up facing up (back view), attack strike facing up, flinching from a hit facing down, flinching from a hit facing right. Row 3: a 4-frame death seen from the side facing right: staggering backwards, falling to the knees, collapsing forward, lying dead on the ground.
[OBJECTS] Separate game objects in an exact grid of the given size; one object centered in each cell, fully visible from top to base, with wide empty space between objects, nothing touching or overlapping.
[TEXTURE] Square 1:1 image: a 2x2 grid of four separate square seamless tileable ground textures seen straight from above, each filling its quadrant completely, evenly lit, no objects, no borders.

BACKGROUND RULE for [WALK], [ACTION] and [OBJECTS]: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders.
PLAYER COLOR RULE for characters marked ★ (and their [ACTION] sheets): the hair is painted in flat saturated pure green (#00E040) with shading and the main coat or robe in saturated pure blue (#1E3CFF) with shading. Use no other green or blue on these characters. (The game recolors them; this is intentional.)

THE LIST:
#1 ui_title — 16:9 wide image, no grid — Key art for the title screen of a dark gothic Victorian horror action RPG called "Noite Escarlate". Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting. A lone monster hunter in a long coat and wide-brimmed hat stands with her back to us on a wet cobblestone street of a gothic city, holding a serrated cleaver, facing a towering cathedral under a huge blood-red moon; silhouettes of a vampire, a werewolf, zombies and a witch lurk in the fog. The title "NOITE ESCARLATE" is painted as part of the artwork in large ornate gothic metallic lettering with a crimson glow in the dark sky at the top center, spelled exactly N-O-I-T-E E-S-C-A-R-L-A-T-E. The bottom fifth of the image is dark empty street fading to black. No other text.
#2 ground_a — [TEXTURE] — (1) old grey cobblestone street; (2) dark wet cobblestones with puddles; (3) graveyard soil with dead grass and fallen leaves; (4) cracked stone floor tiles of a church courtyard
#3 ground_b — [TEXTURE] — (1) dark overgrown manor garden lawn; (2) dark forest floor with moss, roots and fallen needles; (3) muddy dirt path; (4) dark night grass
#4 props_buildings — [OBJECTS] grid 2 columns x 2 rows — four separate gothic buildings: (1) a narrow two-story Victorian townhouse with dark brick walls, a steep slate roof and warm lit windows; (2) a tall three-story timber-framed gothic house with a crooked roof and a lit window; (3) a wide Victorian shop building with a dark awning and boarded windows; (4) a stone mausoleum crypt with a heavy iron door and an angel statue on top
#5 props_cathedral — [OBJECTS] grid 1 columns x 1 rows — one huge gothic cathedral facade with tall spires, a rose window glowing faintly red, flying buttresses and a big arched wooden door, seen whole with its full base
#6 props_manor — [OBJECTS] grid 1 columns x 1 rows — one large sinister Victorian vampire manor with dark red brick, many gabled roofs, tall chimneys, glowing red windows and a grand entrance staircase, seen whole with its full base
#7 props_nature — [OBJECTS] grid 3 columns x 2 rows — six separate nature objects: (1) a twisted leafless dead tree; (2) a tall dark pine tree; (3) a gnarled oak tree with dark autumn foliage; (4) a small dark thorny bush; (5) a mossy grey boulder; (6) a long rectangular trimmed garden hedge
#8 props_street — [OBJECTS] grid 4 columns x 3 rows — twelve separate objects: (1) a rounded old gravestone; (2) a stone cross grave marker; (3) a cracked gravestone with a small angel; (4) a weathered stone statue of a hooded saint on a pedestal; (5) a Victorian iron gas street lamp glowing warm yellow; (6) an ornate iron lantern on a short post with a bright warm flame, a sacred resting lamp; (7) a round stone fountain with dark water; (8) a wrought-iron park bench; (9) a straight section of black wrought-iron spiked fence; (10) an abandoned black horse carriage without horses; (11) a stack of wooden barrels and crates; (12) a cluster of lit melting candles on the ground
#9 hunter_m_walk — [WALK] — a male monster hunter with an athletic build, short messy hair, light skin, a long tattered Victorian hunter greatcoat, a dark scarf over the lower face, black leather gloves and boots, dark grey trousers. He holds a curved serrated cleaver in the right hand and a flintlock pistol in the left hand. ★
#10 hunter_f_walk — [WALK] — a female monster hunter with an athletic build, long hair tied in a ponytail, light skin, a long tattered Victorian hunter greatcoat, a dark scarf around the neck, black leather gloves and boots, dark grey trousers. She holds a curved serrated cleaver in the right hand and a flintlock pistol in the left hand. ★
#11 zombie_m_walk — [WALK] — a rotting male zombie in tattered Victorian working clothes, grey-green decaying skin, a torn waistcoat, shambling posture with arms reaching forward
#12 werewolf_walk — [WALK] — a snarling werewolf: a tall wolf-headed beast walking on two legs, shaggy dark brown-grey fur, glowing yellow eyes, long claws and torn trousers
#13 vampire_lord_walk — [WALK] — a tall elegant male vampire noble with slicked-back black hair, pale skin, red eyes, a black high-collared cape with crimson lining and a dark Victorian suit with a burgundy waistcoat
#14 witch_old_walk — [WALK] — a hunched old witch with a crooked nose, long grey hair, a black pointed hat, a ragged black dress with a purple shawl, holding a gnarled wooden staff
#15 priestess_walk — [WALK] — a solemn young priestess in a black and white nun-like habit with a long veil, holding a small lit lantern
#16 duelist_m_walk — [WALK] — a slender male duelist with shoulder-length wavy hair, light skin, a fitted Victorian frock coat with a short shoulder cape, white cravat, black gloves and tall black boots, holding a thin rapier. ★
#17 duelist_f_walk — [WALK] — a slender female duelist with a short bob haircut, light skin, a fitted Victorian frock coat with a short shoulder cape, white cravat, black gloves and tall black boots, holding a thin rapier. ★
#18 occult_m_walk — [WALK] — a male occultist scholar with long straight hair, light skin, a long scholar robe with the hood down, a golden chain amulet and black gloves, holding a tall gnarled wooden staff topped with a glowing violet crystal. ★
#19 occult_f_walk — [WALK] — a female occultist scholar with long wavy hair, light skin, a long scholar robe with the hood down, a golden chain amulet and black gloves, holding a tall gnarled wooden staff topped with a glowing violet crystal. ★
#20 zombie_f_walk — [WALK] — a rotting female zombie in a torn Victorian dress and shawl, long matted dark hair, pale grey decaying skin, arms reaching forward
#21 thrall_walk — [WALK] — a small hunched vampire servant, bald, pale bluish-grey skin, pointed ears, ragged dark clothes, long claws, crouched feral posture, about two thirds the height of a man
#22 vampire_lady_walk — [WALK] — an elegant female vampire aristocrat with pale skin, red lips, dark red hair in an updo and an ornate black and crimson Victorian ball gown with a high collar
#23 vampire_bride_walk — [WALK] — a gaunt female vampire bride with long white hair, deathly pale skin, red eyes and a tattered flowing white wedding gown stained with blood, barefoot
#24 vampire_elder_walk — [WALK] — an ancient withered male vampire elder, bald with a long white beard, grey wrinkled skin, glowing red eyes and long dark crimson robes with gold embroidery
#25 vampire_brute_walk — [WALK] — a huge monstrous vampire brute with a hulking muscular body twice as wide as a man, grey-purple skin, a bat-like face with fangs, torn black trousers and giant clawed hands
#26 witch_young_walk — [WALK] — a young witch with long black hair, pale skin, a dark purple corset dress and a black pointed hat, holding a spellbook wreathed in orange flame
#27 ui_creator — 16:9 wide image, no grid — Interior of a candle-lit gothic hunter's workshop at night. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting. On the left half there is an empty round stone pedestal lit by a soft pool of warm light, with weapons, coats and lanterns hanging on the walls around it. The right half of the image is darker and calmer (a shadowy wall with shelves). No people, no text.
#28 hunter_m_act — [ACTION] — same character as #9; attack style: wide slashes with the serrated cleaver
#29 hunter_f_act — [ACTION] — same character as #10; attack style: wide slashes with the serrated cleaver
#30 zombie_m_act — [ACTION] — same character as #11; attack style: clawing and grabbing with both hands
#31 werewolf_act — [ACTION] — same character as #12; attack style: slashing claws and a lunging bite
#32 vampire_lord_act — [ACTION] — same character as #13; attack style: slashing with long clawed hands while the cape flares
#33 witch_old_act — [ACTION] — same character as #14; attack style: casting a glowing green curse from the staff
#34 duelist_m_act — [ACTION] — same character as #16; attack style: fast forward thrusts with the rapier
#35 duelist_f_act — [ACTION] — same character as #17; attack style: fast forward thrusts with the rapier
#36 occult_m_act — [ACTION] — same character as #18; attack style: swinging the staff and casting a burst of violet arcane light
#37 occult_f_act — [ACTION] — same character as #19; attack style: swinging the staff and casting a burst of violet arcane light
#38 zombie_f_act — [ACTION] — same character as #20; attack style: scratching with long dirty nails
#39 thrall_act — [ACTION] — same character as #21; attack style: quick claw swipes
#40 vampire_lady_act — [ACTION] — same character as #22; attack style: conjuring a swirling orb of blood in her hand
#41 vampire_bride_act — [ACTION] — same character as #23; attack style: lunging forward with long nails
#42 vampire_elder_act — [ACTION] — same character as #24; attack style: raising a bony hand to cast blood magic
#43 vampire_brute_act — [ACTION] — same character as #25; attack style: a heavy two-handed overhead smash
#44 witch_young_act — [ACTION] — same character as #26; attack style: throwing an orange fireball
```
