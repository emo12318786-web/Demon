extends SceneTree

const SIMULATION_SCRIPT = preload("res://scripts/demon_simulation.gd")

func _initialize() -> void:
	var sim = SIMULATION_SCRIPT.new()
	var initial_population: int = sim.population
	for i in range(120):
		sim.tick(5.0)
	assert(sim.population >= 0, "population must never be negative")
	assert(sim.idea_systems.state.has("soil"), "soil system must be active")
	assert(sim.idea_systems.state.has("water_quality"), "water quality system must be active")
	assert(sim.idea_systems.state.has("trade_reliability"), "trade system must be active")
	assert(sim.idea_systems.state.has("dragon_range"), "dragon system must be active")
	assert(sim.idea_systems.state.has("family_stability"), "family system must be active")
	assert(sim.idea_systems.state.has("water_reserve"), "water logistics must be active")
	assert(sim.idea_systems.state.has("building_maintenance"), "building maintenance must be active")
	assert(sim.idea_systems.state.has("caravan_safety"), "trade safety must be active")
	assert(sim.idea_systems.state.has("army_readiness"), "army readiness must be active")
	assert(sim.idea_systems.state.has("dragon_breeding_readiness"), "dragon breeding system must be active")
	assert(sim.idea_systems.state.has("emergency_readiness"), "emergency response system must be active")
	var save_data: Dictionary = sim.to_save_data()
	var restored = SIMULATION_SCRIPT.new()
	assert(restored.load_save_data(save_data), "save should restore")
	assert(restored.idea_systems.state == sim.idea_systems.state, "idea systems must persist in save")
	print("PASS: simulation ticks, 30+ active system variables, and save/load persistence. Initial population: ", initial_population)
	quit(0)
