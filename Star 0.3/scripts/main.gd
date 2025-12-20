extends Node2D
## Main game controller - coordinates all game systems

@onready var terminal: CP437Terminal = $GameRenderer/CP437Terminal
@onready var renderer: GameRenderer = $GameRenderer
@onready var input_handler: InputHandler = $InputHandler

const TICK_INTERVAL := 0.1  # 100ms base tick
const TICKS_PER_DAY := 10

var tick_accumulator := 0.0

func _ready():
	# Initialize game
	GalaxyGenerator.generate_galaxy()
	
	# Connect signals
	input_handler.state_changed.connect(_on_state_changed)
	
	# Initial render
	renderer.render()

func _process(delta: float):
	# Game tick processing
	if GameData.game_state == GameData.GameState.GAME and not GameData.paused:
		tick_accumulator += delta
		
		var ticks_needed := 5 - GameData.game_speed
		if ticks_needed < 1:
			ticks_needed = 1
		
		var tick_rate := TICK_INTERVAL * ticks_needed
		
		while tick_accumulator >= tick_rate:
			tick_accumulator -= tick_rate
			GameData.tick_accumulator += 1
			
			# Daily tick
			if int(GameData.tick_accumulator) % TICKS_PER_DAY == 0:
				GameLogic.process_daily_tick()
				renderer.render()

func _on_state_changed():
	renderer.render()
