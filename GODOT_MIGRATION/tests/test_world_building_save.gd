extends SceneTree

const CREATIVE_IDEAS = preload("res://scripts/demon_100_creative_ideas.gd")

func _initialize() -> void:
	call_deferred("_run_world_save_test")

func _run_world_save_test() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	assert(packed != null, "main scene must load")
	var world = packed.instantiate()
	root.add_child(world)
	await process_frame
	assert(CREATIVE_IDEAS.count_ideas(world) == 100, "all 100 creative landmarks must be instantiated in the live world")
	assert(world.get_node_or_null("OneHundredCreativeLandmarks/CreativeDistrict_01_garden/MoonflowerGarden") != null, "creative garden landmark must be visible in scene tree")
	assert(world.get_node_or_null("OneHundredCreativeLandmarks/CreativeDistrict_10_mystic/MoonGate") != null, "mystic district landmark must be visible in scene tree")
	# The world must load a monumental four-sided fortress, not a house-sized keep.
	assert(world.get_node_or_null("GrandCastle_NorthCurtain") != null, "grand castle north wall must exist")
	assert(world.get_node_or_null("GrandCastle_WestCurtain") != null, "grand castle west wall must exist")
	assert(world.get_node_or_null("GrandCastle_EastCurtain") != null, "grand castle east wall must exist")
	assert(world.get_node_or_null("GrandCastle_SouthCurtain_Left") != null, "grand castle south wall must flank the gate")
	assert((world.get_node("Tavern") as Node3D).position.x < -29.0, "tavern must be outside the west curtain wall")
	assert((world.get_node("Temple") as Node3D).position.x < -29.0, "temple must be outside the west curtain wall")
	assert((world.get_node("PublicKitchen") as Node3D).position.x > 29.0, "public kitchen must be outside the east curtain wall")
	assert(world.get_node_or_null("GrandKeepUpperHall") != null, "multi-storey central keep must exist")
	assert(world.get_node_or_null("WaterfallFlow") != null, "visible waterfall must be built")
	assert(world.get_node_or_null("WaterfallPool") != null, "waterfall must feed a pool")
	assert(world.get_node_or_null("ForestSpringBasin") != null, "forest spring basin must be built")
	assert(world.get_node_or_null("ForestSpringWater") != null, "spring must contain visible water")
	assert(world.get_node_or_null("WaterfallFootbridgeDeck") != null, "water feature area must have a footbridge")
	var corner_towers := 0
	for child in world.get_children():
		if str(child.name).begins_with("GrandCornerTower_"):
			corner_towers += 1
	assert(corner_towers == 4, "grand fortress must have four tall corner towers")
	var moving_npc: Node3D
	for actor in world.units:
		if str(actor.name).begins_with("Villager_"):
			moving_npc = actor
			break
	assert(moving_npc != null, "world must spawn AI villagers")
	assert(moving_npc.has_meta("arm_nodes") and moving_npc.has_meta("leg_nodes"), "villagers must have articulated limbs for walk animation")
	var before: int = world.placed_buildings.size()
	world._on_build_house()
	assert(world.placed_buildings.size() == before + 1, "building action must register a saved structure")
	var saved_position: Vector3 = Vector3(float(world.placed_buildings[-1].get("x", 0.0)), 0.0, float(world.placed_buildings[-1].get("z", 0.0)))
	world._on_save()
	world._on_build_tower()
	assert(world.placed_buildings.size() == before + 2, "second building must be registered before load")
	world._on_load()
	assert(world.placed_buildings.size() == before + 1, "load must discard structures created after the save")
	var restored_root: Node3D = world.get_node_or_null("RestoredPlayerBuildings")
	assert(restored_root != null, "load must recreate a dedicated player-building root")
	assert(restored_root.get_child_count() == before + 1, "load must rebuild one distinct visual per saved building")
	var restored_house: Node3D = restored_root.get_child(restored_root.get_child_count() - 1) as Node3D
	assert(restored_house != null and restored_house.position.distance_to(saved_position) < 0.01, "restored structure must keep its saved position")
	world._on_build_wall()
	var wall_root: Node3D
	for child in world.get_children():
		if str(child.name).begins_with("wall_"):
			wall_root = child as Node3D
			break
	assert(wall_root != null, "wall construction must create a visible wall structure")
	assert(wall_root.get_child_count() >= 40, "fortification must include four connected sides and crenellations")
	world._on_trade()
	var caravan_found := false
	for child in world.get_children():
		if str(child.name).begins_with("TradeCaravan_"):
			caravan_found = true
			assert(child.has_meta("trade_destination"), "trade caravan must have a destination")
			break
	assert(caravan_found, "successful trade must spawn a visible traveling caravan")
	print("PASS: waterfall, spring, fortress, save/load, fortification, and trade caravan")
	world.queue_free()
	await process_frame
	quit(0)
