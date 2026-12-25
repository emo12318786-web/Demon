extends SceneTree

func _initialize() -> void:
	call_deferred("_run_world_save_test")

func _run_world_save_test() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	assert(packed != null, "main scene must load")
	var world = packed.instantiate()
	root.add_child(world)
	await process_frame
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
	print("PASS: save/load, closed four-sided fortification, and visible trade caravan")
	world.queue_free()
	await process_frame
	quit(0)
