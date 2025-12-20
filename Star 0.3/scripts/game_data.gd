extends Node
## GameData - Global game state and constants autoload

# === LAYOUT CONSTANTS ===
const SCREEN_W := 100  # Characters wide
const SCREEN_H := 38   # Characters tall
const LEFT_PANEL := 20
const RIGHT_PANEL := 20
const MAIN_W := 58
const MAIN_H := 36
const MAIN_X := 21  # LEFT_PANEL + 1
const RIGHT_X := 80  # SCREEN_W - RIGHT_PANEL

const CHAR_W := 16  # CP437 character width
const CHAR_H := 16  # CP437 character height

# === GAME LIMITS ===
const MAX_STARS := 60
const MAX_PLANETS := 9
const MAX_MOONS := 3
const MAX_SHIPS := 30
const MAX_BUILDINGS := 8

# === ENUMS ===
enum GameState { MENU, GAME }
enum ViewMode { GALAXY, SYSTEM, SURFACE, COLONY }
enum StarType { G_TYPE, RED_GIANT, NEUTRON }
enum WorldType { ROCK, DESERT, WATER, ICE, TEMPERATE, LUSH, GAS, DEAD, VOLCANIC, TOXIC }
enum BuildingType { NONE, MINE, FARM, FACTORY, LAB, SHIPYARD, FORTRESS, CITY, HOUSING }
enum ResourceType { NONE, IRON, RARE_EARTH, CRYSTAL, FUEL }
enum SpeciesType { HUMAN, CEPHALOPOD }

# === CP437 CHARACTER CODES ===
# Box drawing
const CP437_HLINE := 196       # ─
const CP437_VLINE := 179       # │
const CP437_ULCORNER := 218    # ┌
const CP437_URCORNER := 191    # ┐
const CP437_LLCORNER := 192    # └
const CP437_LRCORNER := 217    # ┘
const CP437_DHLINE := 205      # ═
const CP437_DVLINE := 186      # ║
const CP437_DULCORNER := 201   # ╔
const CP437_DURCORNER := 187   # ╗
const CP437_DLLCORNER := 200   # ╚
const CP437_DLRCORNER := 188   # ╝
const CP437_CROSS := 197       # ┼
const CP437_DCROSS := 206      # ╬
const CP437_TTEE := 194        # ┬
const CP437_BTEE := 193        # ┴
const CP437_LTEE := 195        # ├
const CP437_RTEE := 180        # ┤

# Shading
const CP437_SHADE_LIGHT := 176  # ░
const CP437_SHADE_MED := 177    # ▒
const CP437_SHADE_DARK := 178   # ▓
const CP437_BLOCK := 219        # █
const CP437_BLOCK_BOTTOM := 220 # ▄
const CP437_BLOCK_TOP := 223    # ▀

# Symbols
const CP437_BULLET := 7         # •
const CP437_DIAMOND := 4        # ♦
const CP437_CLUB := 5           # ♣
const CP437_SPADE := 6          # ♠
const CP437_HEART := 3          # ♥
const CP437_STAR := 15          # ☼
const CP437_ARROW_UP := 24      # ↑
const CP437_ARROW_DOWN := 25    # ↓
const CP437_ARROW_RIGHT := 26   # →
const CP437_ARROW_LEFT := 27    # ←
const CP437_TRIANGLE_UP := 30   # ▲
const CP437_TRIANGLE_DOWN := 31 # ▼
const CP437_DEGREE := 248       # °
const CP437_PLUSMINUS := 241    # ±
const CP437_APPROX := 247       # ≈
const CP437_MIDDOT := 250       # ·
const CP437_THETA := 233        # Θ
const CP437_OMEGA := 234        # Ω
const CP437_INFINITY := 236     # ∞
const CP437_SECTION := 21       # §

# === COLOR PALETTE (CGA-style 16 colors) ===
const COLORS := {
	"black": Color(0, 0, 0),
	"blue": Color(0, 0, 0.67),
	"green": Color(0, 0.67, 0),
	"cyan": Color(0, 0.67, 0.67),
	"red": Color(0.67, 0, 0),
	"magenta": Color(0.67, 0, 0.67),
	"brown": Color(0.67, 0.33, 0),
	"light_gray": Color(0.67, 0.67, 0.67),
	"dark_gray": Color(0.33, 0.33, 0.33),
	"light_blue": Color(0.33, 0.33, 1),
	"light_green": Color(0.33, 1, 0.33),
	"light_cyan": Color(0.33, 1, 1),
	"light_red": Color(1, 0.33, 0.33),
	"light_magenta": Color(1, 0.33, 1),
	"yellow": Color(1, 1, 0.33),
	"white": Color(1, 1, 1),
	# Extended colors
	"orange": Color(1, 0.5, 0),
	"pink": Color(1, 0.4, 0.7),
	"lime": Color(0.4, 1, 0.4),
	"teal": Color(0, 0.6, 0.6),
	"purple": Color(0.6, 0, 0.8),
	"navy": Color(0, 0, 0.5),
	"olive": Color(0.5, 0.5, 0),
}

# === BUILDING DATA ===
class BuildingData:
	var name: String
	var desc: String
	var iron_cost: int
	var alloy_cost: int
	var color: Color
	var model: Array[String]  # 3 rows of ASCII art
	var width: int
	
	func _init(n: String, d: String, ic: int, ac: int, c: Color, m: Array, w: int = 3):
		name = n
		desc = d
		iron_cost = ic
		alloy_cost = ac
		color = c
		model = m
		width = w

var BUILDINGS: Array[BuildingData] = []

# === GAME STATE ===
var game_state: GameState = GameState.MENU
var view_mode: ViewMode = ViewMode.GALAXY
var paused: bool = false
var game_speed: int = 2  # 0=paused, 1-4 speed levels

# Time
var game_day: int = 1
var game_month: int = 1
var game_year: int = 2847
var tick_accumulator: float = 0.0

# Selection
var current_star: int = 0
var current_planet: int = 0
var home_star: int = 0
var send_from: int = -1

# UI State
var build_menu_open: bool = false
var build_selection: int = 0
var demolish_menu_open: bool = false
var demolish_selection: int = 0

# === PLAYER DATA ===
class Empire:
	var name: String = "United Earth"
	var iron: int = 300
	var alloy: int = 150
	var food: int = 100
	var crystal: int = 20
	var fuel: int = 0
	var research: int = 0
	var ships: int = 1
	var total_armies: int = 0
	var color: Color = Color.CYAN
	var species: int = 0  # SpeciesType
	var aquatic: bool = false

var player: Empire = Empire.new()

# === GALAXY DATA ===
class Moon:
	var type: int = 0  # WorldType
	var seed: int = 0

class Planet:
	var type: int = 0  # WorldType
	var name: String = ""
	var population: int = 0
	var seed: int = 0
	var colonized: bool = false
	var buildings: Array[int] = []  # BuildingType
	var building_x: Array[int] = []
	var building_y: Array[int] = []
	var mineral: int = 0  # ResourceType
	var mineral_amount: int = 0
	var moons: Array[Moon] = []
	var food_stockpile: int = 0
	var armies: int = 0
	var defense_bonus: int = 0

class Star:
	var x: int = 0
	var y: int = 0
	var id: int = 0
	var type: int = 0  # StarType
	var name: String = ""
	var planets: Array[Planet] = []
	var colonized: bool = false

class Ship:
	var active: bool = false
	var location: int = -1
	var destination: int = -1

var galaxy: Array[Star] = []
var fleet: Array[Ship] = []

func _ready():
	_init_building_data()
	randomize()

func _init_building_data():
	BUILDINGS.clear()
	# B_NONE
	BUILDINGS.append(BuildingData.new("Empty", "Vacant lot", 0, 0, COLORS.dark_gray, ["   ", " . ", "   "]))
	# B_MINE
	BUILDINGS.append(BuildingData.new("Mine", "Iron +8, Crystal +1/day", 50, 20, COLORS.brown, [" ^ ", "/|\\", "[O]"]))
	# B_FARM
	BUILDINGS.append(BuildingData.new("Farm", "Food +50/day", 30, 10, COLORS.green, ["_^_", "|Y|", "~~~"]))
	# B_FACTORY
	BUILDINGS.append(BuildingData.new("Factory", "Iron->Alloy (10:15)", 0, 100, COLORS.light_gray, ["=I=", "[H]", "==="]))
	# B_LAB
	BUILDINGS.append(BuildingData.new("Lab", "Research +3/day", 0, 80, COLORS.light_cyan, [" T ", "(O)", "==="]))
	# B_SHIPYARD
	BUILDINGS.append(BuildingData.new("Shipyard", "Build ships", 0, 150, COLORS.yellow, ["<=>", "|X|", "==="]))
	# B_FORTRESS
	BUILDINGS.append(BuildingData.new("Fortress", "Trains armies, +25% Def", 100, 200, COLORS.red, ["[!]", "|#|", "/_\\"]))
	# B_CITY
	BUILDINGS.append(BuildingData.new("City", "Pop cap +5000, Food +100", 200, 300, COLORS.white, ["/=T=\\", "|HHH|", "====="], 5))
	# B_HOUSING
	BUILDINGS.append(BuildingData.new("Housing", "Pop cap +2000", 80, 60, COLORS.light_blue, ["+-+", "|H|", "+-+"]))

# === WORLD TYPE NAMES ===
func get_world_name(type: int) -> String:
	match type:
		WorldType.ROCK: return "Rocky"
		WorldType.DESERT: return "Desert"
		WorldType.WATER: return "Ocean"
		WorldType.ICE: return "Ice"
		WorldType.TEMPERATE: return "Terran"
		WorldType.LUSH: return "Lush"
		WorldType.GAS: return "Gas Giant"
		WorldType.DEAD: return "Dead"
		WorldType.VOLCANIC: return "Volcanic"
		WorldType.TOXIC: return "Toxic"
	return "Unknown"

func get_star_name(type: int) -> String:
	match type:
		StarType.G_TYPE: return "G-Type"
		StarType.RED_GIANT: return "Red Giant"
		StarType.NEUTRON: return "Neutron"
	return "Unknown"

func get_resource_name(type: int) -> String:
	match type:
		ResourceType.NONE: return "None"
		ResourceType.IRON: return "Iron"
		ResourceType.RARE_EARTH: return "Rare Earth"
		ResourceType.CRYSTAL: return "Crystal"
		ResourceType.FUEL: return "Fuel"
	return "Unknown"

# === HELPER FUNCTIONS ===
func can_colonize(world_type: int) -> bool:
	if player.aquatic:
		return world_type == WorldType.WATER
	else:
		return world_type != WorldType.WATER and world_type != WorldType.GAS and world_type != WorldType.TOXIC

func ships_at(star_id: int) -> int:
	var count := 0
	for ship in fleet:
		if ship.active and ship.location == star_id and ship.destination == -1:
			count += 1
	return count

func use_ship(star_id: int) -> bool:
	for ship in fleet:
		if ship.active and ship.location == star_id and ship.destination == -1:
			ship.active = false
			player.ships -= 1
			return true
	return false

func add_ship(star_id: int) -> void:
	for ship in fleet:
		if not ship.active:
			ship.active = true
			ship.location = star_id
			ship.destination = -1
			player.ships += 1
			return

# === NAME GENERATION ===
func generate_star_name(s: int) -> String:
	var prefixes := ["Kepler", "Gliese", "HD", "Wolf", "Ross", "Tau", "Alpha", "Beta", "Proxima", "LHS"]
	return "%s-%d" % [prefixes[s % 10], 100 + (s * 7) % 900]

# === PERLIN NOISE ===
func noise(x: float, y: float, s: int) -> float:
	var n := int(x * 12.9898 + y * 78.233 + s * 43758.5453)
	n = (n << 13) ^ n
	return 1.0 - float((n * (n * n * 15731 + 789221) + 1376312589) & 0x7fffffff) / 1073741824.0

func perlin(x: int, y: int, seed: int, freq: float, octaves: int, persistence: float) -> float:
	var total := 0.0
	var amplitude := 1.0
	var max_amp := 0.0
	var f := freq
	
	for i in range(octaves):
		var fx := x * f
		var fy := y * f
		var x0 := int(fx)
		var y0 := int(fy)
		var dx := fx - x0
		var dy := fy - y0
		
		var n00 := noise(x0, y0, seed + i)
		var n10 := noise(x0 + 1, y0, seed + i)
		var n01 := noise(x0, y0 + 1, seed + i)
		var n11 := noise(x0 + 1, y0 + 1, seed + i)
		
		var nx0 := n00 * (1 - dx) + n10 * dx
		var nx1 := n01 * (1 - dx) + n11 * dx
		
		total += (nx0 * (1 - dy) + nx1 * dy) * amplitude
		max_amp += amplitude
		amplitude *= persistence
		f *= 2
	
	return (total / max_amp + 1) * 0.5

func get_terrain(x: int, y: int, seed: int, world_type: int) -> float:
	match world_type:
		WorldType.ROCK: return perlin(x, y, seed, 0.15, 4, 0.6)
		WorldType.DESERT: return perlin(x, y, seed, 0.08, 3, 0.4)
		WorldType.WATER: return perlin(x, y, seed, 0.05, 5, 0.7)
		WorldType.ICE: return perlin(x, y, seed, 0.12, 4, 0.5)
		WorldType.TEMPERATE: return perlin(x, y, seed, 0.07, 5, 0.55)
		WorldType.LUSH: return perlin(x, y, seed, 0.06, 6, 0.65)
		WorldType.GAS: return perlin(x, y, seed, 0.03, 2, 0.3)
		WorldType.DEAD: return perlin(x, y, seed, 0.2, 3, 0.45)
		WorldType.VOLCANIC: return perlin(x, y, seed, 0.1, 5, 0.7)
		WorldType.TOXIC: return perlin(x, y, seed, 0.09, 4, 0.5)
	return 0.5
