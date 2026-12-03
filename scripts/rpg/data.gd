extends RefCounted
## Dados fixos do jogo: classes, aparência, inimigos, missões e mapa.
## Para balancear o jogo, ajuste os números daqui.

# ------------------------------------------------------------------ classes
const CLASSES := {
	"cacador": {
		"name": "Caçador",
		"desc": "Lâmina serrilhada e pistola. Equilibrado: bom dano, boa vida.",
		"hp": 120.0, "stamina": 100.0, "dmg": 22.0, "speed": 150.0,
		"attack_cd": 0.45, "range": 64.0, "arc": 75.0,
		"special": "pistola", "special_name": "Pistola", "special_cost": 25.0,
		"sprites": ["hunter_m", "hunter_f"],
	},
	"duelista": {
		"name": "Duelista",
		"desc": "Rapieira rápida e investida. Ágil, mas com menos vida.",
		"hp": 95.0, "stamina": 135.0, "dmg": 15.0, "speed": 175.0,
		"attack_cd": 0.28, "range": 56.0, "arc": 60.0,
		"special": "investida", "special_name": "Investida", "special_cost": 30.0,
		"sprites": ["duelist_m", "duelist_f"],
	},
	"ocultista": {
		"name": "Ocultista",
		"desc": "Cajado e chama arcana à distância. Frágil, porém letal.",
		"hp": 85.0, "stamina": 110.0, "dmg": 12.0, "speed": 150.0,
		"attack_cd": 0.5, "range": 54.0, "arc": 70.0,
		"special": "chama", "special_name": "Chama Arcana", "special_cost": 30.0,
		"sprites": ["occult_m", "occult_f"],
	},
}
const CLASS_ORDER := ["cacador", "duelista", "ocultista"]
const BODY_NAMES := ["Masculino", "Feminino"]

const SKIN_TONES := [
	Color(1.05, 1.0, 0.98), Color(1.0, 0.9, 0.82), Color(0.92, 0.78, 0.66),
	Color(0.8, 0.64, 0.5), Color(0.62, 0.46, 0.36), Color(0.45, 0.33, 0.27),
]
const HAIR_COLORS := [
	Color("2a1d17"), Color("5a3a22"), Color("8a5a2b"), Color("c79a5a"), Color("e8dcc0"),
	Color("9a9aa4"), Color("1a1a24"), Color("8f1d24"), Color("5c2a6e"), Color("2f4a6a"),
]
const COAT_COLORS := [
	Color("3a2a22"), Color("1c1a1e"), Color("4a1418"), Color("2a3328"), Color("2c2c3e"),
	Color("5a4632"), Color("3d2a44"), Color("6e6a62"), Color("1f2e3a"), Color("6a2a1e"),
]

# ------------------------------------------------------------------ progressão
const LEVEL_BASE_COST := 300
const LEVEL_COST_STEP := 150
const VIG_HP := 12.0
const RES_STAMINA := 10.0
const FOR_DMG := 2.5
const VIALS := 5
const VIAL_HEAL := 0.4         # fração da vida máxima
const RALLY_WINDOW := 2.5      # segundos para recuperar vida atacando
const RALLY_RATIO := 0.5       # quanto do dano é recuperável
const STAMINA_REGEN := 38.0
const DODGE_COST := 22.0
const ATTACK_COST := 12.0
const DODGE_TIME := 0.32
const DODGE_SPEED := 430.0
const INVULN_AFTER_HIT := 0.45

# ------------------------------------------------------------------ inimigos
# ai: melee (persegue e ataca), lunge (salta), blink (teleporta), caster (mantém distância e atira),
#     boss_wolf, boss_vamp
const ENEMIES := {
	"zombie_m": {"name": "Zumbi", "sprite": "zombie_m", "hp": 45.0, "dmg": 10.0, "speed": 55.0, "range": 46.0,
		"sight": 280.0, "cd": 1.4, "echoes": 25, "scale": 1.0, "ai": "melee"},
	"zombie_f": {"name": "Zumbi", "sprite": "zombie_f", "hp": 40.0, "dmg": 10.0, "speed": 62.0, "range": 46.0,
		"sight": 280.0, "cd": 1.3, "echoes": 25, "scale": 0.97, "ai": "melee"},
	"thrall": {"name": "Servo Vampírico", "sprite": "thrall", "hp": 28.0, "dmg": 8.0, "speed": 135.0, "range": 40.0,
		"sight": 340.0, "cd": 0.9, "echoes": 30, "scale": 0.85, "ai": "melee"},
	"vampire_lord": {"name": "Vampiro Nobre", "sprite": "vampire_lord", "hp": 80.0, "dmg": 16.0, "speed": 92.0, "range": 52.0,
		"sight": 360.0, "cd": 1.2, "echoes": 70, "scale": 1.05, "ai": "blink"},
	"vampire_lady": {"name": "Vampira", "sprite": "vampire_lady", "hp": 65.0, "dmg": 13.0, "speed": 100.0, "range": 260.0,
		"sight": 380.0, "cd": 1.8, "echoes": 70, "scale": 1.0, "ai": "caster", "proj": "sangue"},
	"vampire_brute": {"name": "Vampiro Colosso", "sprite": "vampire_brute", "hp": 200.0, "dmg": 30.0, "speed": 58.0, "range": 70.0,
		"sight": 300.0, "cd": 2.0, "echoes": 160, "scale": 1.4, "ai": "melee"},
	"vampire_bride": {"name": "Noiva Vampírica", "sprite": "vampire_bride", "hp": 55.0, "dmg": 12.0, "speed": 150.0, "range": 48.0,
		"sight": 380.0, "cd": 0.9, "echoes": 60, "scale": 0.98, "ai": "blink"},
	"vampire_elder": {"name": "Vampiro Ancião", "sprite": "vampire_elder", "hp": 75.0, "dmg": 15.0, "speed": 70.0, "range": 300.0,
		"sight": 420.0, "cd": 1.5, "echoes": 95, "scale": 1.0, "ai": "caster", "proj": "sangue"},
	"werewolf": {"name": "Lobisomem", "sprite": "werewolf", "hp": 110.0, "dmg": 20.0, "speed": 118.0, "range": 56.0,
		"sight": 380.0, "cd": 1.1, "echoes": 110, "scale": 1.15, "ai": "lunge"},
	"witch_old": {"name": "Bruxa Anciã", "sprite": "witch_old", "hp": 60.0, "dmg": 14.0, "speed": 68.0, "range": 300.0,
		"sight": 400.0, "cd": 2.0, "echoes": 90, "scale": 1.0, "ai": "caster", "proj": "maldicao"},
	"witch_young": {"name": "Bruxa", "sprite": "witch_young", "hp": 55.0, "dmg": 12.0, "speed": 95.0, "range": 280.0,
		"sight": 400.0, "cd": 1.6, "echoes": 90, "scale": 1.0, "ai": "caster", "proj": "fogo"},
	"boss_alpha": {"name": "Lobisomem Alfa", "sprite": "werewolf", "hp": 700.0, "dmg": 30.0, "speed": 135.0, "range": 84.0,
		"sight": 650.0, "cd": 1.0, "echoes": 1500, "scale": 1.9, "ai": "boss_wolf", "boss": true,
		"tint": Color(0.85, 0.8, 0.9)},
	"boss_countess": {"name": "Condessa Escarlate", "sprite": "vampire_lady", "hp": 900.0, "dmg": 24.0, "speed": 110.0, "range": 330.0,
		"sight": 700.0, "cd": 1.1, "echoes": 3000, "scale": 1.6, "ai": "boss_vamp", "boss": true, "proj": "sangue",
		"tint": Color(1.1, 0.85, 0.85)},
}

const PROJECTILES := {
	"bala": {"speed": 620.0, "radius": 6.0, "color": Color(1.0, 0.85, 0.5), "life": 0.7},
	"chama": {"speed": 460.0, "radius": 10.0, "color": Color(0.6, 0.45, 1.0), "life": 1.1, "pierce": true},
	"sangue": {"speed": 300.0, "radius": 9.0, "color": Color(0.9, 0.08, 0.15), "life": 2.2},
	"maldicao": {"speed": 240.0, "radius": 11.0, "color": Color(0.55, 1.0, 0.45), "life": 2.6, "homing": 1.6},
	"fogo": {"speed": 340.0, "radius": 9.0, "color": Color(1.0, 0.5, 0.15), "life": 2.0},
}

# ------------------------------------------------------------------ mundo
const WORLD_SIZE := Vector2(4000, 3600)
const DISTRICTS := {
	"praca": {"name": "Praça da Lamparina", "rect": Rect2(1500, 1350, 1000, 900), "ground": "cobble"},
	"bairro": {"name": "Bairro Velho", "rect": Rect2(200, 1000, 1300, 1700), "ground": "cobble_dark"},
	"cemiterio": {"name": "Cemitério de Velmora", "rect": Rect2(200, 150, 1300, 850), "ground": "grave_soil"},
	"catedral": {"name": "Catedral Profanada", "rect": Rect2(1500, 150, 1100, 1200), "ground": "cathedral_floor"},
	"mansao": {"name": "Mansão Escarlate", "rect": Rect2(2500, 500, 1300, 2000), "ground": "manor_garden"},
	"floresta": {"name": "Floresta Uivante", "rect": Rect2(1000, 2250, 2400, 1250), "ground": "forest_floor"},
}
const LAMPS := {
	"praca": {"name": "Praça da Lamparina", "pos": Vector2(1960, 1700)},
	"cemiterio": {"name": "Portão do Cemitério", "pos": Vector2(1100, 880)},
	"floresta": {"name": "Trilha da Floresta", "pos": Vector2(2000, 2480)},
	"mansao": {"name": "Jardim da Mansão", "pos": Vector2(2700, 1800)},
}
const NPC_POS := Vector2(2070, 1660)
# lagos: [centro, raio x, raio y]
const LAKES := [[Vector2(2950, 3020), 300.0, 170.0], [Vector2(1450, 2950), 180.0, 110.0], [Vector2(3300, 2050), 190.0, 70.0]]
const BOSS_ALPHA_POS := Vector2(2150, 3150)
const BOSS_COUNTESS_POS := Vector2(3280, 1250)

# Grupos de inimigos espalhados pelo mapa: [tipo, centro, quantidade, raio]
const SPAWNS := [
	["zombie_m", Vector2(700, 1500), 4, 220.0], ["zombie_f", Vector2(900, 2100), 3, 200.0],
	["zombie_m", Vector2(1100, 1250), 2, 120.0], ["thrall", Vector2(600, 2450), 3, 160.0],
	["witch_old", Vector2(550, 450), 1, 60.0], ["witch_young", Vector2(1150, 380), 1, 60.0],
	["witch_young", Vector2(800, 750), 1, 60.0], ["zombie_f", Vector2(900, 550), 3, 220.0],
	["vampire_lord", Vector2(2050, 900), 2, 180.0], ["thrall", Vector2(1800, 650), 3, 180.0],
	["vampire_brute", Vector2(2300, 450), 1, 40.0],
	["werewolf", Vector2(1500, 2800), 2, 220.0], ["werewolf", Vector2(2700, 2900), 2, 220.0],
	["zombie_m", Vector2(2200, 2650), 2, 150.0],
	["vampire_lady", Vector2(2900, 900), 2, 160.0], ["vampire_lord", Vector2(3500, 1900), 2, 180.0],
	["vampire_brute", Vector2(3000, 2300), 1, 40.0], ["thrall", Vector2(3400, 800), 3, 150.0],
	["vampire_bride", Vector2(1750, 1150), 1, 60.0], ["vampire_bride", Vector2(3100, 1950), 2, 120.0],
	["vampire_elder", Vector2(2450, 900), 1, 40.0], ["vampire_elder", Vector2(3650, 1300), 1, 40.0],
]

# ------------------------------------------------------------------ missões
const QUESTS := [
	{"title": "Limpar o Bairro Velho",
		"intro": "Caçador... os mortos tomaram as ruas do Bairro Velho, a oeste. Abata seis deles e a praça respirará de novo.",
		"desc": "Derrote 6 zumbis no Bairro Velho.", "targets": ["zombie_m", "zombie_f"], "count": 6,
		"marker": Vector2(800, 1800), "reward": 400},
	{"title": "Velas no Cemitério",
		"intro": "Bruxas acendem velas sobre os túmulos ao noroeste. Cada vela chama mais mortos. Apague as três.",
		"desc": "Derrote 3 bruxas no Cemitério.", "targets": ["witch_old", "witch_young"], "count": 3,
		"marker": Vector2(850, 550), "reward": 700},
	{"title": "O Uivo da Clareira",
		"intro": "Na clareira ao sul, um lobisomem enorme lidera a matilha. Enquanto ele uivar, ninguém dorme em Velmora.",
		"desc": "Cace o Lobisomem Alfa na clareira da Floresta Uivante.", "targets": ["boss_alpha"], "count": 1,
		"marker": BOSS_ALPHA_POS, "reward": 1500},
	{"title": "A Condessa Escarlate",
		"intro": "Tudo começou na mansão a leste. A Condessa bebe a lua há cem anos. Acabe com a noite, Caçador.",
		"desc": "Invada a Mansão Escarlate e derrote a Condessa.", "targets": ["boss_countess"], "count": 1,
		"marker": BOSS_COUNTESS_POS, "reward": 3000},
]
