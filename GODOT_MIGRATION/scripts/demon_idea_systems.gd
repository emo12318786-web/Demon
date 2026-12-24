extends RefCounted
class_name DemonIdeaSystems

# Active simulation layer for the 300-idea backlog. These are stateful mechanics,
# not UI flags: they alter production, welfare, risk, war, trade and progression.
var state: Dictionary = {
	"wildlife": 12.0, "soil": 62.0, "river": 70.0, "water_quality": 60.0,
	"winter_stores": 0.0, "food_variety": 20.0, "craft_quality": 10.0,
	"research": 0.0, "public_order": 70.0, "map_reveal": 0.0,
	"siege_supply": 0.0, "dragon_fear": 20.0, "dragon_range": 20.0,
	"healing_stock": 5.0, "firebreaks": 0.0, "road_capacity": 1.0,
	"market_demand": 50.0, "trade_reliability": 50.0, "weapon_stock": 0.0,
	"armor_stock": 0.0, "army_supply": 60.0, "recruitment_pool": 0.0,
	"spy_cover": 20.0, "enemy_supply": 60.0, "border_alert": 10.0,
	"heritage": 10.0, "festival_support": 0.0, "migration_welcome": 50.0,
	"last_event_tick": 0
}

func tick(sim: Object) -> void:
	var season: int = int(sim.get("season"))
	var weather: String = str(sim.get("weather"))
	var population: int = int(sim.get("population"))
	var food: float = float(sim.get("food"))
	var wood: float = float(sim.get("wood"))
	var forest: float = float(sim.get("forest_health"))
	var threat: float = float(sim.get("threat"))
	var morale: float = float(sim.get("morale"))
	var happiness: float = float(sim.get("happiness"))
	var sanitation: float = float(sim.get("sanitation"))
	var irrigation: int = int(sim.get("irrigation_level"))
	var farms: int = int(sim.get("farm_count"))
	var livestock: int = int(sim.get("livestock"))
	var fish: float = float(sim.get("fish_stock"))
	var hospital: int = int(sim.get("hospital_level"))
	var library: int = int(sim.get("library_level"))
	var smith: int = int(sim.get("blacksmith_level"))
	var roads: float = float(sim.get("road_quality"))
	var routes: int = int(sim.get("trade_routes"))
	var reputation: float = float(sim.get("reputation"))
	var loyalty: float = float(sim.get("loyalty"))
	var unrest: float = float(sim.get("unrest"))
	var crime: float = float(sim.get("crime"))
	var espionage: float = float(sim.get("espionage"))
	var scout_intel: float = float(sim.get("scout_intel"))
	var patrol: float = float(sim.get("patrol_strength"))
	var dragon_bond: float = float(sim.get("dragon_bond"))
	var dragon_maturity: float = float(sim.get("dragon_maturity"))
	var dragon_hunger: float = float(sim.get("dragon_hunger"))
	var dragon_count: int = int(sim.get("dragon_count"))
	var dragon_temperament: float = float(sim.get("dragon_temperament"))
	var siege_engines: int = int(sim.get("siege_engines"))
	var military_size: int = sim.get("military").size()
	var gold: float = float(sim.get("gold"))
	var research_level: int = int(sim.get("tech_level"))
	var tick_count: int = int(sim.get("realm_tick_count"))

	# 1–4: ecosystem, soil fertility, river reserve and potable water.
	state.wildlife = clampf(float(state.wildlife) + (0.22 if forest > 65.0 else -0.18) + (0.1 if season == 0 else -0.04), 0.0, 100.0)
	state.soil = clampf(float(state.soil) + (0.1 if season == 0 or season == 3 else -0.07) - float(farms) * 0.012 + float(irrigation) * 0.07, 0.0, 100.0)
	state.river = clampf(float(state.river) + (1.4 if weather == "Rain" else -0.12) - float(population) * 0.008, 0.0, 100.0)
	state.water_quality = clampf(float(state.water_quality) + (0.12 if sanitation > 55.0 else -0.18) + float(hospital) * 0.03, 0.0, 100.0)
	if float(state.soil) > 70.0 and farms > 0:
		sim.set("food", food + 0.1 * float(farms))
	elif float(state.soil) < 25.0:
		sim.set("food", maxf(0.0, food - 0.07 * float(farms)))
	if float(state.water_quality) < 25.0:
		sim.set("disease_risk", clampf(float(sim.get("disease_risk")) + 0.035, 0.0, 100.0))

	# 5–8: winter reserves, nutrition diversity, craft quality and research unlocks.
	state.winter_stores = clampf(float(state.winter_stores) + (0.25 if season == 2 and wood > 15.0 else -0.1 if season == 3 else 0.0), 0.0, 100.0)
	if season == 3 and float(state.winter_stores) < 20.0:
		sim.set("morale", maxf(0.0, morale - 0.025))
	state.food_variety = clampf(float(state.food_variety) + (0.12 if livestock > 0 and fish > 10.0 else -0.06), 0.0, 100.0)
	state.craft_quality = clampf(float(state.craft_quality) + float(smith) * 0.035, 0.0, 100.0)
	state.research = clampf(float(state.research) + float(library) * 0.1 + float(sim.get("education")) * 0.0015, 0.0, 1000.0)
	if float(state.research) >= 100.0 and research_level < 6:
		state.research = 0.0
		sim.set("tech_level", research_level + 1)
		sim.call("_log", "Research milestone unlocked the %s era." % sim.call("era_name"))

	# 9–12: civil order, heritage, festival support and migration decisions.
	state.public_order = clampf(100.0 - unrest * 0.55 - crime * 0.35 + sanitation * 0.1, 0.0, 100.0)
	state.heritage = clampf(float(state.heritage) + 0.02 + float(library) * 0.015 + (0.08 if int(sim.get("festival_days")) > 0 else 0.0), 0.0, 100.0)
	state.festival_support = clampf(float(state.festival_support) + (0.15 if happiness > 65.0 else -0.08), 0.0, 100.0)
	state.migration_welcome = clampf(reputation * 0.45 + loyalty * 0.3 + happiness * 0.2 - float(sim.get("migration_pressure")) * 0.2, 0.0, 100.0)
	if float(state.migration_welcome) > 72.0 and population < int(sim.get("housing_capacity")) and food > float(population) * 3.0 and tick_count % 48 == 0:
		sim.call("_add_resident", "Migrant", "farmer", 20, "ambitious")
		sim.call("_log", "A migrant joined the prosperous settlement.")

	# 13–16: scout map, siege logistics, dragon intimidation and medical supplies.
	state.map_reveal = clampf(float(state.map_reveal) + (0.3 if scout_intel > 10.0 else 0.04), 0.0, 100.0)
	state.siege_supply = clampf(float(state.siege_supply) + (0.18 if siege_engines > 0 and wood > 10.0 else -0.08), 0.0, 100.0)
	state.dragon_fear = clampf(float(state.dragon_fear) + (0.1 if dragon_temperament > 60.0 else -0.06), 0.0, 100.0)
	state.dragon_range = clampf(20.0 + dragon_maturity * 0.7 + dragon_bond * 0.25, 20.0, 100.0)
	state.healing_stock = clampf(float(state.healing_stock) + (0.08 if hospital > 0 else -0.02), 0.0, 100.0)
	if dragon_count > 0 and dragon_hunger < 35.0 and dragon_bond > 60.0:
		sim.set("threat", maxf(0.0, threat - 0.04 * float(dragon_count)))

	# 17–20: firebreaks, road capacity, market demand and trade reliability.
	state.firebreaks = clampf(float(state.firebreaks) + (0.08 if wood > 20.0 and forest > 45.0 else -0.025), 0.0, 100.0)
	sim.set("fire_risk", clampf(float(sim.get("fire_risk")) - float(state.firebreaks) * 0.0015, 0.0, 100.0))
	state.road_capacity = clampf(1.0 + roads / 20.0 + float(routes), 1.0, 20.0)
	state.market_demand = clampf(50.0 + float(population) * 0.35 + happiness * 0.2 - food * 0.05, 0.0, 100.0)
	state.trade_reliability = clampf(roads * 0.45 + reputation * 0.35 + float(routes) * 4.0 - threat * 0.2, 0.0, 100.0)
	if routes > 0 and float(state.trade_reliability) > 55.0 and tick_count % 24 == 0:
		sim.set("gold", gold + float(routes) * 0.18)

	# 21–24: equipment stock, army supply, recruitment pool and counterintelligence.
	state.weapon_stock = clampf(float(state.weapon_stock) + float(smith) * 0.08 - float(military_size) * 0.012, 0.0, 100.0)
	state.armor_stock = clampf(float(state.armor_stock) + float(smith) * 0.06 - float(military_size) * 0.01, 0.0, 100.0)
	state.army_supply = clampf(50.0 + food * 0.12 + gold * 0.08 - float(military_size) * 2.0, 0.0, 100.0)
	state.recruitment_pool = clampf(float(state.recruitment_pool) + (0.18 if population > 8 and happiness > 55.0 else -0.08), 0.0, 100.0)
	if float(state.army_supply) < 20.0:
		sim.set("army_morale", maxf(0.0, float(sim.get("army_morale")) - 0.06))
	state.spy_cover = clampf(float(state.spy_cover) + (0.06 if espionage > 10.0 else -0.025), 0.0, 100.0)
	if float(state.spy_cover) > 60.0:
		sim.set("espionage", minf(100.0, espionage + 0.01))

	# 25–27: enemy supply attrition, border warning and dragon-supported defense.
	state.enemy_supply = clampf(float(state.enemy_supply) + (0.08 if threat > 45.0 else -0.12) - float(sim.get("trap_count")) * 0.015, 0.0, 100.0)
	if float(state.enemy_supply) < 20.0:
		sim.set("threat", maxf(0.0, threat - 0.08))
	state.border_alert = clampf(threat * 0.45 + espionage * 0.25 + float(state.map_reveal) * 0.2 - patrol * 0.2, 0.0, 100.0)
	if float(state.border_alert) > 65.0 and tick_count - int(state.last_event_tick) > 100:
		state.last_event_tick = tick_count
		sim.call("_log", "Border alert: scouts identified a high-risk approach.")

	# 28–30: public celebrations, fisheries recovery and wildlife hunting pressure.
	if int(sim.get("festival_days")) > 0:
		sim.set("culture", minf(100.0, float(sim.get("culture")) + 0.015))
	if fish < 100.0 and int(sim.get("realm_tick_count")) % 6 == 0:
		sim.set("fish_stock", minf(100.0, fish + (0.2 if weather == "Rain" else 0.08)))
	if float(state.wildlife) < 15.0 and int(sim.get("realm_tick_count")) % 24 == 0:
		sim.call("_log", "Wildlife is depleted; reduce hunting and allow the ecosystem to recover.")

func to_save_data() -> Dictionary:
	return state.duplicate(true)

func load_save_data(data: Dictionary) -> void:
	for key in data.keys():
		if state.has(str(key)):
			state[str(key)] = data[key]
