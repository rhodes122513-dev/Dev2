extends Node
class_name GalaxyGenerator
## Generates the galaxy, stars, planets, and initializes game state

static func generate_galaxy() -> void:
	GameData.galaxy.clear()
	GameData.fleet.clear()
	
	# Initialize fleet
	for i in range(GameData.MAX_SHIPS):
		var ship := GameData.Ship.new()
		GameData.fleet.append(ship)
	
	# Generate stars
	for i in range(GameData.MAX_STARS):
		var star := GameData.Star.new()
		star.id = i
		
		# Find valid position (not too close to other stars)
		var ok := false
		while not ok:
			ok = true
			star.x = 3 + randi() % (GameData.MAIN_W - 6)
			star.y = 2 + randi() % (GameData.MAIN_H - 4)
			
			for j in range(i):
				var other := GameData.galaxy[j]
				var dx := star.x - other.x
				var dy := star.y - other.y
				if dx * dx + dy * dy < 12:
					ok = false
					break
		
		star.type = randi() % 3
		star.name = GameData.generate_star_name(randi())
		star.colonized = false
		
		# Generate planets
		var num_planets := 2 + randi() % 6
		for pi in range(num_planets):
			var planet := generate_planet(star.name, pi)
			star.planets.append(planet)
		
		GameData.galaxy.append(star)
	
	# Initialize Sol system at center
	GameData.home_star = 0
	GameData.galaxy[0].x = GameData.MAIN_W / 2
	GameData.galaxy[0].y = GameData.MAIN_H / 2
	_init_sol(GameData.galaxy[0])
	
	GameData.current_star = GameData.home_star
	
	# First ship at home
	GameData.fleet[0].active = true
	GameData.fleet[0].location = GameData.home_star
	GameData.fleet[0].destination = -1

static func generate_planet(star_name: String, index: int) -> GameData.Planet:
	var planet := GameData.Planet.new()
	planet.type = randi() % 10
	planet.seed = randi()
	planet.colonized = false
	planet.population = 0
	planet.food_stockpile = 0
	planet.armies = 0
	planet.defense_bonus = 0
	planet.mineral = _random_mineral(planet.type)
	planet.mineral_amount = 30 + randi() % 120 if planet.mineral != GameData.ResourceType.NONE else 0
	planet.name = "%s %c" % [star_name, char(ord('b') + index)]
	
	# Generate moons
	var num_moons := 0
	if planet.type == GameData.WorldType.GAS:
		num_moons = randi() % (GameData.MAX_MOONS + 1)
	elif randi() % 100 < 30:
		num_moons = 1
	
	for m in range(num_moons):
		var moon := GameData.Moon.new()
		moon.type = GameData.WorldType.ICE if randi() % 2 == 0 else GameData.WorldType.DEAD
		moon.seed = randi()
		planet.moons.append(moon)
	
	return planet

static func _random_mineral(world_type: int) -> int:
	var r := randi() % 100
	match world_type:
		GameData.WorldType.ROCK, GameData.WorldType.DEAD:
			if r < 40: return GameData.ResourceType.IRON
			elif r < 60: return GameData.ResourceType.RARE_EARTH
		GameData.WorldType.ICE:
			if r < 30: return GameData.ResourceType.CRYSTAL
			elif r < 50: return GameData.ResourceType.FUEL
		GameData.WorldType.VOLCANIC:
			if r < 50: return GameData.ResourceType.RARE_EARTH
			elif r < 70: return GameData.ResourceType.IRON
		GameData.WorldType.DESERT:
			if r < 25: return GameData.ResourceType.IRON
	return GameData.ResourceType.NONE

static func _init_sol(star: GameData.Star) -> void:
	star.name = "Sol"
	star.type = GameData.StarType.G_TYPE
	star.colonized = true
	star.planets.clear()
	
	var names := ["Mercury", "Venus", "Earth", "Mars", "Jupiter", "Saturn", "Uranus", "Neptune"]
	var types := [
		GameData.WorldType.ROCK, GameData.WorldType.TOXIC, GameData.WorldType.TEMPERATE,
		GameData.WorldType.DESERT, GameData.WorldType.GAS, GameData.WorldType.GAS,
		GameData.WorldType.ICE, GameData.WorldType.ICE
	]
	var moon_counts := [0, 0, 1, 2, 3, 3, 2, 1]
	
	for i in range(8):
		var planet := GameData.Planet.new()
		planet.name = names[i]
		planet.type = types[i]
		planet.seed = 1000 + i
		planet.population = 8000 if i == 2 else 0  # Earth populated
		planet.colonized = i == 2
		planet.food_stockpile = 100 if i == 2 else 0
		planet.mineral = GameData.ResourceType.IRON if i == 2 else _random_mineral(planet.type)
		planet.mineral_amount = 50 + randi() % 100
		
		# Earth starts with buildings
		if i == 2:
			planet.buildings = [
				GameData.BuildingType.CITY,
				GameData.BuildingType.FARM,
				GameData.BuildingType.MINE,
				GameData.BuildingType.SHIPYARD
			]
			planet.building_x = [GameData.MAIN_W / 2 - 2, 10, 25, 40]
			planet.building_y = [GameData.MAIN_H / 2 - 1, 8, 12, 10]
		
		# Generate moons
		for m in range(moon_counts[i]):
			var moon := GameData.Moon.new()
			moon.type = GameData.WorldType.ICE if randi() % 2 == 0 else GameData.WorldType.DEAD
			moon.seed = randi()
			planet.moons.append(moon)
		
		star.planets.append(planet)

static func init_abyssal(star: GameData.Star) -> void:
	star.name = "Depth Prime"
	star.type = GameData.StarType.RED_GIANT
	star.colonized = true
	star.planets.clear()
	
	var names := ["Scorched", "Abyssia", "Frost Drift", "Deep Moon", "Outer Shell"]
	var types := [
		GameData.WorldType.VOLCANIC, GameData.WorldType.WATER, GameData.WorldType.ICE,
		GameData.WorldType.DEAD, GameData.WorldType.ROCK
	]
	
	for i in range(5):
		var planet := GameData.Planet.new()
		planet.name = names[i]
		planet.type = types[i]
		planet.seed = 2000 + i
		planet.population = 5000 if i == 1 else 0  # Abyssia populated
		planet.colonized = i == 1
		planet.food_stockpile = 100 if i == 1 else 0
		planet.mineral = GameData.ResourceType.CRYSTAL if i == 1 else _random_mineral(planet.type)
		planet.mineral_amount = 80 + randi() % 100
		
		# Abyssia starts with buildings
		if i == 1:
			planet.buildings = [
				GameData.BuildingType.CITY,
				GameData.BuildingType.FARM,
				GameData.BuildingType.MINE,
				GameData.BuildingType.SHIPYARD
			]
			planet.building_x = [GameData.MAIN_W / 2 - 2, 10, 25, 40]
			planet.building_y = [GameData.MAIN_H / 2 - 1, 8, 12, 10]
		
		# Generate moons
		var num_moons := 2 if i == 1 else randi() % 2
		for m in range(num_moons):
			var moon := GameData.Moon.new()
			moon.type = GameData.WorldType.ICE
			moon.seed = randi()
			planet.moons.append(moon)
		
		star.planets.append(planet)
