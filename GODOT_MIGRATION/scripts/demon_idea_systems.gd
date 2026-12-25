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
	"last_event_tick": 0,
	"drought_pressure": 0.0, "flood_pressure": 0.0, "soil_exhaustion": 0.0,
	"food_security": 65.0, "housing_pressure": 0.0, "labor_efficiency": 50.0,
	"worker_fatigue": 0.0, "medical_capacity": 10.0, "disease_containment": 50.0,
	"fire_response": 10.0, "wall_integrity": 80.0, "siege_readiness": 0.0,
	"scout_coverage": 0.0, "enemy_morale": 50.0, "diplomatic_trust": 50.0,
	"tax_burden": 10.0, "public_services": 20.0, "craft_demand": 50.0,
	"innovation": 0.0, "dragon_fitness": 50.0, "dragon_nesting_safety": 50.0,
	"wildfire_pressure": 0.0, "river_floodplain": 60.0, "fishery_health": 50.0,
	"livestock_health": 70.0, "road_wear": 0.0, "supply_chain": 50.0,
	"realm_resilience": 50.0,
	"replanting_progress": 0.0, "forest_recovery": 50.0, "erosion": 10.0,
	"wildlife_recovery": 50.0, "firebreak_effectiveness": 0.0, "harvest_stability": 50.0,
	"family_stability": 60.0, "birth_readiness": 0.0, "child_welfare": 60.0,
	"food_spoilage": 0.0, "water_demand": 0.0, "water_reserve": 80.0,
	"building_maintenance": 70.0, "construction_capacity": 1.0, "repair_backlog": 0.0,
	"caravan_safety": 50.0, "caravan_profit": 0.0, "trade_disruption": 0.0,
	"guard_coverage": 0.0, "army_readiness": 50.0, "weapon_effectiveness": 10.0,
	"armor_effectiveness": 10.0, "siege_defense": 10.0, "enemy_intelligence": 0.0,
	"dragon_breeding_readiness": 0.0, "egg_incubation": 0.0, "dragon_recovery": 50.0,
	"citizen_trust": 60.0, "job_match": 50.0, "workplace_safety": 60.0,
	"resource_waste": 0.0, "winter_risk": 0.0, "settlement_growth": 0.0,
	"emergency_readiness": 20.0, "long_term_planning": 10.0,
	"guild_knowledge": 0.0, "council_influence": 0.0, "rumor_pressure": 0.0,
	"community_projects": 0.0, "resident_skill_average": 0.0,
	"community_bonds": 50.0, "family_conflict": 0.0, "social_events": 0.0,
	"housing_quality": 0.0,
	"food_distribution": 0.0,
	"water_access": 0.0,
	"medical_triage": 0.0,
	"school_access": 0.0,
	"apprenticeship": 0.0,
	"craft_specialization": 0.0,
	"market_prices": 0.0,
	"merchant_competition": 0.0,
	"caravan_protection": 0.0,
	"road_patrols": 0.0,
	"bridge_condition": 0.0,
	"granary_rotation": 0.0,
	"seed_reserves": 0.0,
	"animal_breeding": 0.0,
	"pasture_quality": 0.0,
	"fishing_pressure": 0.0,
	"hunting_pressure": 0.0,
	"forest_patrols": 0.0,
	"fire_watch": 0.0,
	"well_reliability": 0.0,
	"waste_management": 0.0,
	"plague_alertness": 0.0,
	"healer_training": 0.0,
	"child_safety": 0.0,
	"elder_support": 0.0,
	"citizen_volunteers": 0.0,
	"disaster_drills": 0.0,
	"evacuation_readiness": 0.0,
	"watchtower_network": 0.0,
	"archer_training": 0.0,
	"shield_wall_discipline": 0.0,
	"siege_engineering": 0.0,
	"scout_routes": 0.0,
	"spy_detection": 0.0,
	"border_forts": 0.0,
	"prison_reform": 0.0,
	"justice_fairness": 0.0,
	"tax_compliance": 0.0,
	"guild_competition": 0.0,
	"craft_exports": 0.0,
	"festival_economy": 0.0,
	"cultural_identity": 0.0,
	"research_exchange": 0.0,
	"mapmaking": 0.0,
	"dragon_training_quality": 0.0,
	"dragon_feed_reserve": 0.0,
	"dragon_patrol_coverage": 0.0,
	"dragon_nest_protection": 0.0,
	"realm_cohesion": 0.0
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

	# New Godot-only mechanics: forest recovery, erosion and resilient harvests.
	# These systems use the Godot simulation state and are saved with the idea-system dictionary.
	var moisture: float = float(sim.get("soil_moisture"))
	var wildfire: float = float(sim.get("wildfire_risk"))
	var living_woodcutters: int = 0
	for resident in sim.get("people"):
		if bool(resident.get("alive", true)) and str(resident.get("job", "")) == "woodcutter":
			living_woodcutters += 1
	state.erosion = clampf(float(state.erosion) + (0.25 if farms > 2 and irrigation == 0 else -0.15 if irrigation > 0 or season == 0 else 0.02), 0.0, 100.0)
	state.firebreak_effectiveness = clampf(float(state.firebreaks) * 0.45 + float(state.fire_response) * 0.35 + patrol * 0.2, 0.0, 100.0)
	state.forest_recovery = clampf(45.0 + moisture * 0.35 + float(state.wildlife) * 0.2 - float(state.erosion) * 0.25 - float(state.wildfire_pressure) * 0.2, 0.0, 100.0)
	state.wildlife_recovery = clampf(float(state.wildlife) + (0.35 if forest > 55.0 and living_woodcutters < 4 else -0.25 if living_woodcutters >= 4 or forest < 25.0 else 0.05), 0.0, 100.0)
	state.harvest_stability = clampf(55.0 + moisture * 0.25 + float(state.soil) * 0.2 + float(irrigation) * 3.0 - float(state.erosion) * 0.3 - float(state.drought_pressure) * 0.2, 0.0, 100.0)
	if tick_count % 24 == 0:
		# Replanting is an automatic worker task when forest health falls; no UI flag alone.
		if forest < 65.0 and living_woodcutters >= 1 and wood >= 2.0 and moisture >= 20.0:
			state.replanting_progress = clampf(float(state.replanting_progress) + float(living_woodcutters) * 1.5 + float(state.forest_recovery) * 0.025, 0.0, 100.0)
		if float(state.replanting_progress) >= 20.0:
			sim.set("wood", maxf(0.0, float(sim.get("wood")) - 2.0))
			sim.set("forest_health", minf(100.0, float(sim.get("forest_health")) + 2.0))
			state.replanting_progress = 0.0
			sim.call("_log", "Forest stewards replanted trees; forest health recovered by 2.")
		if float(state.erosion) > 65.0:
			sim.set("food", maxf(0.0, float(sim.get("food")) - float(farms) * 0.15))
			sim.call("_log", "Soil erosion reduced harvest; irrigation and seasonal recovery can help.")
		if wildfire > 40.0 and float(state.firebreak_effectiveness) > 65.0:
			sim.set("wildfire_risk", maxf(0.0, wildfire - 2.0))
		if float(state.wildlife_recovery) > 0.0:
			state.wildlife = clampf(float(state.wildlife) + (0.15 if forest > 60.0 else -0.1), 0.0, 100.0)

	# 31–60: additional coupled systems with persistent, consequential state.
	# These values are updated every simulation tick and are included in saves.
	state.drought_pressure = clampf(float(state.drought_pressure) + (0.28 if weather == "Clear" and season == 1 else -0.22 if weather == "Rain" else -0.02), 0.0, 100.0)
	state.flood_pressure = clampf(float(state.flood_pressure) + (0.7 if weather == "Storm" else -0.16 if weather != "Rain" else 0.12), 0.0, 100.0)
	state.soil_exhaustion = clampf(float(state.soil_exhaustion) + float(farms) * 0.025 - float(irrigation) * 0.09 - (0.1 if season == 0 else 0.0), 0.0, 100.0)
	state.food_security = clampf(50.0 + food / maxf(1.0, float(population)) * 4.0 + float(state.food_variety) * 0.2 - float(state.drought_pressure) * 0.25, 0.0, 100.0)
	state.housing_pressure = clampf(float(population - int(sim.get("housing_capacity"))) * 8.0 + float(sim.get("migration_pressure")) * 0.35, 0.0, 100.0)
	state.labor_efficiency = clampf(45.0 + happiness * 0.25 + float(state.craft_quality) * 0.2 - float(state.worker_fatigue) * 0.3, 0.0, 100.0)
	state.worker_fatigue = clampf(float(state.worker_fatigue) + (0.12 if population > 0 else -0.2) - happiness * 0.002, 0.0, 100.0)
	state.medical_capacity = clampf(10.0 + hospital * 12.0 + float(state.healing_stock) * 0.3, 0.0, 100.0)
	state.disease_containment = clampf(100.0 - float(sim.get("disease_risk")) + float(state.medical_capacity) * 0.35 + sanitation * 0.15, 0.0, 100.0)
	state.fire_response = clampf(float(sim.get("law_level")) * 8.0 + float(state.firebreaks) * 0.35 + float(sim.get("patrol_strength")) * 0.2, 0.0, 100.0)
	state.wall_integrity = clampf(100.0 - float(sim.get("siege_damage")) + float(sim.get("fortification")) * 0.25, 0.0, 100.0)
	state.siege_readiness = clampf(float(state.siege_supply) * 0.45 + float(state.weapon_stock) * 0.3 + float(state.army_supply) * 0.25, 0.0, 100.0)
	state.scout_coverage = clampf(float(state.map_reveal) * 0.65 + scout_intel * 0.35, 0.0, 100.0)
	state.enemy_morale = clampf(100.0 - threat * 0.6 - float(state.enemy_supply) * 0.25 - float(state.dragon_fear) * 0.15, 0.0, 100.0)
	state.diplomatic_trust = clampf(50.0 + reputation * 0.25 + float(sim.get("treaties")) * 8.0 - threat * 0.2, 0.0, 100.0)
	state.tax_burden = clampf(float(sim.get("tax_rate")) * 2.0 + float(state.housing_pressure) * 0.15 - float(state.public_services) * 0.12, 0.0, 100.0)
	state.public_services = clampf(10.0 + sanitation * 0.25 + float(state.medical_capacity) * 0.2 + float(sim.get("library_level")) * 5.0, 0.0, 100.0)
	state.craft_demand = clampf(40.0 + float(population) * 0.5 + float(state.market_demand) * 0.35 - float(state.craft_quality) * 0.1, 0.0, 100.0)
	state.innovation = clampf(float(state.innovation) + float(state.research) * 0.001 + float(sim.get("education")) * 0.002 + float(state.craft_quality) * 0.001, 0.0, 100.0)
	state.dragon_fitness = clampf(float(sim.get("dragon_health")) - dragon_hunger * 0.35 + dragon_bond * 0.2, 0.0, 100.0)
	state.dragon_nesting_safety = clampf(35.0 + float(sim.get("has_dragon_nest")) * 35.0 + float(state.dragon_fear) * 0.2 - threat * 0.25, 0.0, 100.0)
	state.wildfire_pressure = clampf(float(sim.get("fire_risk")) + float(state.drought_pressure) * 0.35 - float(state.firebreaks) * 0.25, 0.0, 100.0)
	state.river_floodplain = clampf(float(state.river) + float(state.flood_pressure) * 0.2 - float(population) * 0.08, 0.0, 100.0)
	state.fishery_health = clampf(float(state.fishery_health) + (0.15 if fish < 80.0 else -0.12) + (0.1 if weather == "Rain" else 0.0), 0.0, 100.0)
	state.livestock_health = clampf(70.0 + float(state.food_security) * 0.2 - float(state.drought_pressure) * 0.3 - float(sim.get("disease_risk")) * 0.15, 0.0, 100.0)
	state.road_wear = clampf(float(state.road_wear) + float(routes) * 0.015 - roads * 0.001, 0.0, 100.0)
	state.supply_chain = clampf(float(state.trade_reliability) * 0.45 + float(state.road_capacity) * 2.0 + float(state.market_demand) * 0.15 - float(state.road_wear) * 0.25, 0.0, 100.0)
	state.realm_resilience = clampf(float(state.food_security) * 0.25 + float(state.public_order) * 0.2 + float(state.wall_integrity) * 0.2 + float(state.disease_containment) * 0.2 + float(state.supply_chain) * 0.15, 0.0, 100.0)
	if float(state.drought_pressure) > 75.0 and tick_count % 24 == 0:
		sim.set("food", maxf(0.0, float(sim.get("food")) - float(farms) * 0.12))
		sim.call("_log", "Drought reduced crop yield; rain or irrigation can restore the fields.")
	if float(state.flood_pressure) > 80.0 and tick_count % 24 == 0:
		sim.set("road_quality", maxf(0.0, float(sim.get("road_quality")) - 0.4))
		sim.call("_log", "Flooding damaged roads; infrastructure quality has fallen.")
	if float(state.tax_burden) > 70.0 and tick_count % 48 == 0:
		sim.set("unrest", minf(100.0, float(sim.get("unrest")) + 0.5))
	if float(state.realm_resilience) > 80.0 and tick_count % 48 == 0:
		sim.set("stability", minf(100.0, float(sim.get("stability")) + 0.2))


	# 61–90: family life, water/food logistics, construction, trade and military readiness.
	state.family_stability = clampf(45.0 + loyalty * 0.25 + happiness * 0.25 - unrest * 0.35 - float(state.housing_pressure) * 0.15, 0.0, 100.0)
	state.birth_readiness = clampf((float(sim.get("fertility")) if sim.get("fertility") != null else 50.0) * 0.45 + float(state.food_security) * 0.35 + float(state.family_stability) * 0.2 - (20.0 if float(state.disease_containment) < 25.0 else 0.0), 0.0, 100.0)
	state.child_welfare = clampf(float(state.food_security) * 0.4 + float(state.medical_capacity) * 0.25 + float(state.housing_pressure) * -0.25 + happiness * 0.1, 0.0, 100.0)
	state.food_spoilage = clampf(100.0 - float(state.winter_stores) * 0.25 - float(sim.get("granary_level")) * 8.0 + (15.0 if season == 1 else 0.0), 0.0, 100.0)
	state.water_demand = clampf(float(population) * 2.0 + float(farms) * 3.0 + float(livestock) * 0.8, 0.0, 100.0)
	state.water_reserve = clampf(float(state.river) + float(sim.get("water")) * 0.35 - float(state.water_demand) * 0.2 - float(state.drought_pressure) * 0.25, 0.0, 100.0)
	state.building_maintenance = clampf(65.0 + float(sim.get("wood")) * 0.15 + float(sim.get("stone")) * 0.2 - float(state.road_wear) * 0.2 - float(sim.get("siege_damage")) * 0.3, 0.0, 100.0)
	state.construction_capacity = clampf(1.0 + float(sim.get("tech_level")) * 0.35 + float(state.labor_efficiency) / 40.0, 1.0, 12.0)
	state.repair_backlog = clampf(float(sim.get("siege_damage")) * 0.5 + float(state.road_wear) * 0.3 + maxf(0.0, 50.0 - float(state.building_maintenance)) * 0.2, 0.0, 100.0)
	state.caravan_safety = clampf(float(state.trade_reliability) * 0.5 + float(state.scout_coverage) * 0.25 + float(state.guard_coverage) * 0.25 - threat * 0.2, 0.0, 100.0)
	state.caravan_profit = clampf(float(routes) * float(state.caravan_safety) * 0.025 + float(state.market_demand) * 0.03 - float(state.trade_disruption) * 0.2, 0.0, 100.0)
	state.trade_disruption = clampf(threat * 0.25 + float(state.road_wear) * 0.35 + float(state.flood_pressure) * 0.3 - float(state.scout_coverage) * 0.2, 0.0, 100.0)
	state.guard_coverage = clampf(float(patrol) * 0.45 + float(sim.get("military").size()) * 4.0 + float(sim.get("tower_count")) * 6.0, 0.0, 100.0)
	state.army_readiness = clampf(float(sim.get("army_morale")) * 0.3 + float(state.army_supply) * 0.3 + float(sim.get("training")) * 0.2 + float(state.weapon_stock) * 0.1 + float(state.armor_stock) * 0.1, 0.0, 100.0)
	state.weapon_effectiveness = clampf(float(sim.get("weapon_level")) * 8.0 + float(state.weapon_stock) * 0.25 + float(state.innovation) * 0.15, 0.0, 100.0)
	state.armor_effectiveness = clampf(float(sim.get("armor_level")) * 8.0 + float(state.armor_stock) * 0.25 + float(state.craft_quality) * 0.15, 0.0, 100.0)
	state.siege_defense = clampf(float(state.wall_integrity) * 0.45 + float(state.siege_readiness) * 0.2 + float(state.guard_coverage) * 0.25 + float(sim.get("trap_count")) * 2.0, 0.0, 100.0)
	state.enemy_intelligence = clampf(threat * 0.25 + float(sim.get("enemy_adaptation")) * 0.3 + float(state.enemy_supply) * 0.2 - float(state.spy_cover) * 0.25, 0.0, 100.0)
	state.dragon_breeding_readiness = clampf(float(sim.get("dragon_health")) * 0.3 + float(state.dragon_nesting_safety) * 0.35 + float(state.dragon_fitness) * 0.25 + float(dragon_bond) * 0.1, 0.0, 100.0)
	state.egg_incubation = clampf(float(sim.get("dragon_eggs")) * 18.0 + float(state.dragon_nesting_safety) * 0.35 + float(state.dragon_fitness) * 0.2, 0.0, 100.0)
	state.dragon_recovery = clampf(float(sim.get("dragon_health")) * 0.65 + (100.0 - dragon_hunger) * 0.35, 0.0, 100.0)
	state.citizen_trust = clampf(float(state.public_order) * 0.3 + loyalty * 0.25 + reputation * 0.2 + float(state.public_services) * 0.25 - float(state.tax_burden) * 0.2, 0.0, 100.0)
	state.job_match = clampf(50.0 + float(sim.get("tech_level")) * 3.0 + float(state.labor_efficiency) * 0.25 - float(state.worker_fatigue) * 0.2, 0.0, 100.0)
	state.workplace_safety = clampf(65.0 + float(sim.get("law_level")) * 3.0 + float(state.public_services) * 0.15 - float(state.fire_risk) * 0.35 - float(state.enemy_intelligence) * 0.15, 0.0, 100.0)
	state.resource_waste = clampf(float(state.food_spoilage) * 0.3 + float(state.road_wear) * 0.25 + float(state.trade_disruption) * 0.25 + float(state.worker_fatigue) * 0.2, 0.0, 100.0)
	state.winter_risk = clampf((100.0 - float(state.winter_stores)) * 0.35 + (100.0 - float(state.water_reserve)) * 0.25 + float(state.disease_risk) * 0.2 + float(state.housing_pressure) * 0.2, 0.0, 100.0)
	state.settlement_growth = clampf(float(state.birth_readiness) * 0.35 + float(state.migration_welcome) * 0.3 + float(state.child_welfare) * 0.2 + float(state.food_security) * 0.15 - float(state.housing_pressure) * 0.25, 0.0, 100.0)
	state.emergency_readiness = clampf(float(state.fire_response) * 0.25 + float(state.medical_capacity) * 0.25 + float(state.siege_defense) * 0.25 + float(state.water_reserve) * 0.25, 0.0, 100.0)
	state.long_term_planning = clampf(float(state.innovation) * 0.25 + float(state.research) * 0.15 + float(state.realm_resilience) * 0.3 + float(state.emergency_readiness) * 0.3, 0.0, 100.0)
	if tick_count % 24 == 0:
		if float(state.food_spoilage) > 65.0 and float(sim.get("food")) > 0.0:
			sim.set("food", maxf(0.0, float(sim.get("food")) - minf(1.0, float(sim.get("food")) * 0.01)))
		if float(state.water_reserve) < 20.0 and float(sim.get("water")) > 0.0:
			sim.set("water", maxf(0.0, float(sim.get("water")) - 1.0))
		if float(state.building_maintenance) < 30.0 and float(sim.get("wood")) >= 1.0 and float(sim.get("stone")) >= 1.0:
			sim.set("wood", float(sim.get("wood")) - 1.0)
			sim.set("stone", float(sim.get("stone")) - 1.0)
			sim.set("siege_damage", maxf(0.0, float(sim.get("siege_damage")) - 0.5))
			sim.call("_log", "Workers used stored materials to repair damaged defenses.")
		if routes > 0 and float(state.caravan_safety) > 60.0:
			sim.set("gold", float(sim.get("gold")) + float(routes) * 0.25)
		elif routes > 0 and float(state.caravan_safety) < 20.0:
			sim.set("gold", maxf(0.0, float(sim.get("gold")) - 0.5))
			sim.call("_log", "A dangerous trade route lost goods to raiders.")
	if tick_count % 48 == 0 and float(state.birth_readiness) > 78.0 and population < int(sim.get("housing_capacity")) and float(sim.get("food")) > float(population) * 4.0:
		var family_ready := false
		for resident in sim.get("people"):
			if bool(resident.get("alive", true)) and int(resident.get("age", 18)) >= 18 and int(resident.get("age", 18)) <= 38:
				family_ready = true
				break
		if family_ready:
			if sim.has_method("_add_resident"):
				sim.call("_add_resident", "Newborn", "farmer", 0, "curious")
				sim.call("_log", "A new child was born into a stable, well-provisioned family.")
	if tick_count % 24 == 0 and float(state.dragon_breeding_readiness) > 85.0 and int(sim.get("dragon_count")) > 0 and int(sim.get("dragon_eggs")) == 0 and bool(sim.get("has_dragon_nest")):
		sim.set("dragon_eggs", 1)
		sim.call("_log", "The dragon laid an egg in the protected nest.")


	# Fresh Godot mechanics: resident mastery, village council and rumor networks.
	# These rules change simulation outcomes rather than merely adding idea labels.
	if tick_count % 24 == 0:
		var skilled_workers := 0
		var total_skill := 0.0
		var living_residents := 0
		for resident in sim.get("people"):
			if not bool(resident.get("alive", true)):
				continue
			living_residents += 1
			var skill_level := int(resident.get("skill_level", 0))
			var skill_xp := float(resident.get("skill_xp", 0.0))
			if str(resident.get("goal", "work")) == "work":
				skill_xp += 8.0 + float(sim.get("education")) * 0.04
				if skill_xp >= 100.0:
					skill_xp -= 100.0
					skill_level = mini(10, skill_level + 1)
					sim.call("_log", "%s mastered another level of %s work." % [str(resident.get("name", "A resident")), str(resident.get("job", "general"))])
				resident["skill_xp"] = skill_xp
				resident["skill_level"] = skill_level
			total_skill += float(skill_level)
			if skill_level >= 3 and str(resident.get("goal", "work")) == "work":
				skilled_workers += 1
				match str(resident.get("job", "")):
					"farmer":
						sim.set("food", float(sim.get("food")) + 0.35)
					"woodcutter":
						sim.set("wood", float(sim.get("wood")) + 0.25)
					"miner":
						sim.set("stone", float(sim.get("stone")) + 0.2)
					"scout":
						sim.set("scout_intel", minf(100.0, float(sim.get("scout_intel")) + 0.15))
		state.resident_skill_average = total_skill / maxf(1.0, float(living_residents))
		state.guild_knowledge = clampf(float(state.guild_knowledge) + float(skilled_workers) * 0.2 + float(sim.get("library_level")) * 0.15, 0.0, 100.0)

		# A trusted council settles disputes; crime and unrest instead spread rumors.
		state.council_influence = clampf(float(sim.get("happiness")) * 0.35 + float(sim.get("loyalty")) * 0.35 + float(sim.get("library_level")) * 4.0 - float(sim.get("crime")) * 0.3, 0.0, 100.0)
		if float(state.council_influence) > 65.0 and float(sim.get("unrest")) > 0.0:
			sim.set("unrest", maxf(0.0, float(sim.get("unrest")) - 0.6))
			sim.set("loyalty", minf(100.0, float(sim.get("loyalty")) + 0.25))
			state.community_projects = clampf(float(state.community_projects) + 1.0, 0.0, 100.0)
			if int(state.community_projects) % 5 == 0 and float(sim.get("wood")) >= 2.0 and float(sim.get("food")) >= 2.0:
				sim.set("wood", float(sim.get("wood")) - 2.0)
				sim.set("food", float(sim.get("food")) - 2.0)
				sim.set("sanitation", minf(100.0, float(sim.get("sanitation")) + 2.0))
				sim.set("happiness", minf(100.0, float(sim.get("happiness")) + 1.0))
				sim.call("_log", "The village council completed a community project: public sanitation improved.")
		state.rumor_pressure = clampf(float(state.rumor_pressure) + (0.8 if float(sim.get("crime")) > 35.0 or float(sim.get("unrest")) > 50.0 else -0.5), 0.0, 100.0)
		if float(state.rumor_pressure) > 60.0:
			sim.set("stability", maxf(0.0, float(sim.get("stability")) - 0.4))
			sim.set("loyalty", maxf(0.0, float(sim.get("loyalty")) - 0.2))
			if tick_count % 120 == 0:
				sim.call("_log", "Rumors are spreading through the settlement; reduce crime and unrest to restore trust.")


	# New Godot idea: living social relationships between families and residents.
	# Families build cohesion when the settlement is safe; shortages and unrest cause conflict.
	if tick_count % 24 == 0:
		var family_sizes: Dictionary = {}
		var living_people: Array = []
		for resident in sim.get("people"):
			if not bool(resident.get("alive", true)):
				continue
			living_people.append(resident)
			var family_key := str(resident.get("family_id", resident.get("id", 0)))
			family_sizes[family_key] = int(family_sizes.get(family_key, 0)) + 1

		var family_count := family_sizes.size()
		var family_support := 0.0
		for resident in living_people:
			var family_key := str(resident.get("family_id", resident.get("id", 0)))
			var social_value := float(resident.get("social", 60.0))
			var family_size := int(family_sizes.get(family_key, 1))
			if family_size > 1:
				social_value += 0.35
				resident["memory"] = "family bonds strengthened"
			elif family_count > 1:
				social_value -= 0.05
			if food < float(population) * 1.5 or float(sim.get("unrest")) > 55.0:
				social_value -= 0.45
			elif happiness > 65.0 and float(state.public_order) > 60.0:
				social_value += 0.25
			resident["social"] = clampf(social_value, 0.0, 100.0)
			resident["mood"] = clampf(float(resident.get("mood", 60.0)) + (0.15 if social_value > 65.0 else -0.2 if social_value < 30.0 else 0.0), 0.0, 100.0)
			family_support += float(resident["social"])

		var average_social := family_support / maxf(1.0, float(living_people.size()))
		state.community_bonds = clampf(average_social * 0.65 + float(state.citizen_trust) * 0.35, 0.0, 100.0)
		state.family_conflict = clampf(float(sim.get("unrest")) * 0.45 + maxf(0.0, 45.0 - average_social) * 0.8 + (15.0 if food < float(population) * 1.5 else 0.0), 0.0, 100.0)
		if float(state.community_bonds) > 72.0:
			sim.set("morale", minf(100.0, float(sim.get("morale")) + 0.2))
			sim.set("unrest", maxf(0.0, float(sim.get("unrest")) - 0.15))
		elif float(state.family_conflict) > 65.0:
			sim.set("morale", maxf(0.0, float(sim.get("morale")) - 0.25))
			sim.set("unrest", minf(100.0, float(sim.get("unrest")) + 0.12))
			if tick_count % 120 == 0:
				state.social_events = float(state.social_events) + 1.0
				sim.call("_log", "Family tensions are rising. Improve food security and public order to calm the settlement.")


	# 50 additional Godot simulation ideas. Each indicator is tied to live world variables,
	# and selected systems feed back into resources, security, welfare and progression.
	state.housing_quality = clampf(35.0 + float(sim.get("housing_capacity")) * 1.8 - float(state.housing_pressure) * 0.35, 0.0, 100.0)
	state.food_distribution = clampf(float(state.food_security) * 0.65 + float(state.public_services) * 0.2 + float(state.winter_stores) * 0.15, 0.0, 100.0)
	state.water_access = clampf(float(state.water_reserve) * 0.65 + float(state.water_quality) * 0.35, 0.0, 100.0)
	state.medical_triage = clampf(float(state.medical_capacity) * 0.6 + float(state.disease_containment) * 0.4, 0.0, 100.0)
	state.school_access = clampf(float(sim.get("education")) * 0.6 + float(sim.get("library_level")) * 8.0, 0.0, 100.0)
	state.apprenticeship = clampf(float(state.guild_knowledge) * 0.55 + float(state.craft_quality) * 0.45, 0.0, 100.0)
	state.craft_specialization = clampf(float(state.innovation) * 0.55 + float(state.craft_quality) * 0.45, 0.0, 100.0)
	state.market_prices = clampf(50.0 + float(state.market_demand) * 0.4 - float(state.supply_chain) * 0.25, 0.0, 100.0)
	state.merchant_competition = clampf(float(sim.get("market_level")) * 12.0 + float(routes) * 5.0, 0.0, 100.0)
	state.caravan_protection = clampf(float(state.caravan_safety) * 0.7 + float(state.guard_coverage) * 0.3, 0.0, 100.0)
	state.road_patrols = clampf(patrol * 0.6 + float(state.scout_coverage) * 0.4, 0.0, 100.0)
	state.bridge_condition = clampf(float(state.building_maintenance) * 0.7 + roads * 0.3 - float(state.flood_pressure) * 0.2, 0.0, 100.0)
	state.granary_rotation = clampf(float(sim.get("granary_level")) * 14.0 + float(state.winter_stores) * 0.45 - float(state.food_spoilage) * 0.25, 0.0, 100.0)
	state.seed_reserves = clampf(float(state.winter_stores) * 0.5 + float(state.food_security) * 0.25 + float(state.harvest_stability) * 0.25, 0.0, 100.0)
	state.animal_breeding = clampf(float(state.livestock_health) * 0.7 + float(state.food_security) * 0.3 - float(state.drought_pressure) * 0.2, 0.0, 100.0)
	state.pasture_quality = clampf(float(state.soil) * 0.45 + float(state.water_reserve) * 0.35 + float(state.livestock_health) * 0.2, 0.0, 100.0)
	state.fishing_pressure = clampf(float(population) * 0.45 - float(state.fishery_health) * 0.35 + float(sim.get("harbor_level")) * 4.0, 0.0, 100.0)
	state.hunting_pressure = clampf(float(population) * 0.35 + float(sim.get("livestock")) * 1.5 - float(state.wildlife) * 0.3, 0.0, 100.0)
	state.forest_patrols = clampf(float(state.firebreak_effectiveness) * 0.55 + patrol * 0.25 + float(state.forest_recovery) * 0.2, 0.0, 100.0)
	state.fire_watch = clampf(float(state.fire_response) * 0.55 + float(state.forest_patrols) * 0.45, 0.0, 100.0)
	state.well_reliability = clampf(float(state.water_quality) * 0.5 + float(state.water_reserve) * 0.5 - float(state.drought_pressure) * 0.2, 0.0, 100.0)
	state.waste_management = clampf(sanitation * 0.65 + float(state.public_services) * 0.35, 0.0, 100.0)
	state.plague_alertness = clampf(float(state.medical_capacity) * 0.35 + sanitation * 0.35 + float(state.disease_containment) * 0.3, 0.0, 100.0)
	state.healer_training = clampf(float(state.medical_capacity) * 0.5 + float(sim.get("hospital_level")) * 10.0 + float(sim.get("education")) * 0.1, 0.0, 100.0)
	state.child_safety = clampf(float(state.child_welfare) * 0.6 + float(state.public_order) * 0.25 + float(state.housing_quality) * 0.15, 0.0, 100.0)
	state.elder_support = clampf(float(state.public_services) * 0.4 + happiness * 0.25 + float(state.community_bonds) * 0.35, 0.0, 100.0)
	state.citizen_volunteers = clampf(float(state.community_bonds) * 0.55 + float(state.public_order) * 0.25 + morale * 0.2, 0.0, 100.0)
	state.disaster_drills = clampf(float(state.emergency_readiness) * 0.6 + float(state.fire_response) * 0.4, 0.0, 100.0)
	state.evacuation_readiness = clampf(float(state.disaster_drills) * 0.55 + float(state.road_capacity) * 3.0 + float(state.public_order) * 0.2, 0.0, 100.0)
	state.watchtower_network = clampf(float(sim.get("tower_count")) * 12.0 + float(state.scout_coverage) * 0.45, 0.0, 100.0)
	state.archer_training = clampf(float(sim.get("training")) * 0.6 + float(state.weapon_effectiveness) * 0.4, 0.0, 100.0)
	state.shield_wall_discipline = clampf(float(state.army_readiness) * 0.6 + float(state.armor_effectiveness) * 0.4, 0.0, 100.0)
	state.siege_engineering = clampf(float(sim.get("siege_engines")) * 12.0 + float(state.guild_knowledge) * 0.35, 0.0, 100.0)
	state.scout_routes = clampf(float(state.map_reveal) * 0.55 + float(state.scout_coverage) * 0.45, 0.0, 100.0)
	state.spy_detection = clampf(float(sim.get("law_level")) * 10.0 + float(state.enemy_intelligence) * 0.25 + float(state.scout_coverage) * 0.35, 0.0, 100.0)
	state.border_forts = clampf(float(sim.get("fortification")) * 0.6 + float(state.guard_coverage) * 0.4, 0.0, 100.0)
	state.prison_reform = clampf(float(sim.get("law_level")) * 12.0 + float(state.public_services) * 0.25 - float(state.family_conflict) * 0.15, 0.0, 100.0)
	state.justice_fairness = clampf(float(sim.get("law_level")) * 10.0 + float(state.citizen_trust) * 0.4 - float(state.tax_burden) * 0.2, 0.0, 100.0)
	state.tax_compliance = clampf(float(state.justice_fairness) * 0.55 + loyalty * 0.3 - float(state.tax_burden) * 0.2, 0.0, 100.0)
	state.guild_competition = clampf(float(state.guild_knowledge) * 0.45 + float(state.craft_demand) * 0.35 + float(state.innovation) * 0.2, 0.0, 100.0)
	state.craft_exports = clampf(float(state.craft_specialization) * 0.4 + float(state.trade_reliability) * 0.4 + float(state.merchant_competition) * 0.2, 0.0, 100.0)
	state.festival_economy = clampf(float(state.festival_support) * 0.45 + float(state.market_demand) * 0.3 + float(state.heritage) * 0.25, 0.0, 100.0)
	state.cultural_identity = clampf(float(state.heritage) * 0.6 + float(state.community_bonds) * 0.4, 0.0, 100.0)
	state.research_exchange = clampf(float(state.research) * 0.45 + float(state.diplomatic_trust) * 0.25 + float(state.guild_knowledge) * 0.3, 0.0, 100.0)
	state.mapmaking = clampf(float(state.map_reveal) * 0.6 + float(state.research) * 0.2 + float(state.scout_coverage) * 0.2, 0.0, 100.0)
	state.dragon_training_quality = clampf(dragon_bond * 0.45 + float(state.dragon_fitness) * 0.35 + float(sim.get("training")) * 0.2, 0.0, 100.0)
	state.dragon_feed_reserve = clampf(food * 0.8 - float(dragon_count) * dragon_hunger * 0.2, 0.0, 100.0)
	state.dragon_patrol_coverage = clampf(float(state.dragon_range) * 0.55 + dragon_bond * 0.25 + float(state.dragon_fitness) * 0.2, 0.0, 100.0)
	state.dragon_nest_protection = clampf(float(state.dragon_nesting_safety) * 0.6 + float(state.border_forts) * 0.2 + float(state.dragon_training_quality) * 0.2, 0.0, 100.0)
	state.realm_cohesion = clampf(float(state.community_bonds) * 0.35 + float(state.public_order) * 0.25 + loyalty * 0.2 + float(state.cultural_identity) * 0.2, 0.0, 100.0)

	# Consequences: these systems feed back into gameplay.
	if tick_count % 24 == 0:
		if float(state.food_distribution) > 75.0 and food > float(population) * 2.0:
			sim.set("morale", minf(100.0, morale + 0.25))
		if float(state.water_access) < 25.0 and population > 0:
			sim.set("disease_risk", minf(100.0, float(sim.get("disease_risk")) + 0.3))
		if float(state.medical_triage) > 70.0:
			sim.set("disease_risk", maxf(0.0, float(sim.get("disease_risk")) - 0.15))
		if float(state.food_spoilage) > 65.0 and food > 0.0:
			sim.set("food", maxf(0.0, food - float(state.food_spoilage) * 0.01))
		if float(state.bridge_condition) < 25.0 and routes > 0:
			sim.set("trade_routes", maxi(0, routes - 1))
			sim.call("_log", "A damaged bridge disrupted one trade route.")
		if float(state.tax_compliance) < 25.0 and gold > 0.0:
			sim.set("gold", maxf(0.0, gold - 0.5))
		if float(state.realm_cohesion) > 80.0:
			sim.set("stability", minf(100.0, float(sim.get("stability")) + 0.25))
		if float(state.border_forts) > 70.0 and threat > 45.0:
			sim.set("threat", maxf(0.0, threat - 0.3))
		if float(state.dragon_patrol_coverage) > 75.0 and dragon_count > 0 and dragon_hunger < 50.0:
			sim.set("threat", maxf(0.0, float(sim.get("threat")) - 0.25))
		if float(state.citizen_volunteers) > 75.0 and float(state.fire_risk) > 35.0:
			sim.set("fire_risk", maxf(0.0, float(sim.get("fire_risk")) - 0.5))

func to_save_data() -> Dictionary:
	return state.duplicate(true)

func load_save_data(data: Dictionary) -> void:
	for key in data.keys():
		if state.has(str(key)):
			state[str(key)] = data[key]
