extends RefCounted
## Todos os números de balanceamento do jogo ficam aqui.
## Ajuste estes valores para deixar o jogo mais fácil ou mais difícil.

# --- Layout (resolução base 1280x720, alinhado ao cenário background.jpg) ---
const LANES := 3
const LANE_FEET := [322.0, 462.0, 605.0]   # linha dos pés em cada rua
const LANE_TAP := [200.0, 345.0, 485.0, 626.0]  # faixas de toque (limites entre ruas)
const COUNTER_X := 975.0       # borda das escotilhas da taverna
const KEEPER_X := 1100.0       # posição da taverneira
const FOOD_START_X := 940.0    # onde o pedido sai / onde os pratos chegam
const LOSE_X := 900.0          # monstro que passar daqui invade a taverna
const WASTE_X := -20.0         # pedido que passar daqui é desperdício
const SPAWN_X := -40.0

# --- Velocidades (pixels por segundo) ---
const FOOD_SPEED := 640.0
const PLATE_SPEED := 300.0
const LEAVE_SPEED := 260.0
const THROW_COOLDOWN := 0.16

# --- Pedidos: 0 = sangue, 1 = carne, 2 = poção ---
const ITEMS := 3

# --- Monstros: 0 zumbi, 1 lobisomem, 2 vampiro, 3 fantasma, 4 bruxa ---
const KIND_NAMES := ["Um zumbi", "Um lobisomem", "Um vampiro", "Um fantasma", "Uma bruxa"]
const KIND_SPEED := [1.0, 1.8, 1.15, 0.95, 0.6]
const KIND_HP := [1, 1, 1, 1, 2]            # a bruxa precisa ser servida 2 vezes
const KIND_POINTS := [100, 150, 150, 175, 250]
const KIND_UNLOCK := [0.0, 20.0, 35.0, 50.0, 65.0]  # segundos até cada monstro aparecer
const KIND_WEIGHT := [3.0, 2.0, 2.0, 1.5, 1.2]

# Vampiro: de tempos em tempos se transforma em morcegos e avança de repente
const VAMPIRE_DASH := 80.0
const VAMPIRE_DASH_EVERY := [2.5, 4.5]
# Fantasma: fica intangível por um tempo (o pedido atravessa ele)
const GHOST_PHASE_TIME := 1.1
const GHOST_PHASE_EVERY := [2.5, 4.0]

const SPEED_MIN := 34.0
const SPEED_MAX := 80.0

# --- Ritmo de chegada ---
const SPAWN_START := 2.8       # segundos entre monstros no início
const SPAWN_END := 1.0         # segundos entre monstros no auge
const RAMP_TIME := 180.0       # tempo até chegar na dificuldade máxima
const FIRST_SPAWN := 0.8

# --- Medidor da horda (0 a 100) ---
const HORDE_WRONG := 12.0      # pedido errado
const HORDE_WASTE := 6.0       # pedido desperdiçado
const HORDE_BREAK := 10.0      # prato perdido
const HORDE_DECAY := 1.2       # quanto baixa por segundo
const HORDE_SERVE_RELIEF := 1.5
const HORDE_SPAWN_BONUS := 0.8 # horda cheia = monstros chegam 80% mais rápido
const HORDE_SPEED_BONUS := 0.35
const HORDE_BURST_RESET := 55.0
const BURST_MONSTERS := 3
const HORDE_CALM := 35.0
const HORDE_AGITATED := 70.0

# --- Pontuação ---
const WRONG_SPEED_MULT := 1.35
const PLATE_CHANCE := 0.55
const PLATE_POINTS := 50
const WASTE_PENALTY := 25
const COMBO_STEP := 4          # a cada 4 acertos seguidos o multiplicador sobe
const COMBO_MAX := 5
