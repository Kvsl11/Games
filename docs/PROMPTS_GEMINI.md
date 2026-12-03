# Prompts para gerar a arte no Gemini (Nano Banana)

Como usar:
1. Abra o app do **Gemini**, escolha gerar imagem e cole o prompt (em inglês, funciona melhor).
2. Se o item pedir para **anexar** uma imagem, anexe a imagem indicada que você gerou antes (isso mantém o mesmo personagem).
3. Mande as imagens geradas no chat do Claude **dizendo o nome do item** (ex.: "hunter_m_walk"). Pode mandar várias de uma vez.
4. O fundo magenta e as cores verde/azul no cabelo e no casaco são de propósito: o jogo recorta o fundo e troca essas cores pela sua escolha na criação de personagem.

Dica: se a imagem vier com o personagem cortado, grudado em outro quadro ou com texto, gere de novo.

## Fase 1 — o essencial (o jogo já fica bonito com isto)

### 1. `ui_title`  ·  formato paisagem 16:9

```
Key art for the title screen of a dark gothic Victorian horror action RPG called "Noite Escarlate". Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting. A lone monster hunter in a long coat and wide-brimmed hat stands with her back to us on a wet cobblestone street of a gothic city, holding a serrated cleaver, facing a towering cathedral under a huge blood-red moon; silhouettes of a vampire, a werewolf, zombies and a witch lurk in the fog. The title "NOITE ESCARLATE" is painted as part of the artwork in large ornate gothic metallic lettering with a crimson glow in the dark sky at the top center, spelled exactly N-O-I-T-E E-S-C-A-R-L-A-T-E. The bottom fifth of the image is dark empty street fading to black. No other text.
```

### 2. `ground_a`  ·  formato quadrado (1:1)

```
A 2x2 grid of four separate square seamless tileable ground textures seen straight from above, for a top-down game. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting. Each quadrant is one texture filling its square completely, evenly lit, no objects, no borders, no text. Textures: (1) old grey cobblestone street; (2) dark wet cobblestones with puddles; (3) graveyard soil with dead grass and fallen leaves; (4) cracked stone floor tiles of a church courtyard.
```

### 3. `ground_b`  ·  formato quadrado (1:1)

```
A 2x2 grid of four separate square seamless tileable ground textures seen straight from above, for a top-down game. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting. Each quadrant is one texture filling its square completely, evenly lit, no objects, no borders, no text. Textures: (1) dark overgrown manor garden lawn; (2) dark forest floor with moss, roots and fallen needles; (3) muddy dirt path; (4) dark night grass.
```

### 4. `props_buildings`  ·  formato quadrado (1:1)

```
Separate 2D game objects for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting. Layout: an exact grid of 2 columns and 2 rows; one object centered in each cell, fully visible from top to its base, with wide empty space between objects, nothing touching or overlapping. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels. The objects: four separate gothic buildings: (1) a narrow two-story Victorian townhouse with dark brick walls, a steep slate roof and warm lit windows; (2) a tall three-story timber-framed gothic house with a crooked roof and a lit window; (3) a wide Victorian shop building with a dark awning and boarded windows; (4) a stone mausoleum crypt with a heavy iron door and an angel statue on top.
```

### 5. `props_cathedral`  ·  formato quadrado (1:1)

```
Separate 2D game objects for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting. Layout: an exact grid of 1 columns and 1 rows; one object centered in each cell, fully visible from top to its base, with wide empty space between objects, nothing touching or overlapping. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels. The objects: one huge gothic cathedral facade with tall spires, a rose window glowing faintly red, flying buttresses and a big arched wooden door, seen whole with its full base.
```

### 6. `props_manor`  ·  formato quadrado (1:1)

```
Separate 2D game objects for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting. Layout: an exact grid of 1 columns and 1 rows; one object centered in each cell, fully visible from top to its base, with wide empty space between objects, nothing touching or overlapping. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels. The objects: one large sinister Victorian vampire manor with dark red brick, many gabled roofs, tall chimneys, glowing red windows and a grand entrance staircase, seen whole with its full base.
```

### 7. `props_nature`  ·  formato paisagem 4:3

```
Separate 2D game objects for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting. Layout: an exact grid of 3 columns and 2 rows; one object centered in each cell, fully visible from top to its base, with wide empty space between objects, nothing touching or overlapping. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels. The objects: six separate nature objects: (1) a twisted leafless dead tree; (2) a tall dark pine tree; (3) a gnarled oak tree with dark autumn foliage; (4) a small dark thorny bush; (5) a mossy grey boulder; (6) a long rectangular trimmed garden hedge.
```

### 8. `props_street`  ·  formato paisagem 4:3

```
Separate 2D game objects for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting. Layout: an exact grid of 4 columns and 3 rows; one object centered in each cell, fully visible from top to its base, with wide empty space between objects, nothing touching or overlapping. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels. The objects: twelve separate objects: (1) a rounded old gravestone; (2) a stone cross grave marker; (3) a cracked gravestone with a small angel; (4) a weathered stone statue of a hooded saint on a pedestal; (5) a Victorian iron gas street lamp glowing warm yellow; (6) an ornate iron lantern on a short post with a bright warm flame, a sacred resting lamp; (7) a round stone fountain with dark water; (8) a wrought-iron park bench; (9) a straight section of black wrought-iron spiked fence; (10) an abandoned black horse carriage without horses; (11) a stack of wooden barrels and crates; (12) a cluster of lit melting candles on the ground.
```

### 9. `hunter_m_walk`  ·  formato quadrado (1:1)

```
2D game sprite sheet of ONE character for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting.
Layout: an exact grid of 4 columns and 3 rows of equal square cells. The character is centered in every cell at the same size, feet at the same height in every cell, with empty space around it. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels.
Row 1: walking toward the camera (facing down), 4 frames of a smooth walk cycle.
Row 2: walking to the RIGHT (facing right), 4 frames of a smooth walk cycle.
Row 3: walking away from the camera (back view, facing up), 4 frames of a smooth walk cycle.
Character (identical design, colors and size in every frame): a male monster hunter with an athletic build, short messy hair, light skin, a long tattered Victorian hunter greatcoat, a dark scarf over the lower face, black leather gloves and boots, dark grey trousers. He holds a curved serrated cleaver in the right hand and a flintlock pistol in the left hand. IMPORTANT color rule for this character: the hair is painted in flat saturated pure green (#00E040) with shading, and the main coat/robe is painted in saturated pure blue (#1E3CFF) with shading. Do not use green or blue anywhere else.
```

### 10. `hunter_f_walk`  ·  formato quadrado (1:1)

```
2D game sprite sheet of ONE character for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting.
Layout: an exact grid of 4 columns and 3 rows of equal square cells. The character is centered in every cell at the same size, feet at the same height in every cell, with empty space around it. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels.
Row 1: walking toward the camera (facing down), 4 frames of a smooth walk cycle.
Row 2: walking to the RIGHT (facing right), 4 frames of a smooth walk cycle.
Row 3: walking away from the camera (back view, facing up), 4 frames of a smooth walk cycle.
Character (identical design, colors and size in every frame): a female monster hunter with an athletic build, long hair tied in a ponytail, light skin, a long tattered Victorian hunter greatcoat, a dark scarf around the neck, black leather gloves and boots, dark grey trousers. She holds a curved serrated cleaver in the right hand and a flintlock pistol in the left hand. IMPORTANT color rule for this character: the hair is painted in flat saturated pure green (#00E040) with shading, and the main coat/robe is painted in saturated pure blue (#1E3CFF) with shading. Do not use green or blue anywhere else.
```

### 11. `zombie_m_walk`  ·  formato quadrado (1:1)

```
2D game sprite sheet of ONE character for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting.
Layout: an exact grid of 4 columns and 3 rows of equal square cells. The character is centered in every cell at the same size, feet at the same height in every cell, with empty space around it. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels.
Row 1: walking toward the camera (facing down), 4 frames of a smooth walk cycle.
Row 2: walking to the RIGHT (facing right), 4 frames of a smooth walk cycle.
Row 3: walking away from the camera (back view, facing up), 4 frames of a smooth walk cycle.
Character (identical design, colors and size in every frame): a rotting male zombie in tattered Victorian working clothes, grey-green decaying skin, a torn waistcoat, shambling posture with arms reaching forward
```

### 12. `werewolf_walk`  ·  formato quadrado (1:1)

```
2D game sprite sheet of ONE character for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting.
Layout: an exact grid of 4 columns and 3 rows of equal square cells. The character is centered in every cell at the same size, feet at the same height in every cell, with empty space around it. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels.
Row 1: walking toward the camera (facing down), 4 frames of a smooth walk cycle.
Row 2: walking to the RIGHT (facing right), 4 frames of a smooth walk cycle.
Row 3: walking away from the camera (back view, facing up), 4 frames of a smooth walk cycle.
Character (identical design, colors and size in every frame): a snarling werewolf: a tall wolf-headed beast walking on two legs, shaggy dark brown-grey fur, glowing yellow eyes, long claws and torn trousers
```

### 13. `vampire_lord_walk`  ·  formato quadrado (1:1)

```
2D game sprite sheet of ONE character for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting.
Layout: an exact grid of 4 columns and 3 rows of equal square cells. The character is centered in every cell at the same size, feet at the same height in every cell, with empty space around it. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels.
Row 1: walking toward the camera (facing down), 4 frames of a smooth walk cycle.
Row 2: walking to the RIGHT (facing right), 4 frames of a smooth walk cycle.
Row 3: walking away from the camera (back view, facing up), 4 frames of a smooth walk cycle.
Character (identical design, colors and size in every frame): a tall elegant male vampire noble with slicked-back black hair, pale skin, red eyes, a black high-collared cape with crimson lining and a dark Victorian suit with a burgundy waistcoat
```

### 14. `witch_old_walk`  ·  formato quadrado (1:1)

```
2D game sprite sheet of ONE character for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting.
Layout: an exact grid of 4 columns and 3 rows of equal square cells. The character is centered in every cell at the same size, feet at the same height in every cell, with empty space around it. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels.
Row 1: walking toward the camera (facing down), 4 frames of a smooth walk cycle.
Row 2: walking to the RIGHT (facing right), 4 frames of a smooth walk cycle.
Row 3: walking away from the camera (back view, facing up), 4 frames of a smooth walk cycle.
Character (identical design, colors and size in every frame): a hunched old witch with a crooked nose, long grey hair, a black pointed hat, a ragged black dress with a purple shawl, holding a gnarled wooden staff
```

### 15. `priestess_walk`  ·  formato quadrado (1:1)

```
2D game sprite sheet of ONE character for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting.
Layout: an exact grid of 4 columns and 3 rows of equal square cells. The character is centered in every cell at the same size, feet at the same height in every cell, with empty space around it. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels.
Row 1: walking toward the camera (facing down), 4 frames of a smooth walk cycle.
Row 2: walking to the RIGHT (facing right), 4 frames of a smooth walk cycle.
Row 3: walking away from the camera (back view, facing up), 4 frames of a smooth walk cycle.
Character (identical design, colors and size in every frame): a solemn young priestess in a black and white nun-like habit with a long veil, holding a small lit lantern
```

## Fase 2 — as outras classes, monstros e a tela de criação

### 16. `duelist_m_walk`  ·  formato quadrado (1:1)

```
2D game sprite sheet of ONE character for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting.
Layout: an exact grid of 4 columns and 3 rows of equal square cells. The character is centered in every cell at the same size, feet at the same height in every cell, with empty space around it. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels.
Row 1: walking toward the camera (facing down), 4 frames of a smooth walk cycle.
Row 2: walking to the RIGHT (facing right), 4 frames of a smooth walk cycle.
Row 3: walking away from the camera (back view, facing up), 4 frames of a smooth walk cycle.
Character (identical design, colors and size in every frame): a slender male duelist with shoulder-length wavy hair, light skin, a fitted Victorian frock coat with a short shoulder cape, white cravat, black gloves and tall black boots, holding a thin rapier. IMPORTANT color rule for this character: the hair is painted in flat saturated pure green (#00E040) with shading, and the main coat/robe is painted in saturated pure blue (#1E3CFF) with shading. Do not use green or blue anywhere else.
```

### 17. `duelist_f_walk`  ·  formato quadrado (1:1)

```
2D game sprite sheet of ONE character for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting.
Layout: an exact grid of 4 columns and 3 rows of equal square cells. The character is centered in every cell at the same size, feet at the same height in every cell, with empty space around it. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels.
Row 1: walking toward the camera (facing down), 4 frames of a smooth walk cycle.
Row 2: walking to the RIGHT (facing right), 4 frames of a smooth walk cycle.
Row 3: walking away from the camera (back view, facing up), 4 frames of a smooth walk cycle.
Character (identical design, colors and size in every frame): a slender female duelist with a short bob haircut, light skin, a fitted Victorian frock coat with a short shoulder cape, white cravat, black gloves and tall black boots, holding a thin rapier. IMPORTANT color rule for this character: the hair is painted in flat saturated pure green (#00E040) with shading, and the main coat/robe is painted in saturated pure blue (#1E3CFF) with shading. Do not use green or blue anywhere else.
```

### 18. `occult_m_walk`  ·  formato quadrado (1:1)

```
2D game sprite sheet of ONE character for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting.
Layout: an exact grid of 4 columns and 3 rows of equal square cells. The character is centered in every cell at the same size, feet at the same height in every cell, with empty space around it. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels.
Row 1: walking toward the camera (facing down), 4 frames of a smooth walk cycle.
Row 2: walking to the RIGHT (facing right), 4 frames of a smooth walk cycle.
Row 3: walking away from the camera (back view, facing up), 4 frames of a smooth walk cycle.
Character (identical design, colors and size in every frame): a male occultist scholar with long straight hair, light skin, a long scholar robe with the hood down, a golden chain amulet and black gloves, holding a tall gnarled wooden staff topped with a glowing violet crystal. IMPORTANT color rule for this character: the hair is painted in flat saturated pure green (#00E040) with shading, and the main coat/robe is painted in saturated pure blue (#1E3CFF) with shading. Do not use green or blue anywhere else.
```

### 19. `occult_f_walk`  ·  formato quadrado (1:1)

```
2D game sprite sheet of ONE character for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting.
Layout: an exact grid of 4 columns and 3 rows of equal square cells. The character is centered in every cell at the same size, feet at the same height in every cell, with empty space around it. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels.
Row 1: walking toward the camera (facing down), 4 frames of a smooth walk cycle.
Row 2: walking to the RIGHT (facing right), 4 frames of a smooth walk cycle.
Row 3: walking away from the camera (back view, facing up), 4 frames of a smooth walk cycle.
Character (identical design, colors and size in every frame): a female occultist scholar with long wavy hair, light skin, a long scholar robe with the hood down, a golden chain amulet and black gloves, holding a tall gnarled wooden staff topped with a glowing violet crystal. IMPORTANT color rule for this character: the hair is painted in flat saturated pure green (#00E040) with shading, and the main coat/robe is painted in saturated pure blue (#1E3CFF) with shading. Do not use green or blue anywhere else.
```

### 20. `zombie_f_walk`  ·  formato quadrado (1:1)

```
2D game sprite sheet of ONE character for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting.
Layout: an exact grid of 4 columns and 3 rows of equal square cells. The character is centered in every cell at the same size, feet at the same height in every cell, with empty space around it. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels.
Row 1: walking toward the camera (facing down), 4 frames of a smooth walk cycle.
Row 2: walking to the RIGHT (facing right), 4 frames of a smooth walk cycle.
Row 3: walking away from the camera (back view, facing up), 4 frames of a smooth walk cycle.
Character (identical design, colors and size in every frame): a rotting female zombie in a torn Victorian dress and shawl, long matted dark hair, pale grey decaying skin, arms reaching forward
```

### 21. `thrall_walk`  ·  formato quadrado (1:1)

```
2D game sprite sheet of ONE character for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting.
Layout: an exact grid of 4 columns and 3 rows of equal square cells. The character is centered in every cell at the same size, feet at the same height in every cell, with empty space around it. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels.
Row 1: walking toward the camera (facing down), 4 frames of a smooth walk cycle.
Row 2: walking to the RIGHT (facing right), 4 frames of a smooth walk cycle.
Row 3: walking away from the camera (back view, facing up), 4 frames of a smooth walk cycle.
Character (identical design, colors and size in every frame): a small hunched vampire servant, bald, pale bluish-grey skin, pointed ears, ragged dark clothes, long claws, crouched feral posture, about two thirds the height of a man
```

### 22. `vampire_lady_walk`  ·  formato quadrado (1:1)

```
2D game sprite sheet of ONE character for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting.
Layout: an exact grid of 4 columns and 3 rows of equal square cells. The character is centered in every cell at the same size, feet at the same height in every cell, with empty space around it. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels.
Row 1: walking toward the camera (facing down), 4 frames of a smooth walk cycle.
Row 2: walking to the RIGHT (facing right), 4 frames of a smooth walk cycle.
Row 3: walking away from the camera (back view, facing up), 4 frames of a smooth walk cycle.
Character (identical design, colors and size in every frame): an elegant female vampire aristocrat with pale skin, red lips, dark red hair in an updo and an ornate black and crimson Victorian ball gown with a high collar
```

### 23. `vampire_bride_walk`  ·  formato quadrado (1:1)

```
2D game sprite sheet of ONE character for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting.
Layout: an exact grid of 4 columns and 3 rows of equal square cells. The character is centered in every cell at the same size, feet at the same height in every cell, with empty space around it. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels.
Row 1: walking toward the camera (facing down), 4 frames of a smooth walk cycle.
Row 2: walking to the RIGHT (facing right), 4 frames of a smooth walk cycle.
Row 3: walking away from the camera (back view, facing up), 4 frames of a smooth walk cycle.
Character (identical design, colors and size in every frame): a gaunt female vampire bride with long white hair, deathly pale skin, red eyes and a tattered flowing white wedding gown stained with blood, barefoot
```

### 24. `vampire_elder_walk`  ·  formato quadrado (1:1)

```
2D game sprite sheet of ONE character for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting.
Layout: an exact grid of 4 columns and 3 rows of equal square cells. The character is centered in every cell at the same size, feet at the same height in every cell, with empty space around it. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels.
Row 1: walking toward the camera (facing down), 4 frames of a smooth walk cycle.
Row 2: walking to the RIGHT (facing right), 4 frames of a smooth walk cycle.
Row 3: walking away from the camera (back view, facing up), 4 frames of a smooth walk cycle.
Character (identical design, colors and size in every frame): an ancient withered male vampire elder, bald with a long white beard, grey wrinkled skin, glowing red eyes and long dark crimson robes with gold embroidery
```

### 25. `vampire_brute_walk`  ·  formato quadrado (1:1)

```
2D game sprite sheet of ONE character for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting.
Layout: an exact grid of 4 columns and 3 rows of equal square cells. The character is centered in every cell at the same size, feet at the same height in every cell, with empty space around it. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels.
Row 1: walking toward the camera (facing down), 4 frames of a smooth walk cycle.
Row 2: walking to the RIGHT (facing right), 4 frames of a smooth walk cycle.
Row 3: walking away from the camera (back view, facing up), 4 frames of a smooth walk cycle.
Character (identical design, colors and size in every frame): a huge monstrous vampire brute with a hulking muscular body twice as wide as a man, grey-purple skin, a bat-like face with fangs, torn black trousers and giant clawed hands
```

### 26. `witch_young_walk`  ·  formato quadrado (1:1)

```
2D game sprite sheet of ONE character for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting.
Layout: an exact grid of 4 columns and 3 rows of equal square cells. The character is centered in every cell at the same size, feet at the same height in every cell, with empty space around it. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels.
Row 1: walking toward the camera (facing down), 4 frames of a smooth walk cycle.
Row 2: walking to the RIGHT (facing right), 4 frames of a smooth walk cycle.
Row 3: walking away from the camera (back view, facing up), 4 frames of a smooth walk cycle.
Character (identical design, colors and size in every frame): a young witch with long black hair, pale skin, a dark purple corset dress and a black pointed hat, holding a spellbook wreathed in orange flame
```

### 27. `ui_creator`  ·  formato paisagem 16:9

```
Interior of a candle-lit gothic hunter's workshop at night. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting. On the left half there is an empty round stone pedestal lit by a soft pool of warm light, with weapons, coats and lanterns hanging on the walls around it. The right half of the image is darker and calmer (a shadowy wall with shelves). No people, no text.
```

## Fase 3 — animações de ataque, dano e morte (uma por personagem)

### 28. `hunter_m_act`  ·  formato quadrado (1:1)
**Anexe:** a imagem `hunter_m_walk` que você gerou.

```
Use the attached sprite sheet as the exact character reference: same design, colors, proportions, size and art style. Create a NEW sprite sheet of this same character for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting.
Layout: an exact grid of 4 columns and 3 rows of equal square cells, character centered in each cell at the same size as in the reference, feet at the same height. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels.
Row 1: cell 1 = attack wind-up facing down (toward the camera); cell 2 = attack strike facing down; cell 3 = attack wind-up facing right; cell 4 = attack strike facing right.
Row 2: cell 1 = attack wind-up facing up (back view); cell 2 = attack strike facing up; cell 3 = flinching from a hit while facing down; cell 4 = flinching from a hit while facing right.
Row 3: 4 frames of a death animation seen from the side, facing right: staggering backwards, falling to the knees, collapsing forward, lying dead on the ground.
Attack style: wide slashes with the serrated cleaver
```

### 29. `hunter_f_act`  ·  formato quadrado (1:1)
**Anexe:** a imagem `hunter_f_walk` que você gerou.

```
Use the attached sprite sheet as the exact character reference: same design, colors, proportions, size and art style. Create a NEW sprite sheet of this same character for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting.
Layout: an exact grid of 4 columns and 3 rows of equal square cells, character centered in each cell at the same size as in the reference, feet at the same height. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels.
Row 1: cell 1 = attack wind-up facing down (toward the camera); cell 2 = attack strike facing down; cell 3 = attack wind-up facing right; cell 4 = attack strike facing right.
Row 2: cell 1 = attack wind-up facing up (back view); cell 2 = attack strike facing up; cell 3 = flinching from a hit while facing down; cell 4 = flinching from a hit while facing right.
Row 3: 4 frames of a death animation seen from the side, facing right: staggering backwards, falling to the knees, collapsing forward, lying dead on the ground.
Attack style: wide slashes with the serrated cleaver
```

### 30. `duelist_m_act`  ·  formato quadrado (1:1)
**Anexe:** a imagem `duelist_m_walk` que você gerou.

```
Use the attached sprite sheet as the exact character reference: same design, colors, proportions, size and art style. Create a NEW sprite sheet of this same character for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting.
Layout: an exact grid of 4 columns and 3 rows of equal square cells, character centered in each cell at the same size as in the reference, feet at the same height. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels.
Row 1: cell 1 = attack wind-up facing down (toward the camera); cell 2 = attack strike facing down; cell 3 = attack wind-up facing right; cell 4 = attack strike facing right.
Row 2: cell 1 = attack wind-up facing up (back view); cell 2 = attack strike facing up; cell 3 = flinching from a hit while facing down; cell 4 = flinching from a hit while facing right.
Row 3: 4 frames of a death animation seen from the side, facing right: staggering backwards, falling to the knees, collapsing forward, lying dead on the ground.
Attack style: fast forward thrusts with the rapier
```

### 31. `duelist_f_act`  ·  formato quadrado (1:1)
**Anexe:** a imagem `duelist_f_walk` que você gerou.

```
Use the attached sprite sheet as the exact character reference: same design, colors, proportions, size and art style. Create a NEW sprite sheet of this same character for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting.
Layout: an exact grid of 4 columns and 3 rows of equal square cells, character centered in each cell at the same size as in the reference, feet at the same height. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels.
Row 1: cell 1 = attack wind-up facing down (toward the camera); cell 2 = attack strike facing down; cell 3 = attack wind-up facing right; cell 4 = attack strike facing right.
Row 2: cell 1 = attack wind-up facing up (back view); cell 2 = attack strike facing up; cell 3 = flinching from a hit while facing down; cell 4 = flinching from a hit while facing right.
Row 3: 4 frames of a death animation seen from the side, facing right: staggering backwards, falling to the knees, collapsing forward, lying dead on the ground.
Attack style: fast forward thrusts with the rapier
```

### 32. `occult_m_act`  ·  formato quadrado (1:1)
**Anexe:** a imagem `occult_m_walk` que você gerou.

```
Use the attached sprite sheet as the exact character reference: same design, colors, proportions, size and art style. Create a NEW sprite sheet of this same character for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting.
Layout: an exact grid of 4 columns and 3 rows of equal square cells, character centered in each cell at the same size as in the reference, feet at the same height. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels.
Row 1: cell 1 = attack wind-up facing down (toward the camera); cell 2 = attack strike facing down; cell 3 = attack wind-up facing right; cell 4 = attack strike facing right.
Row 2: cell 1 = attack wind-up facing up (back view); cell 2 = attack strike facing up; cell 3 = flinching from a hit while facing down; cell 4 = flinching from a hit while facing right.
Row 3: 4 frames of a death animation seen from the side, facing right: staggering backwards, falling to the knees, collapsing forward, lying dead on the ground.
Attack style: swinging the staff and casting a burst of violet arcane light
```

### 33. `occult_f_act`  ·  formato quadrado (1:1)
**Anexe:** a imagem `occult_f_walk` que você gerou.

```
Use the attached sprite sheet as the exact character reference: same design, colors, proportions, size and art style. Create a NEW sprite sheet of this same character for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting.
Layout: an exact grid of 4 columns and 3 rows of equal square cells, character centered in each cell at the same size as in the reference, feet at the same height. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels.
Row 1: cell 1 = attack wind-up facing down (toward the camera); cell 2 = attack strike facing down; cell 3 = attack wind-up facing right; cell 4 = attack strike facing right.
Row 2: cell 1 = attack wind-up facing up (back view); cell 2 = attack strike facing up; cell 3 = flinching from a hit while facing down; cell 4 = flinching from a hit while facing right.
Row 3: 4 frames of a death animation seen from the side, facing right: staggering backwards, falling to the knees, collapsing forward, lying dead on the ground.
Attack style: swinging the staff and casting a burst of violet arcane light
```

### 34. `zombie_m_act`  ·  formato quadrado (1:1)
**Anexe:** a imagem `zombie_m_walk` que você gerou.

```
Use the attached sprite sheet as the exact character reference: same design, colors, proportions, size and art style. Create a NEW sprite sheet of this same character for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting.
Layout: an exact grid of 4 columns and 3 rows of equal square cells, character centered in each cell at the same size as in the reference, feet at the same height. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels.
Row 1: cell 1 = attack wind-up facing down (toward the camera); cell 2 = attack strike facing down; cell 3 = attack wind-up facing right; cell 4 = attack strike facing right.
Row 2: cell 1 = attack wind-up facing up (back view); cell 2 = attack strike facing up; cell 3 = flinching from a hit while facing down; cell 4 = flinching from a hit while facing right.
Row 3: 4 frames of a death animation seen from the side, facing right: staggering backwards, falling to the knees, collapsing forward, lying dead on the ground.
Attack style: clawing and grabbing with both hands
```

### 35. `zombie_f_act`  ·  formato quadrado (1:1)
**Anexe:** a imagem `zombie_f_walk` que você gerou.

```
Use the attached sprite sheet as the exact character reference: same design, colors, proportions, size and art style. Create a NEW sprite sheet of this same character for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting.
Layout: an exact grid of 4 columns and 3 rows of equal square cells, character centered in each cell at the same size as in the reference, feet at the same height. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels.
Row 1: cell 1 = attack wind-up facing down (toward the camera); cell 2 = attack strike facing down; cell 3 = attack wind-up facing right; cell 4 = attack strike facing right.
Row 2: cell 1 = attack wind-up facing up (back view); cell 2 = attack strike facing up; cell 3 = flinching from a hit while facing down; cell 4 = flinching from a hit while facing right.
Row 3: 4 frames of a death animation seen from the side, facing right: staggering backwards, falling to the knees, collapsing forward, lying dead on the ground.
Attack style: scratching with long dirty nails
```

### 36. `thrall_act`  ·  formato quadrado (1:1)
**Anexe:** a imagem `thrall_walk` que você gerou.

```
Use the attached sprite sheet as the exact character reference: same design, colors, proportions, size and art style. Create a NEW sprite sheet of this same character for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting.
Layout: an exact grid of 4 columns and 3 rows of equal square cells, character centered in each cell at the same size as in the reference, feet at the same height. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels.
Row 1: cell 1 = attack wind-up facing down (toward the camera); cell 2 = attack strike facing down; cell 3 = attack wind-up facing right; cell 4 = attack strike facing right.
Row 2: cell 1 = attack wind-up facing up (back view); cell 2 = attack strike facing up; cell 3 = flinching from a hit while facing down; cell 4 = flinching from a hit while facing right.
Row 3: 4 frames of a death animation seen from the side, facing right: staggering backwards, falling to the knees, collapsing forward, lying dead on the ground.
Attack style: quick claw swipes
```

### 37. `vampire_lord_act`  ·  formato quadrado (1:1)
**Anexe:** a imagem `vampire_lord_walk` que você gerou.

```
Use the attached sprite sheet as the exact character reference: same design, colors, proportions, size and art style. Create a NEW sprite sheet of this same character for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting.
Layout: an exact grid of 4 columns and 3 rows of equal square cells, character centered in each cell at the same size as in the reference, feet at the same height. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels.
Row 1: cell 1 = attack wind-up facing down (toward the camera); cell 2 = attack strike facing down; cell 3 = attack wind-up facing right; cell 4 = attack strike facing right.
Row 2: cell 1 = attack wind-up facing up (back view); cell 2 = attack strike facing up; cell 3 = flinching from a hit while facing down; cell 4 = flinching from a hit while facing right.
Row 3: 4 frames of a death animation seen from the side, facing right: staggering backwards, falling to the knees, collapsing forward, lying dead on the ground.
Attack style: slashing with long clawed hands while the cape flares
```

### 38. `vampire_lady_act`  ·  formato quadrado (1:1)
**Anexe:** a imagem `vampire_lady_walk` que você gerou.

```
Use the attached sprite sheet as the exact character reference: same design, colors, proportions, size and art style. Create a NEW sprite sheet of this same character for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting.
Layout: an exact grid of 4 columns and 3 rows of equal square cells, character centered in each cell at the same size as in the reference, feet at the same height. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels.
Row 1: cell 1 = attack wind-up facing down (toward the camera); cell 2 = attack strike facing down; cell 3 = attack wind-up facing right; cell 4 = attack strike facing right.
Row 2: cell 1 = attack wind-up facing up (back view); cell 2 = attack strike facing up; cell 3 = flinching from a hit while facing down; cell 4 = flinching from a hit while facing right.
Row 3: 4 frames of a death animation seen from the side, facing right: staggering backwards, falling to the knees, collapsing forward, lying dead on the ground.
Attack style: conjuring a swirling orb of blood in her hand
```

### 39. `vampire_bride_act`  ·  formato quadrado (1:1)
**Anexe:** a imagem `vampire_bride_walk` que você gerou.

```
Use the attached sprite sheet as the exact character reference: same design, colors, proportions, size and art style. Create a NEW sprite sheet of this same character for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting.
Layout: an exact grid of 4 columns and 3 rows of equal square cells, character centered in each cell at the same size as in the reference, feet at the same height. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels.
Row 1: cell 1 = attack wind-up facing down (toward the camera); cell 2 = attack strike facing down; cell 3 = attack wind-up facing right; cell 4 = attack strike facing right.
Row 2: cell 1 = attack wind-up facing up (back view); cell 2 = attack strike facing up; cell 3 = flinching from a hit while facing down; cell 4 = flinching from a hit while facing right.
Row 3: 4 frames of a death animation seen from the side, facing right: staggering backwards, falling to the knees, collapsing forward, lying dead on the ground.
Attack style: lunging forward with long nails
```

### 40. `vampire_elder_act`  ·  formato quadrado (1:1)
**Anexe:** a imagem `vampire_elder_walk` que você gerou.

```
Use the attached sprite sheet as the exact character reference: same design, colors, proportions, size and art style. Create a NEW sprite sheet of this same character for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting.
Layout: an exact grid of 4 columns and 3 rows of equal square cells, character centered in each cell at the same size as in the reference, feet at the same height. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels.
Row 1: cell 1 = attack wind-up facing down (toward the camera); cell 2 = attack strike facing down; cell 3 = attack wind-up facing right; cell 4 = attack strike facing right.
Row 2: cell 1 = attack wind-up facing up (back view); cell 2 = attack strike facing up; cell 3 = flinching from a hit while facing down; cell 4 = flinching from a hit while facing right.
Row 3: 4 frames of a death animation seen from the side, facing right: staggering backwards, falling to the knees, collapsing forward, lying dead on the ground.
Attack style: raising a bony hand to cast blood magic
```

### 41. `vampire_brute_act`  ·  formato quadrado (1:1)
**Anexe:** a imagem `vampire_brute_walk` que você gerou.

```
Use the attached sprite sheet as the exact character reference: same design, colors, proportions, size and art style. Create a NEW sprite sheet of this same character for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting.
Layout: an exact grid of 4 columns and 3 rows of equal square cells, character centered in each cell at the same size as in the reference, feet at the same height. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels.
Row 1: cell 1 = attack wind-up facing down (toward the camera); cell 2 = attack strike facing down; cell 3 = attack wind-up facing right; cell 4 = attack strike facing right.
Row 2: cell 1 = attack wind-up facing up (back view); cell 2 = attack strike facing up; cell 3 = flinching from a hit while facing down; cell 4 = flinching from a hit while facing right.
Row 3: 4 frames of a death animation seen from the side, facing right: staggering backwards, falling to the knees, collapsing forward, lying dead on the ground.
Attack style: a heavy two-handed overhead smash
```

### 42. `werewolf_act`  ·  formato quadrado (1:1)
**Anexe:** a imagem `werewolf_walk` que você gerou.

```
Use the attached sprite sheet as the exact character reference: same design, colors, proportions, size and art style. Create a NEW sprite sheet of this same character for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting.
Layout: an exact grid of 4 columns and 3 rows of equal square cells, character centered in each cell at the same size as in the reference, feet at the same height. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels.
Row 1: cell 1 = attack wind-up facing down (toward the camera); cell 2 = attack strike facing down; cell 3 = attack wind-up facing right; cell 4 = attack strike facing right.
Row 2: cell 1 = attack wind-up facing up (back view); cell 2 = attack strike facing up; cell 3 = flinching from a hit while facing down; cell 4 = flinching from a hit while facing right.
Row 3: 4 frames of a death animation seen from the side, facing right: staggering backwards, falling to the knees, collapsing forward, lying dead on the ground.
Attack style: slashing claws and a lunging bite
```

### 43. `witch_old_act`  ·  formato quadrado (1:1)
**Anexe:** a imagem `witch_old_walk` que você gerou.

```
Use the attached sprite sheet as the exact character reference: same design, colors, proportions, size and art style. Create a NEW sprite sheet of this same character for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting.
Layout: an exact grid of 4 columns and 3 rows of equal square cells, character centered in each cell at the same size as in the reference, feet at the same height. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels.
Row 1: cell 1 = attack wind-up facing down (toward the camera); cell 2 = attack strike facing down; cell 3 = attack wind-up facing right; cell 4 = attack strike facing right.
Row 2: cell 1 = attack wind-up facing up (back view); cell 2 = attack strike facing up; cell 3 = flinching from a hit while facing down; cell 4 = flinching from a hit while facing right.
Row 3: 4 frames of a death animation seen from the side, facing right: staggering backwards, falling to the knees, collapsing forward, lying dead on the ground.
Attack style: casting a glowing green curse from the staff
```

### 44. `witch_young_act`  ·  formato quadrado (1:1)
**Anexe:** a imagem `witch_young_walk` que você gerou.

```
Use the attached sprite sheet as the exact character reference: same design, colors, proportions, size and art style. Create a NEW sprite sheet of this same character for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, like a dark isometric action RPG), NOT a side-scroller. Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark outlines, muted desaturated palette with deep crimson accents and moody lighting.
Layout: an exact grid of 4 columns and 3 rows of equal square cells, character centered in each cell at the same size as in the reference, feet at the same height. Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, no borders, no text, no numbers, no labels.
Row 1: cell 1 = attack wind-up facing down (toward the camera); cell 2 = attack strike facing down; cell 3 = attack wind-up facing right; cell 4 = attack strike facing right.
Row 2: cell 1 = attack wind-up facing up (back view); cell 2 = attack strike facing up; cell 3 = flinching from a hit while facing down; cell 4 = flinching from a hit while facing right.
Row 3: 4 frames of a death animation seen from the side, facing right: staggering backwards, falling to the knees, collapsing forward, lying dead on the ground.
Attack style: throwing an orange fireball
```
