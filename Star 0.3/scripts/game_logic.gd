extends Node
class_name GameLogic
## Handles all game logic: production, colonization, building, combat

# === COLONIZATION ===
static func colonize() -> bool:
	var star := GameData.galaxy[GameData.current_star]
	var planet := star.planets[GameData.current_planet]
	
	if planet.colonized:
		return false
	if not GameData.can_colonize(planet.type):
		return false
	if GameData.ships_at(GameData.current_star) < 1:
		return false
	if GameData.player.food < 50:
		return false
	
	GameData.use_ship(GameData.current_star)
	planet.colonized = true
	planet.population = 100
	planet.food_stockpile = 100
	star.colonized = true
	GameData.player.food -= 50
	
	# Auto-place city at colony center
	planet.buildings.append(GameData.BuildingType.CITY)
	planet.building_x.append(GameData.MAIN_W / 2 - 2)
	planet.building_y.append(GameData.MAIN_H / 2 - 1)
	
	return true

# === BUILDING ===
static func build(building_type: int) -> bool:
	var star := GameData.galaxy[GameData.current_star]
	var planet := star.planets[GameData.current_planet]
	
	if not planet.colonized:
		return false
	if planet.buildings.size() >= GameData.MAX_BUILDINGS:
		return false
	if building_type == GameData.BuildingType.CITY:
		return false  # Cities only placed on colonization
	
	var bdata := GameData.BUILDINGS[building_type]
	if GameData.player.iron < bdata.iron_cost:
		return false
	if GameData.player.alloy < bdata.alloy_cost:
		return false
	
	# Generate random position
	var bx := 5 + randi() % (GameData.MAIN_W - 14)
	var by := 3 + randi() % (GameData.MAIN_H - 10)
	
	# Check for collision (simple)
	var attempts := 0
	while attempts < 50:
		var ok := true
		for i in range(planet.buildings.size()):
			var dx := abs(bx - planet.building_x[i])
			var dy := abs(by - planet.building_y[i])
			if dx < 5 and dy < 5:
				ok = false
				break
		if ok:
			break
		bx = 5 + randi() % (GameData.MAIN_W - 14)
		by = 3 + randi() % (GameData.MAIN_H - 10)
		attempts += 1
	
	planet.buildings.append(building_type)
	planet.building_x.append(bx)
	planet.building_y.append(by)
	
	if building_type == GameData.BuildingType.FORTRESS:
		planet.defense_bonus += 25
	
	GameData.player.iron -= bdata.iron_cost
	GameData.player.alloy -= bdata.alloy_cost
	
	return true

static func demolish(slot: int) -> bool:
	var star := GameData.galaxy[GameData.current_star]
	var planet := star.planets[GameData.current_planet]
	
	if not planet.colonized:
		return false
	if slot < 0 or slot >= planet.buildings.size():
		return false
	
	var building_type := planet.buildings[slot]
	if building_type == GameData.BuildingType.CITY:
		return false  # Cannot demolish city
	
	var bdata := GameData.BUILDINGS[building_type]
	
	# Salvage 25%
	GameData.player.iron += bdata.iron_cost / 4
	GameData.player.alloy += bdata.alloy_cost / 4
	
	if building_type == GameData.BuildingType.FORTRESS:
		planet.defense_bonus = max(0, planet.defense_bonus - 25)
	
	# Remove from arrays
	planet.buildings.remove_at(slot)
	planet.building_x.remove_at(slot)
	planet.building_y.remove_at(slot)
	
	return true

# === SHIPS ===
static func build_ship() -> bool:
	var star := GameData.galaxy[GameData.current_star]
	var planet := star.planets[GameData.current_planet]
	
	var has_yard := false
	for b in planet.buildings:
		if b == GameData.BuildingType.SHIPYARD:
			has_yard = true
			break
	
	if not has_yard:
		return false
	if GameData.player.alloy < 150:
		return false
	if GameData.player.crystal < 30:
		return false
	
	GameData.add_ship(GameData.current_star)
	GameData.player.alloy -= 150
	GameData.player.crystal -= 30
	
	return true

# === ARMIES ===
static func train_army() -> bool:
	var star := GameData.galaxy[GameData.current_star]
	var planet := star.planets[GameData.current_planet]
	
	var has_fort := false
	for b in planet.buildings:
		if b == GameData.BuildingType.FORTRESS:
			has_fort = true
			break
	
	if not has_fort:
		return false
	if GameData.player.iron < 50:
		return false
	if GameData.player.food < 30:
		return false
	if planet.population < 100:
		return false
	
	GameData.player.iron -= 50
	GameData.player.food -= 30
	planet.population -= 10
	planet.armies += 1
	GameData.player.total_armies += 1
	
	return true

# === DAILY PRODUCTION TICK ===
static func process_daily_tick() -> void:
	# Advance date
	GameData.game_day += 1
	if GameData.game_day > 30:
		GameData.game_day = 1
		GameData.game_month += 1
		if GameData.game_month > 12:
			GameData.game_month = 1
			GameData.game_year += 1
	
	# Move ships
	for ship in GameData.fleet:
		if ship.active and ship.destination != -1:
			ship.location = ship.destination
			ship.destination = -1
	
	# Process each colony
	for star in GameData.galaxy:
		for planet in star.planets:
			if not planet.colonized:
				continue
			
			var food_produced := 0
			var iron_produced := 0
			var crystal_produced := 0
			var pop_capacity := 1000  # Base
			
			for building in planet.buildings:
				match building:
					GameData.BuildingType.FARM:
						food_produced += 50
					GameData.BuildingType.MINE:
						iron_produced += 8
						crystal_produced += 1
						if planet.mineral != GameData.ResourceType.NONE and planet.mineral_amount > 0:
							planet.mineral_amount -= 1
							match planet.mineral:
								GameData.ResourceType.IRON:
									iron_produced += 5
								GameData.ResourceType.RARE_EARTH:
									iron_produced += 10
								GameData.ResourceType.CRYSTAL:
									crystal_produced += 4
								GameData.ResourceType.FUEL:
									GameData.player.fuel += 3
					GameData.BuildingType.LAB:
						GameData.player.research += 3
					GameData.BuildingType.FACTORY:
						if GameData.player.iron >= 10:
							GameData.player.iron -= 10
							GameData.player.alloy += 15
					GameData.BuildingType.CITY:
						pop_capacity += 5000
						food_produced += 100
					GameData.BuildingType.HOUSING:
						pop_capacity += 2000
			
			# Add production
			GameData.player.iron += iron_produced
			GameData.player.crystal += crystal_produced
			planet.food_stockpile += food_produced
			
			# Population consumes food
			var food_needed := max(1, planet.population / 100)
			
			if planet.food_stockpile >= food_needed:
				planet.food_stockpile -= food_needed
				# Growth if excess food and under capacity
				if planet.food_stockpile > 20 and planet.population < pop_capacity:
					var growth := 1 + planet.population / 200
					planet.population = min(pop_capacity, planet.population + growth)
			else:
				# Try global food
				var deficit := food_needed - planet.food_stockpile
				planet.food_stockpile = 0
				if GameData.player.food >= deficit:
					GameData.player.food -= deficit
				else:
					# Starvation
					planet.population = max(10, planet.population - 1 - planet.population / 200)
			
			# Transfer excess local food to global
			if planet.food_stockpile > 200:
				var transfer := planet.food_stockpile - 200
				planet.food_stockpile = 200
				GameData.player.food += transfer
