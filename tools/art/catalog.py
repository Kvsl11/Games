"""Catálogo de toda a arte do jogo: prompts para o Nano Banana e como cada imagem é processada."""

STYLE = ("Dark gothic Victorian horror art style: painterly, detailed hand-painted 2D game art with crisp dark "
         "outlines, muted desaturated palette with deep crimson accents and moody lighting.")

CAMERA = ("for a top-down action RPG viewed from a high three-quarter angle (camera looking down at about 45 degrees, "
          "like a dark isometric action RPG), NOT a side-scroller")

BG = ("Background: perfectly flat solid magenta (#FF00FF) everywhere. No floor, no cast shadows, no grid lines, "
      "no borders, no text, no numbers, no labels.")

WALK = """2D game sprite sheet of ONE character {camera}. {style}
Layout: an exact grid of 4 columns and 3 rows of equal square cells. The character is centered in every cell at the same size, feet at the same height in every cell, with empty space around it. {bg}
Row 1: walking toward the camera (facing down), 4 frames of a smooth walk cycle.
Row 2: walking to the RIGHT (facing right), 4 frames of a smooth walk cycle.
Row 3: walking away from the camera (back view, facing up), 4 frames of a smooth walk cycle.
Character (identical design, colors and size in every frame): {desc}"""

ACT = """Use the attached sprite sheet as the exact character reference: same design, colors, proportions, size and art style. Create a NEW sprite sheet of this same character {camera}. {style}
Layout: an exact grid of 4 columns and 3 rows of equal square cells, character centered in each cell at the same size as in the reference, feet at the same height. {bg}
Row 1: cell 1 = attack wind-up facing down (toward the camera); cell 2 = attack strike facing down; cell 3 = attack wind-up facing right; cell 4 = attack strike facing right.
Row 2: cell 1 = attack wind-up facing up (back view); cell 2 = attack strike facing up; cell 3 = flinching from a hit while facing down; cell 4 = flinching from a hit while facing right.
Row 3: 4 frames of a death animation seen from the side, facing right: staggering backwards, falling to the knees, collapsing forward, lying dead on the ground.
Attack style: {attack}"""

KEYS = ("IMPORTANT color rule for this character: the hair is painted in flat saturated pure green (#00E040) with "
        "shading, and the main coat/robe is painted in saturated pure blue (#1E3CFF) with shading. Do not use green "
        "or blue anywhere else.")

PLAYERS = {
    "hunter_m": ("a male monster hunter with an athletic build, short messy hair, light skin, a long tattered "
                 "Victorian hunter greatcoat, a dark scarf over the lower face, black leather gloves and boots, dark "
                 "grey trousers. He holds a curved serrated cleaver in the right hand and a flintlock pistol in the left "
                 "hand. " + KEYS, "wide slashes with the serrated cleaver"),
    "hunter_f": ("a female monster hunter with an athletic build, long hair tied in a ponytail, light skin, a long "
                 "tattered Victorian hunter greatcoat, a dark scarf around the neck, black leather gloves and boots, dark "
                 "grey trousers. She holds a curved serrated cleaver in the right hand and a flintlock pistol in the left "
                 "hand. " + KEYS, "wide slashes with the serrated cleaver"),
    "duelist_m": ("a slender male duelist with shoulder-length wavy hair, light skin, a fitted Victorian frock coat "
                  "with a short shoulder cape, white cravat, black gloves and tall black boots, holding a thin rapier. "
                  + KEYS, "fast forward thrusts with the rapier"),
    "duelist_f": ("a slender female duelist with a short bob haircut, light skin, a fitted Victorian frock coat with a "
                  "short shoulder cape, white cravat, black gloves and tall black boots, holding a thin rapier. " + KEYS,
                  "fast forward thrusts with the rapier"),
    "occult_m": ("a male occultist scholar with long straight hair, light skin, a long scholar robe with the hood down, "
                 "a golden chain amulet and black gloves, holding a tall gnarled wooden staff topped with a glowing "
                 "violet crystal. " + KEYS, "swinging the staff and casting a burst of violet arcane light"),
    "occult_f": ("a female occultist scholar with long wavy hair, light skin, a long scholar robe with the hood down, a "
                 "golden chain amulet and black gloves, holding a tall gnarled wooden staff topped with a glowing violet "
                 "crystal. " + KEYS, "swinging the staff and casting a burst of violet arcane light"),
}

ENEMIES = {
    "zombie_m": ("a rotting male zombie in tattered Victorian working clothes, grey-green decaying skin, a torn waistcoat, "
                 "shambling posture with arms reaching forward", "clawing and grabbing with both hands"),
    "zombie_f": ("a rotting female zombie in a torn Victorian dress and shawl, long matted dark hair, pale grey decaying "
                 "skin, arms reaching forward", "scratching with long dirty nails"),
    "thrall": ("a small hunched vampire servant, bald, pale bluish-grey skin, pointed ears, ragged dark clothes, long claws, "
               "crouched feral posture, about two thirds the height of a man", "quick claw swipes"),
    "vampire_lord": ("a tall elegant male vampire noble with slicked-back black hair, pale skin, red eyes, a black "
                     "high-collared cape with crimson lining and a dark Victorian suit with a burgundy waistcoat",
                     "slashing with long clawed hands while the cape flares"),
    "vampire_lady": ("an elegant female vampire aristocrat with pale skin, red lips, dark red hair in an updo and an ornate "
                     "black and crimson Victorian ball gown with a high collar", "conjuring a swirling orb of blood in her hand"),
    "vampire_bride": ("a gaunt female vampire bride with long white hair, deathly pale skin, red eyes and a tattered "
                      "flowing white wedding gown stained with blood, barefoot", "lunging forward with long nails"),
    "vampire_elder": ("an ancient withered male vampire elder, bald with a long white beard, grey wrinkled skin, glowing "
                      "red eyes and long dark crimson robes with gold embroidery", "raising a bony hand to cast blood magic"),
    "vampire_brute": ("a huge monstrous vampire brute with a hulking muscular body twice as wide as a man, grey-purple "
                      "skin, a bat-like face with fangs, torn black trousers and giant clawed hands",
                      "a heavy two-handed overhead smash"),
    "werewolf": ("a snarling werewolf: a tall wolf-headed beast walking on two legs, shaggy dark brown-grey fur, glowing "
                 "yellow eyes, long claws and torn trousers", "slashing claws and a lunging bite"),
    "witch_old": ("a hunched old witch with a crooked nose, long grey hair, a black pointed hat, a ragged black dress with a "
                  "purple shawl, holding a gnarled wooden staff", "casting a glowing green curse from the staff"),
    "witch_young": ("a young witch with long black hair, pale skin, a dark purple corset dress and a black pointed hat, "
                    "holding a spellbook wreathed in orange flame", "throwing an orange fireball"),
}

NPCS = {
    "priestess": "a solemn young priestess in a black and white nun-like habit with a long veil, holding a small lit lantern",
}

# objetos do cenário: (arquivo, grade colunas x linhas, nomes em ordem de leitura, descrição)
PROP_SHEETS = [
    ("props_buildings", (2, 2), ["house_a", "house_b", "house_c", "crypt"],
     "four separate gothic buildings: (1) a narrow two-story Victorian townhouse with dark brick walls, a steep slate roof "
     "and warm lit windows; (2) a tall three-story timber-framed gothic house with a crooked roof and a lit window; "
     "(3) a wide Victorian shop building with a dark awning and boarded windows; (4) a stone mausoleum crypt with a heavy "
     "iron door and an angel statue on top"),
    ("props_cathedral", (1, 1), ["cathedral"],
     "one huge gothic cathedral facade with tall spires, a rose window glowing faintly red, flying buttresses and a big "
     "arched wooden door, seen whole with its full base"),
    ("props_manor", (1, 1), ["manor"],
     "one large sinister Victorian vampire manor with dark red brick, many gabled roofs, tall chimneys, glowing red windows "
     "and a grand entrance staircase, seen whole with its full base"),
    ("props_nature", (3, 2), ["tree_dead", "tree_pine", "tree_oak", "bush", "rock", "hedge"],
     "six separate nature objects: (1) a twisted leafless dead tree; (2) a tall dark pine tree; (3) a gnarled oak tree with "
     "dark autumn foliage; (4) a small dark thorny bush; (5) a mossy grey boulder; (6) a long rectangular trimmed garden hedge"),
    ("props_street", (4, 3), ["grave_a", "grave_b", "grave_c", "statue", "lamp_post", "checkpoint", "fountain", "bench",
                              "fence", "carriage", "barrels", "candles"],
     "twelve separate objects: (1) a rounded old gravestone; (2) a stone cross grave marker; (3) a cracked gravestone with "
     "a small angel; (4) a weathered stone statue of a hooded saint on a pedestal; (5) a Victorian iron gas street lamp "
     "glowing warm yellow; (6) an ornate iron lantern on a short post with a bright warm flame, a sacred resting lamp; "
     "(7) a round stone fountain with dark water; (8) a wrought-iron park bench; (9) a straight section of black "
     "wrought-iron spiked fence; (10) an abandoned black horse carriage without horses; (11) a stack of wooden barrels and "
     "crates; (12) a cluster of lit melting candles on the ground"),
]

PROPS = ("Separate 2D game objects {camera}. {style} Layout: an exact grid of {cols} columns and {rows} rows; one object "
         "centered in each cell, fully visible from top to its base, with wide empty space between objects, nothing "
         "touching or overlapping. {bg} The objects: {desc}.")

GROUND_SHEETS = [
    ("ground_a", ["cobble", "cobble_dark", "grave_soil", "cathedral_floor"],
     "(1) old grey cobblestone street; (2) dark wet cobblestones with puddles; (3) graveyard soil with dead grass and "
     "fallen leaves; (4) cracked stone floor tiles of a church courtyard"),
    ("ground_b", ["manor_garden", "forest_floor", "dirt", "grass"],
     "(1) dark overgrown manor garden lawn; (2) dark forest floor with moss, roots and fallen needles; (3) muddy dirt path; "
     "(4) dark night grass"),
]

GROUND = ("A 2x2 grid of four separate square seamless tileable ground textures seen straight from above, for a "
          "top-down game. {style} Each quadrant is one texture filling its square completely, evenly lit, no objects, no "
          "borders, no text. Textures: {desc}.")

UI = {
    "title": ("16:9", "Key art for the title screen of a dark gothic Victorian horror action RPG called \"Noite Escarlate\". "
              + STYLE + " A lone monster hunter in a long coat and wide-brimmed hat stands with her back to us on a wet "
              "cobblestone street of a gothic city, holding a serrated cleaver, facing a towering cathedral under a huge "
              "blood-red moon; silhouettes of a vampire, a werewolf, zombies and a witch lurk in the fog. The title "
              "\"NOITE ESCARLATE\" is painted as part of the artwork in large ornate gothic metallic lettering with a "
              "crimson glow in the dark sky at the top center, spelled exactly N-O-I-T-E E-S-C-A-R-L-A-T-E. The bottom "
              "fifth of the image is dark empty street fading to black. No other text."),
    "creator": ("16:9", "Interior of a candle-lit gothic hunter's workshop at night. " + STYLE + " On the left half there is "
                "an empty round stone pedestal lit by a soft pool of warm light, with weapons, coats and lanterns hanging "
                "on the walls around it. The right half of the image is darker and calmer (a shadowy wall with shelves). "
                "No people, no text."),
}
