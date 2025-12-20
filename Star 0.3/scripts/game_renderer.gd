extends Node2D
class_name GameRenderer
## Renders the game state to the CP437 terminal

var terminal: CP437Terminal

func _ready():
	terminal = $CP437Terminal

func render():
	terminal.clear()
	
	match GameData.game_state:
		GameData.GameState.MENU:
			_draw_menu()
		GameData.GameState.GAME:
			_draw_ui()
			match GameData.view_mode:
				GameData.ViewMode.GALAXY:
					_draw_galaxy()
				GameData.ViewMode.SYSTEM:
					_draw_system()
				GameData.ViewMode.SURFACE:
					_draw_surface()
				GameData.ViewMode.COLONY:
					_draw_colony()

# === MENU SCREEN ===
func _draw_menu():
	terminal.draw_box(8, 25, 24, 50, GameData.COLORS.light_gray)
	
	# Title
	terminal.print_string(30, 10, "* * *", GameData.COLORS.yellow)
	terminal.print_string(36, 10, "GALACTIC COLONIES", GameData.COLORS.white)
	terminal.print_string(55, 10, "* * *", GameData.COLORS.yellow)
	
	terminal.print_string(34, 12, "--- The Stars Await ---", GameData.COLORS.dark_gray)
	
	# Faction choices
	terminal.print_string(32, 15, "> [1] United Earth", GameData.COLORS.cyan)
	terminal.print_string(32, 17, "> [2] Terran Directorate", GameData.COLORS.red)
	terminal.print_string(32, 19, "> [3] Void Pioneers", GameData.COLORS.purple)
	terminal.print_string(32, 21, "> [4] Abyssal Collective", GameData.COLORS.teal)
	terminal.print_string(36, 22, "(Aquatic Species)", GameData.COLORS.dark_gray)
	
	terminal.print_string(32, 26, "--- Press 1-4 to begin ---", GameData.COLORS.light_blue)

# === UI PANEL ===
func _draw_ui():
	# Left panel
	terminal.draw_box(0, 0, GameData.SCREEN_H, GameData.LEFT_PANEL, GameData.COLORS.light_gray)
	
	terminal.print_string(1, 1, GameData.player.name.left(18), GameData.player.color)
	
	# Date
	var date_str := "Y%d M%d D%d" % [GameData.game_year, GameData.game_month, GameData.game_day]
	terminal.print_string(1, 2, date_str, GameData.COLORS.light_blue)
	
	# Speed
	var speed_strs := ["||", ">", ">>", ">>>", ">>>>"]
	var speed_color := GameData.COLORS.red if GameData.paused else GameData.COLORS.green
	terminal.print_string(1, 3, "Speed: " + speed_strs[0 if GameData.paused else GameData.game_speed], speed_color)
	
	# Resources
	terminal.print_string(1, 5, "Iron:   %5d" % GameData.player.iron, GameData.COLORS.white)
	terminal.print_string(1, 6, "Alloy:  %5d" % GameData.player.alloy, GameData.COLORS.white)
	terminal.print_string(1, 7, "Food:   %5d" % GameData.player.food, GameData.COLORS.white)
	terminal.print_string(1, 8, "Crystal:%5d" % GameData.player.crystal, GameData.COLORS.white)
	terminal.print_string(1, 9, "Fuel:   %5d" % GameData.player.fuel, GameData.COLORS.white)
	terminal.print_string(1, 10, "Research:%4d" % GameData.player.research, GameData.COLORS.white)
	
	# Military
	terminal.print_string(1, 12, "Ships:  %5d" % GameData.player.ships, GameData.COLORS.white)
	terminal.print_string(1, 13, "Armies: %5d" % GameData.player.total_armies, GameData.COLORS.red)
	
	# View mode
	var view_names := ["GALAXY", "SYSTEM", "SURFACE", "COLONY"]
	terminal.print_string(1, 15, "View: " + view_names[GameData.view_mode], GameData.COLORS.light_blue)
	
	# Vertical separators
	for y in range(GameData.SCREEN_H):
		terminal.set_char(GameData.LEFT_PANEL, y, GameData.CP437_DVLINE, GameData.COLORS.light_gray)
		terminal.set_char(GameData.RIGHT_X - 1, y, GameData.CP437_DVLINE, GameData.COLORS.light_gray)
	
	# Help bar
	terminal.print_string(GameData.MAIN_X, GameData.SCREEN_H - 1, "[Q]uit [P/SPACE]Pause [+/-]Speed [TAB]Back", GameData.COLORS.light_blue)

# === GALAXY VIEW ===
func _draw_galaxy():
	var current := GameData.galaxy[GameData.current_star]
	
	# Draw hyperlanes
	for i in range(GameData.galaxy.size()):
		if i == GameData.current_star:
			continue
		var other := GameData.galaxy[i]
		var dx := other.x - current.x
		var dy := other.y - current.y
		if dx * dx + dy * dy < 64:
			var steps := max(abs(dx), abs(dy))
			for j in range(1, steps):
				var lx := current.x + dx * j / steps
				var ly := current.y + dy * j / steps
				terminal.set_char(GameData.MAIN_X + lx, 1 + ly, GameData.CP437_MIDDOT, GameData.COLORS.dark_gray)
	
	# Draw stars
	for i in range(GameData.galaxy.size()):
		var star := GameData.galaxy[i]
		var sym := ord('*')
		var col := GameData.COLORS.yellow
		
		match star.type:
			GameData.StarType.RED_GIANT:
				sym = GameData.CP437_THETA
				col = GameData.COLORS.red
			GameData.StarType.NEUTRON:
				sym = ord('+')
				col = GameData.COLORS.cyan
		
		var sx := GameData.MAIN_X + star.x
		var sy := 1 + star.y
		
		# Selection markers
		if star.colonized:
			terminal.set_char(sx - 1, sy, ord('<'), GameData.player.color)
			terminal.set_char(sx + 1, sy, ord('>'), GameData.player.color)
		elif i == GameData.current_star:
			terminal.set_char(sx - 1, sy, ord('['), GameData.COLORS.white)
			terminal.set_char(sx + 1, sy, ord(']'), GameData.COLORS.white)
		
		terminal.set_char(sx, sy, sym, col)
		
		# Ships count
		var ships := GameData.ships_at(i)
		if ships > 0:
			terminal.print_string(sx, sy - 1, str(ships), GameData.player.color)
	
	# Right panel - star info
	_draw_right_panel_galaxy()

func _draw_right_panel_galaxy():
	terminal.draw_box(GameData.RIGHT_X, 0, GameData.SCREEN_H, GameData.RIGHT_PANEL, GameData.COLORS.light_gray)
	
	var star := GameData.galaxy[GameData.current_star]
	
	terminal.print_string(GameData.RIGHT_X + 1, 1, star.name.left(16), GameData.COLORS.yellow)
	
	var star_colors := [GameData.COLORS.yellow, GameData.COLORS.red, GameData.COLORS.cyan]
	terminal.print_string(GameData.RIGHT_X + 1, 3, GameData.get_star_name(star.type), star_colors[star.type])
	terminal.print_string(GameData.RIGHT_X + 1, 4, "Planets: %d" % star.planets.size(), GameData.COLORS.white)
	
	var ships := GameData.ships_at(GameData.current_star)
	if ships > 0:
		terminal.print_string(GameData.RIGHT_X + 1, 5, "Ships: %d" % ships, GameData.player.color)
	
	terminal.print_string(GameData.RIGHT_X + 1, 7, "PLANETS:", GameData.COLORS.light_blue)
	for i in range(min(star.planets.size(), 10)):
		var planet := star.planets[i]
		var col := GameData.player.color if planet.colonized else GameData.COLORS.white
		terminal.print_string(GameData.RIGHT_X + 1, 8 + i, "%d.%s" % [i + 1, planet.name.left(10)], col)
	
	if GameData.send_from != -1:
		terminal.print_string(GameData.MAIN_X + 5, 0, "SENDING SHIP [ESC]Cancel", GameData.COLORS.yellow)
	elif ships > 0:
		terminal.print_string(GameData.MAIN_X + 20, 0, "[S] Send Ship", GameData.COLORS.green)
	
	terminal.print_string(GameData.RIGHT_X + 1, GameData.SCREEN_H - 3, "[ENTER] View", GameData.COLORS.green)

# === SYSTEM VIEW ===
func _draw_system():
	var star := GameData.galaxy[GameData.current_star]
	var cx := GameData.MAIN_X + GameData.MAIN_W / 2
	var cy := GameData.MAIN_H / 2
	
	# Star corona
	var star_colors := [GameData.COLORS.yellow, GameData.COLORS.red, GameData.COLORS.cyan]
	var sc := star_colors[star.type]
	terminal.print_string(cx - 2, cy - 1, "\\ | /", sc)
	terminal.print_string(cx - 2, cy, "- @ -", sc)
	terminal.print_string(cx - 2, cy + 1, "/ | \\", sc)
	
	# Planet colors by type
	var wcol := [
		GameData.COLORS.brown, GameData.COLORS.orange, GameData.COLORS.blue,
		GameData.COLORS.white, GameData.COLORS.green, GameData.COLORS.lime,
		GameData.COLORS.purple, GameData.COLORS.dark_gray, GameData.COLORS.red, GameData.COLORS.teal
	]
	
	# Draw planets
	for i in range(star.planets.size()):
		var planet := star.planets[i]
		var d := 6 + i * 5
		var px := cx + (d if i % 2 == 1 else -d)
		var py := cy + (-d / 3 if i % 3 == 0 else 0)
		px = clamp(px, GameData.MAIN_X + 2, GameData.MAIN_X + GameData.MAIN_W - 3)
		
		var sym := ord('o')
		var col := wcol[planet.type]
		
		match planet.type:
			GameData.WorldType.TEMPERATE, GameData.WorldType.LUSH:
				sym = GameData.CP437_THETA
			GameData.WorldType.GAS:
				sym = GameData.CP437_OMEGA
			GameData.WorldType.VOLCANIC:
				sym = ord('!')
			GameData.WorldType.WATER:
				sym = GameData.CP437_APPROX
		
		if planet.colonized:
			sym = ord('@')
			col = GameData.player.color
		
		# Moons
		for m in range(planet.moons.size()):
			var mcol := GameData.COLORS.white if planet.moons[m].type == GameData.WorldType.ICE else GameData.COLORS.dark_gray
			terminal.set_char(px + 2 + m, py - 1, GameData.CP437_DEGREE, mcol)
		
		# Planet
		if i == GameData.current_planet:
			terminal.print_string(px - 1, py, "[%c]" % char(sym), GameData.COLORS.white)
		else:
			terminal.set_char(px, py, sym, col)
	
	_draw_right_panel_system()

func _draw_right_panel_system():
	terminal.draw_box(GameData.RIGHT_X, 0, GameData.SCREEN_H, GameData.RIGHT_PANEL, GameData.COLORS.light_gray)
	
	var star := GameData.galaxy[GameData.current_star]
	var planet := star.planets[GameData.current_planet]
	
	terminal.print_string(GameData.RIGHT_X + 1, 1, planet.name.left(16), GameData.COLORS.cyan)
	terminal.print_string(GameData.RIGHT_X + 1, 3, "Type: " + GameData.get_world_name(planet.type), GameData.COLORS.white)
	terminal.print_string(GameData.RIGHT_X + 1, 4, "Pop: %d M" % planet.population, GameData.COLORS.white)
	
	if planet.moons.size() > 0:
		terminal.print_string(GameData.RIGHT_X + 1, 5, "Moons: %d (+%d%%)" % [planet.moons.size(), planet.moons.size() * 15], GameData.COLORS.dark_gray)
	
	if planet.mineral != GameData.ResourceType.NONE:
		terminal.print_string(GameData.RIGHT_X + 1, 6, "Mineral: " + GameData.get_resource_name(planet.mineral), GameData.COLORS.orange)
		terminal.print_string(GameData.RIGHT_X + 1, 7, "Amount: %d" % planet.mineral_amount, GameData.COLORS.orange)
	
	if planet.colonized:
		terminal.print_string(GameData.RIGHT_X + 1, 9, "COLONIZED", GameData.player.color)
		terminal.print_string(GameData.RIGHT_X + 1, 10, "Buildings: %d/8" % planet.buildings.size(), GameData.COLORS.white)
		terminal.print_string(GameData.RIGHT_X + 1, GameData.SCREEN_H - 4, "[C] Manage", GameData.COLORS.green)
	else:
		if GameData.can_colonize(planet.type):
			terminal.print_string(GameData.RIGHT_X + 1, 9, "COLONIZABLE", GameData.COLORS.green)
			var ships := GameData.ships_at(GameData.current_star)
			terminal.print_string(GameData.RIGHT_X + 1, 11, "Ship: %d/1" % (1 if ships > 0 else 0), GameData.COLORS.white)
			terminal.print_string(GameData.RIGHT_X + 1, 12, "Food: 50", GameData.COLORS.white)
			if ships > 0:
				terminal.print_string(GameData.RIGHT_X + 1, 14, "[C] Colonize", GameData.COLORS.green)
			else:
				terminal.print_string(GameData.RIGHT_X + 1, 14, "No ship!", GameData.COLORS.red)
		else:
			var reason := "HOSTILE"
			if GameData.player.aquatic:
				reason = "TOO DRY"
			elif planet.type == GameData.WorldType.WATER:
				reason = "OCEAN WORLD"
			elif planet.type == GameData.WorldType.GAS:
				reason = "GAS GIANT"
			terminal.print_string(GameData.RIGHT_X + 1, 9, reason, GameData.COLORS.red)
	
	terminal.print_string(GameData.RIGHT_X + 1, GameData.SCREEN_H - 3, "[ENTER] Surface", GameData.COLORS.green)

# === SURFACE VIEW ===
func _draw_surface():
	var star := GameData.galaxy[GameData.current_star]
	var planet := star.planets[GameData.current_planet]
	
	# Terrain
	for y in range(1, GameData.MAIN_H):
		for x in range(GameData.MAIN_W - 2):
			var v := GameData.get_terrain(x, y, planet.seed, planet.type)
			var c := ord('.')
			var col := GameData.COLORS.white
			
			match planet.type:
				GameData.WorldType.WATER:
					col = GameData.COLORS.teal if v > 0.6 else GameData.COLORS.blue
					c = GameData.CP437_APPROX if v > 0.7 else ord('-') if v > 0.4 else ord('.')
				GameData.WorldType.TEMPERATE:
					if v < 0.3:
						col = GameData.COLORS.blue
						c = GameData.CP437_APPROX
					elif v > 0.8:
						col = GameData.COLORS.white
						c = ord('^')
					elif v > 0.6:
						col = GameData.COLORS.dark_gray
						c = ord('^')
					else:
						col = GameData.COLORS.green if v > 0.45 else GameData.COLORS.lime
						c = ord('Y') if v > 0.5 else ord('"')
				GameData.WorldType.LUSH:
					if v < 0.4:
						col = GameData.COLORS.blue
						c = GameData.CP437_APPROX
					elif v > 0.85:
						col = GameData.COLORS.lime
						c = ord('T')
					else:
						col = GameData.COLORS.green
						c = ord('Y') if v > 0.5 else ord('"')
				GameData.WorldType.DESERT:
					col = GameData.COLORS.orange if v > 0.7 else GameData.COLORS.yellow
					c = ord('^') if v > 0.8 else GameData.CP437_APPROX if v > 0.5 else ord('.')
				GameData.WorldType.ROCK:
					col = GameData.COLORS.dark_gray if v > 0.6 else GameData.COLORS.brown
					c = ord('^') if v > 0.7 else GameData.CP437_SHADE_MED if v > 0.5 else GameData.CP437_SHADE_LIGHT if v > 0.3 else ord('.')
				GameData.WorldType.ICE:
					col = GameData.COLORS.white if v > 0.5 else GameData.COLORS.cyan
					c = ord('^') if v > 0.7 else ord('*') if v > 0.4 else ord('.')
				GameData.WorldType.GAS:
					var band := (y + int(v * 3)) % 5
					match band:
						0: col = GameData.COLORS.orange
						1: col = GameData.COLORS.red
						2: col = GameData.COLORS.yellow
						3: col = GameData.COLORS.orange
						_: col = GameData.COLORS.brown
					if v > 0.85:
						col = GameData.COLORS.red
						c = GameData.CP437_THETA
					elif v > 0.7:
						c = ord('@')
					elif v > 0.4:
						c = ord('=')
					else:
						c = ord('-')
				GameData.WorldType.DEAD:
					col = GameData.COLORS.dark_gray
					c = ord('O') if v > 0.7 else ord('o') if v > 0.4 else ord('.')
				GameData.WorldType.VOLCANIC:
					if v > 0.75:
						col = GameData.COLORS.red
						c = GameData.CP437_SHADE_DARK
					elif v > 0.5:
						col = GameData.COLORS.orange
						c = ord('^')
					else:
						col = GameData.COLORS.brown
						c = GameData.CP437_SHADE_LIGHT if v > 0.3 else ord('.')
				GameData.WorldType.TOXIC:
					col = GameData.COLORS.teal if v > 0.5 else GameData.COLORS.green
					c = ord('@') if v > 0.6 else GameData.CP437_APPROX if v > 0.3 else ord('.')
			
			terminal.set_char(GameData.MAIN_X + x + 1, y, c, col)
	
	# Buildings overlay
	if planet.colonized:
		for i in range(planet.buildings.size()):
			var btype := planet.buildings[i]
			var bdata := GameData.BUILDINGS[btype]
			var bx := GameData.MAIN_X + planet.building_x[i]
			var by := planet.building_y[i]
			
			for row in range(3):
				terminal.print_string(bx, by + row, bdata.model[row], bdata.color)
			terminal.print_string(bx, by + 3, "[%d]" % (i + 1), GameData.COLORS.white)
		
		# Armies
		if planet.armies > 0:
			terminal.print_string(GameData.MAIN_X + 3, GameData.MAIN_H - 3, "ARMIES: %d" % planet.armies, GameData.player.color)
			for a in range(min(planet.armies, 10)):
				terminal.set_char(GameData.MAIN_X + 3 + a * 2, GameData.MAIN_H - 2, ord('^'), GameData.player.color)
	
	# Right panel
	terminal.draw_box(GameData.RIGHT_X, 0, GameData.SCREEN_H, GameData.RIGHT_PANEL, GameData.COLORS.light_gray)
	terminal.print_string(GameData.RIGHT_X + 1, 1, planet.name.left(16), GameData.COLORS.cyan)
	terminal.print_string(GameData.RIGHT_X + 1, 3, GameData.get_world_name(planet.type), GameData.COLORS.white)
	terminal.print_string(GameData.RIGHT_X + 1, 4, "Pop: %d M" % planet.population, GameData.COLORS.white)
	
	if planet.colonized:
		if planet.armies > 0:
			terminal.print_string(GameData.RIGHT_X + 1, 6, "Armies: %d" % planet.armies, GameData.COLORS.red)
		if planet.defense_bonus > 0:
			terminal.print_string(GameData.RIGHT_X + 1, 7, "Defense: +%d%%" % planet.defense_bonus, GameData.COLORS.yellow)
		terminal.print_string(GameData.RIGHT_X + 1, GameData.SCREEN_H - 3, "[C] Manage", GameData.COLORS.green)

# === COLONY VIEW ===
func _draw_colony():
	var star := GameData.galaxy[GameData.current_star]
	var planet := star.planets[GameData.current_planet]
	
	terminal.print_string(GameData.MAIN_X + 2, 2, "COLONY: " + planet.name, GameData.player.color)
	terminal.print_string(GameData.MAIN_X + 2, 4, "Population: %d M" % planet.population, GameData.COLORS.white)
	terminal.print_string(GameData.MAIN_X + 2, 5, "Buildings: %d/8" % planet.buildings.size(), GameData.COLORS.white)
	
	if planet.mineral != GameData.ResourceType.NONE:
		terminal.print_string(GameData.MAIN_X + 2, 6, "Mineral: %s (%d)" % [GameData.get_resource_name(planet.mineral), planet.mineral_amount], GameData.COLORS.orange)
	
	terminal.print_string(GameData.MAIN_X + 2, 7, "Food Stock: %d" % planet.food_stockpile, GameData.COLORS.white)
	
	if planet.armies > 0 or planet.defense_bonus > 0:
		terminal.print_string(GameData.MAIN_X + 2, 8, "Armies: %d  Defense: +%d%%" % [planet.armies, planet.defense_bonus], GameData.COLORS.red)
	
	# Draw building grid
	terminal.print_string(GameData.MAIN_X + 2, 10, "STRUCTURES:", GameData.COLORS.white)
	for i in range(8):
		var bx := GameData.MAIN_X + 4 + (i % 4) * 13
		var by := 12 + (i / 4) * 5
		
		if i < planet.buildings.size():
			var btype := planet.buildings[i]
			var bdata := GameData.BUILDINGS[btype]
			for row in range(3):
				terminal.print_string(bx, by + row, bdata.model[row], bdata.color)
			terminal.print_string(bx, by + 3, "[%d]" % (i + 1), GameData.COLORS.white)
		else:
			terminal.print_string(bx, by, "   ", GameData.COLORS.dark_gray)
			terminal.print_string(bx, by + 1, " . ", GameData.COLORS.dark_gray)
			terminal.print_string(bx, by + 2, "   ", GameData.COLORS.dark_gray)
			terminal.print_string(bx, by + 3, "[%d]" % (i + 1), GameData.COLORS.dark_gray)
	
	# Build menu
	if GameData.build_menu_open:
		_draw_build_menu()
	elif GameData.demolish_menu_open:
		_draw_demolish_menu(planet)
	else:
		terminal.print_string(GameData.MAIN_X + 2, 23, "[B] Build  [D] Demolish", GameData.COLORS.green)
		terminal.print_string(GameData.MAIN_X + 2, 24, "[S] Ship   [A] Train Army", GameData.COLORS.green)
		terminal.print_string(GameData.MAIN_X + 2, 25, "[TAB] Return", GameData.COLORS.green)
	
	_draw_right_panel_colony(planet)

func _draw_build_menu():
	terminal.draw_box(GameData.MAIN_X + 8, 22, 12, 40, GameData.COLORS.white)
	terminal.print_string(GameData.MAIN_X + 10, 23, "BUILD MENU", GameData.COLORS.white)
	
	# Buildable types (1-6, skip NONE and CITY)
	var buildable := [
		GameData.BuildingType.MINE,
		GameData.BuildingType.FARM,
		GameData.BuildingType.FACTORY,
		GameData.BuildingType.LAB,
		GameData.BuildingType.SHIPYARD,
		GameData.BuildingType.FORTRESS
	]
	
	for i in range(6):
		var bdata := GameData.BUILDINGS[buildable[i]]
		var fg := GameData.COLORS.white
		var bg := GameData.COLORS.black
		if i == GameData.build_selection:
			bg = GameData.COLORS.dark_gray
		terminal.print_string(GameData.MAIN_X + 12, 25 + i, "%-10s %3dI %3dA" % [bdata.name, bdata.iron_cost, bdata.alloy_cost], fg, bg)
	
	terminal.print_string(GameData.MAIN_X + 10, 32, "[ENTER] Build [ESC] Cancel", GameData.COLORS.white)

func _draw_demolish_menu(planet: GameData.Planet):
	terminal.draw_box(GameData.MAIN_X + 8, 22, 12, 40, GameData.COLORS.white)
	terminal.print_string(GameData.MAIN_X + 10, 23, "DEMOLISH STRUCTURE", GameData.COLORS.red)
	
	for i in range(planet.buildings.size()):
		var bdata := GameData.BUILDINGS[planet.buildings[i]]
		var fg := GameData.COLORS.white
		var bg := GameData.COLORS.black
		if i == GameData.demolish_selection:
			bg = GameData.COLORS.dark_gray
		
		if planet.buildings[i] == GameData.BuildingType.CITY:
			terminal.print_string(GameData.MAIN_X + 12, 25 + i, "%d. %-8s [COLONY HQ]" % [i + 1, bdata.name], GameData.COLORS.dark_gray, bg)
		else:
			terminal.print_string(GameData.MAIN_X + 12, 25 + i, "%d. %-8s (%dI %dA)" % [i + 1, bdata.name, bdata.iron_cost / 4, bdata.alloy_cost / 4], fg, bg)
	
	terminal.print_string(GameData.MAIN_X + 10, 34, "[ENTER] Demolish [ESC] Cancel", GameData.COLORS.white)

func _draw_right_panel_colony(planet: GameData.Planet):
	terminal.draw_box(GameData.RIGHT_X, 0, GameData.SCREEN_H, GameData.RIGHT_PANEL, GameData.COLORS.light_gray)
	terminal.print_string(GameData.RIGHT_X + 1, 1, "COLONY INFO", GameData.COLORS.cyan)
	
	if GameData.build_menu_open:
		var buildable := [
			GameData.BuildingType.MINE, GameData.BuildingType.FARM, GameData.BuildingType.FACTORY,
			GameData.BuildingType.LAB, GameData.BuildingType.SHIPYARD, GameData.BuildingType.FORTRESS
		]
		var bdata := GameData.BUILDINGS[buildable[GameData.build_selection]]
		
		for row in range(3):
			terminal.print_string(GameData.RIGHT_X + 8, 4 + row, bdata.model[row], bdata.color)
		
		terminal.print_string(GameData.RIGHT_X + 1, 8, bdata.name, GameData.COLORS.white)
		terminal.print_string(GameData.RIGHT_X + 1, 10, bdata.desc, GameData.COLORS.white)
	elif GameData.demolish_menu_open and planet.buildings.size() > 0:
		var bdata := GameData.BUILDINGS[planet.buildings[GameData.demolish_selection]]
		terminal.print_string(GameData.RIGHT_X + 1, 4, "DESTROY:", GameData.COLORS.red)
		terminal.print_string(GameData.RIGHT_X + 1, 5, bdata.name, GameData.COLORS.white)
		terminal.print_string(GameData.RIGHT_X + 1, 7, "Salvage:", GameData.COLORS.white)
		terminal.print_string(GameData.RIGHT_X + 1, 8, " %d Iron" % (bdata.iron_cost / 4), GameData.COLORS.white)
		terminal.print_string(GameData.RIGHT_X + 1, 9, " %d Alloy" % (bdata.alloy_cost / 4), GameData.COLORS.white)
	else:
		var has_yard := false
		var has_fort := false
		for b in planet.buildings:
			if b == GameData.BuildingType.SHIPYARD:
				has_yard = true
			if b == GameData.BuildingType.FORTRESS:
				has_fort = true
		
		if has_yard:
			terminal.print_string(GameData.RIGHT_X + 1, 4, "SHIPYARD READY", GameData.COLORS.green)
			terminal.print_string(GameData.RIGHT_X + 1, 5, "150A 30C", GameData.COLORS.white)
		
		if has_fort:
			terminal.print_string(GameData.RIGHT_X + 1, 7, "FORTRESS ACTIVE", GameData.COLORS.red)
			terminal.print_string(GameData.RIGHT_X + 1, 8, "Train Army:", GameData.COLORS.white)
			terminal.print_string(GameData.RIGHT_X + 1, 9, "50I 30F 10Pop", GameData.COLORS.white)
		
		if planet.armies > 0:
			terminal.print_string(GameData.RIGHT_X + 1, 11, "GARRISON", GameData.COLORS.yellow)
			terminal.print_string(GameData.RIGHT_X + 1, 12, "%d Armies" % planet.armies, GameData.COLORS.white)
			terminal.print_string(GameData.RIGHT_X + 1, 13, "Str: %d" % (planet.armies * 100), GameData.COLORS.white)
