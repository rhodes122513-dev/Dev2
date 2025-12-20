extends Node
class_name InputHandler
## Handles all player input

signal state_changed

func _unhandled_input(event: InputEvent):
	if not event is InputEventKey:
		return
	if not event.pressed:
		return
	
	var key := event as InputEventKey
	
	match GameData.game_state:
		GameData.GameState.MENU:
			_handle_menu_input(key)
		GameData.GameState.GAME:
			_handle_game_input(key)

func _handle_menu_input(key: InputEventKey):
	match key.keycode:
		KEY_1:
			_init_player(1)
		KEY_2:
			_init_player(2)
		KEY_3:
			_init_player(3)
		KEY_4:
			_init_player(4)

func _init_player(choice: int):
	GameData.player = GameData.Empire.new()
	GameData.player.iron = 300
	GameData.player.alloy = 150
	GameData.player.food = 100
	GameData.player.crystal = 20
	GameData.player.fuel = 0
	GameData.player.research = 0
	GameData.player.ships = 1
	GameData.player.total_armies = 0
	
	match choice:
		1:
			GameData.player.name = "United Earth"
			GameData.player.color = GameData.COLORS.cyan
			GameData.player.species = GameData.SpeciesType.HUMAN
			GameData.player.aquatic = false
		2:
			GameData.player.name = "Terran Directorate"
			GameData.player.iron = 500
			GameData.player.alloy = 300
			GameData.player.color = GameData.COLORS.red
			GameData.player.species = GameData.SpeciesType.HUMAN
			GameData.player.aquatic = false
		3:
			GameData.player.name = "Void Pioneers"
			GameData.player.iron = 200
			GameData.player.alloy = 100
			GameData.player.crystal = 50
			GameData.player.color = GameData.COLORS.purple
			GameData.player.species = GameData.SpeciesType.HUMAN
			GameData.player.aquatic = false
		4:
			GameData.player.name = "Abyssal Collective"
			GameData.player.iron = 250
			GameData.player.alloy = 120
			GameData.player.food = 150
			GameData.player.color = GameData.COLORS.teal
			GameData.player.species = GameData.SpeciesType.CEPHALOPOD
			GameData.player.aquatic = true
	
	GalaxyGenerator.generate_galaxy()
	
	if choice == 4:
		# Re-init homeworld as ocean planet for aquatic species
		GalaxyGenerator.init_abyssal(GameData.galaxy[0])
		GameData.current_planet = 1  # Abyssia
	
	GameData.game_state = GameData.GameState.GAME
	state_changed.emit()

func _handle_game_input(key: InputEventKey):
	# Global controls
	match key.keycode:
		KEY_Q:
			get_tree().quit()
		KEY_P, KEY_SPACE:
			GameData.paused = not GameData.paused
			state_changed.emit()
			return
		KEY_EQUAL:  # + key
			if GameData.game_speed < 4:
				GameData.game_speed += 1
			state_changed.emit()
			return
		KEY_MINUS:
			if GameData.game_speed > 1:
				GameData.game_speed -= 1
			state_changed.emit()
			return
	
	# View-specific controls
	match GameData.view_mode:
		GameData.ViewMode.GALAXY:
			_handle_galaxy_input(key)
		GameData.ViewMode.SYSTEM:
			_handle_system_input(key)
		GameData.ViewMode.SURFACE:
			_handle_surface_input(key)
		GameData.ViewMode.COLONY:
			_handle_colony_input(key)
	
	state_changed.emit()

func _handle_galaxy_input(key: InputEventKey):
	if GameData.send_from != -1:
		# Sending ship mode
		match key.keycode:
			KEY_ESCAPE:
				GameData.send_from = -1
			KEY_ENTER:
				if GameData.current_star != GameData.send_from:
					for ship in GameData.fleet:
						if ship.active and ship.location == GameData.send_from and ship.destination == -1:
							ship.destination = GameData.current_star
							break
					GameData.send_from = -1
			_:
				_navigate_stars(key)
	else:
		match key.keycode:
			KEY_ENTER:
				GameData.view_mode = GameData.ViewMode.SYSTEM
				GameData.current_planet = 0
			KEY_S:
				if GameData.ships_at(GameData.current_star) > 0:
					GameData.send_from = GameData.current_star
			_:
				_navigate_stars(key)

func _navigate_stars(key: InputEventKey):
	var current := GameData.galaxy[GameData.current_star]
	var best := -1
	var min_dist := 9999
	
	for i in range(GameData.galaxy.size()):
		if i == GameData.current_star:
			continue
		var other := GameData.galaxy[i]
		var dx := other.x - current.x
		var dy := other.y - current.y
		var dist := dx * dx + dy * dy
		
		match key.keycode:
			KEY_RIGHT, KEY_D:
				if dx > 0 and abs(dy) < 8 and dist < min_dist:
					min_dist = dist
					best = i
			KEY_LEFT, KEY_A:
				if dx < 0 and abs(dy) < 8 and dist < min_dist:
					min_dist = dist
					best = i
			KEY_UP, KEY_W:
				if dy < 0 and abs(dx) < 12 and dist < min_dist:
					min_dist = dist
					best = i
			KEY_DOWN, KEY_S:
				if dy > 0 and abs(dx) < 12 and dist < min_dist:
					min_dist = dist
					best = i
	
	if best != -1:
		GameData.current_star = best

func _handle_system_input(key: InputEventKey):
	var star := GameData.galaxy[GameData.current_star]
	
	match key.keycode:
		KEY_TAB:
			GameData.view_mode = GameData.ViewMode.GALAXY
		KEY_ENTER:
			GameData.view_mode = GameData.ViewMode.SURFACE
		KEY_C:
			var planet := star.planets[GameData.current_planet]
			if planet.colonized:
				GameData.view_mode = GameData.ViewMode.COLONY
			else:
				GameLogic.colonize()
		KEY_LEFT, KEY_A:
			if GameData.current_planet > 0:
				GameData.current_planet -= 1
		KEY_RIGHT, KEY_D:
			if GameData.current_planet < star.planets.size() - 1:
				GameData.current_planet += 1

func _handle_surface_input(key: InputEventKey):
	var star := GameData.galaxy[GameData.current_star]
	var planet := star.planets[GameData.current_planet]
	
	match key.keycode:
		KEY_TAB:
			GameData.view_mode = GameData.ViewMode.SYSTEM
		KEY_C:
			if planet.colonized:
				GameData.view_mode = GameData.ViewMode.COLONY

func _handle_colony_input(key: InputEventKey):
	var star := GameData.galaxy[GameData.current_star]
	var planet := star.planets[GameData.current_planet]
	
	if GameData.build_menu_open:
		match key.keycode:
			KEY_ESCAPE:
				GameData.build_menu_open = false
			KEY_UP, KEY_W:
				if GameData.build_selection > 0:
					GameData.build_selection -= 1
			KEY_DOWN, KEY_S:
				if GameData.build_selection < 5:
					GameData.build_selection += 1
			KEY_ENTER:
				var buildable := [
					GameData.BuildingType.MINE,
					GameData.BuildingType.FARM,
					GameData.BuildingType.FACTORY,
					GameData.BuildingType.LAB,
					GameData.BuildingType.SHIPYARD,
					GameData.BuildingType.FORTRESS
				]
				GameLogic.build(buildable[GameData.build_selection])
				GameData.build_menu_open = false
	elif GameData.demolish_menu_open:
		match key.keycode:
			KEY_ESCAPE:
				GameData.demolish_menu_open = false
			KEY_UP, KEY_W:
				if GameData.demolish_selection > 0:
					GameData.demolish_selection -= 1
			KEY_DOWN, KEY_S:
				if GameData.demolish_selection < planet.buildings.size() - 1:
					GameData.demolish_selection += 1
			KEY_ENTER:
				if planet.buildings.size() > 0:
					GameLogic.demolish(GameData.demolish_selection)
					GameData.demolish_menu_open = false
					GameData.demolish_selection = 0
	else:
		match key.keycode:
			KEY_TAB:
				GameData.view_mode = GameData.ViewMode.SYSTEM
			KEY_B:
				GameData.build_menu_open = true
				GameData.build_selection = 0
			KEY_D:
				if planet.buildings.size() > 0:
					GameData.demolish_menu_open = true
					GameData.demolish_selection = 0
			KEY_S:
				GameLogic.build_ship()
			KEY_A:
				GameLogic.train_army()
