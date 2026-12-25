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
	assert(restored.quest_title() == sim.quest_title(), "active quest must persist")
	assert(restored.quest_completed == sim.quest_completed, "quest completion must persist")
	var quest_test = SIMULATION_SCRIPT.new()
	quest_test.food = 150.0
	quest_test._update_quest()
	assert(quest_test.quest_completed, "stockpile quest must complete at target")
	assert(quest_test.claim_quest_reward(), "completed quest must grant a reward")
	assert(not quest_test.quest_completed, "claiming a reward must advance the quest")
	print("PASS: simulation ticks, active system variables, save/load, quest completion and rewards. Initial population: ", initial_population)
	quit(0)
