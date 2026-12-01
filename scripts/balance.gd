extends RefCounted
## Todos os números de balanceamento do jogo ficam aqui.
## Ajuste estes valores para deixar o jogo mais fácil ou mais difícil.

# --- Layout (resolução base 1280x720) ---
const LANES := 4
const LANE_TOP := 100.0
const LANE_H := 130.0
const LANE_LEFT := 40.0
const COUNTER_X := 1000.0      # borda esquerda do balcão
const COOK_X := 1095.0         # posição da cozinheira
const FOOD_START_X := 985.0    # onde a comida nasce / onde os pratos chegam
const LOSE_X := 960.0          # zumbi que passar daqui invade o balcão
const WASTE_X := -20.0         # comida que passar daqui é desperdício
const SPAWN_X := -30.0

# --- Velocidades (pixels por segundo) ---
const FOOD_SPEED := 640.0
const PLATE_SPEED := 300.0
const LEAVE_SPEED := 260.0
const THROW_COOLDOWN := 0.16

# --- Zumbis: 0 = comum, 1 = corredor, 2 = grandão (precisa comer 2x) ---
const SPEED_MIN := 36.0
const SPEED_MAX := 82.0
const KIND_SPEED := [1.0, 1.8, 0.65]
const KIND_HP := [1, 1, 2]
const KIND_POINTS := [100, 150, 250]
const RUNNER_UNLOCK := 25.0    # segundos até aparecer o corredor
const FAT_UNLOCK := 50.0       # segundos até aparecer o grandão
const RUNNER_CHANCE := 0.22
const FAT_CHANCE := 0.14

# --- Ritmo de chegada ---
const SPAWN_START := 2.6       # segundos entre zumbis no início
const SPAWN_END := 0.85        # segundos entre zumbis no auge
const RAMP_TIME := 180.0       # tempo até chegar na dificuldade máxima
const FIRST_SPAWN := 0.8

# --- Medidor da horda (0 a 100) ---
const HORDE_WRONG := 12.0      # pedido errado
const HORDE_WASTE := 6.0       # comida desperdiçada
const HORDE_BREAK := 10.0      # prato quebrado
const HORDE_DECAY := 1.2       # quanto baixa por segundo
const HORDE_SERVE_RELIEF := 1.5
const HORDE_SPAWN_BONUS := 0.8 # horda cheia = zumbis chegam 80% mais rápido
const HORDE_SPEED_BONUS := 0.35
const HORDE_BURST_RESET := 55.0
const BURST_ZOMBIES := 3
const HORDE_CALM := 35.0
const HORDE_AGITATED := 70.0

# --- Pontuação ---
const WRONG_SPEED_MULT := 1.35
const PLATE_CHANCE := 0.55
const PLATE_POINTS := 50
const WASTE_PENALTY := 25
const COMBO_STEP := 4          # a cada 4 acertos seguidos o multiplicador sobe
const COMBO_MAX := 5
