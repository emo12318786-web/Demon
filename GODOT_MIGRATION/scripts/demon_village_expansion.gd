extends RefCounted

const CREATIVE_IDEAS = preload("res://scripts/demon_100_creative_ideas.gd")

# Fifty concrete settlement additions. This script creates real scene nodes,
# not a text-only list of proposed ideas.
static func apply(world) -> void:
	var features := [
		["Windmill", Vector3(-38, 0, 5), Vector3(3.0, 6.0, 3.0), Color(0.48, 0.39, 0.25), "tower"],
		["Bakery", Vector3(38, 0, -4), Vector3(5.0, 2.8, 4.0), Color(0.64, 0.48, 0.30), "house"],
		["Stable", Vector3(39, 0, 13), Vector3(7.0, 2.6, 5.0), Color(0.35, 0.23, 0.14), "house"],
		["School", Vector3(-38, 0, -13), Vector3(6.0, 3.0, 4.5), Color(0.57, 0.48, 0.36), "house"],
		["Library", Vector3(-39, 0, -23), Vector3(6.0, 3.2, 4.5), Color(0.34, 0.29, 0.23), "house"],
		["Temple", Vector3(-43, 0, -37), Vector3(9.0, 4.0, 7.0), Color(0.51, 0.49, 0.42), "house"],
		["Bathhouse", Vector3(38, 0, -23), Vector3(7.0, 2.8, 5.0), Color(0.50, 0.47, 0.39), "house"],
		["TownHall", Vector3(0, 0, 15), Vector3(7.0, 3.6, 5.0), Color(0.45, 0.35, 0.25), "house"],
		["GuardPostWest", Vector3(-34, 0, 29), Vector3(2.4, 4.5, 2.4), Color(0.28, 0.29, 0.28), "tower"],
		["GuardPostEast", Vector3(34, 0, 29), Vector3(2.4, 4.5, 2.4), Color(0.28, 0.29, 0.28), "tower"],
		["ArcheryRange", Vector3(-45, 0, 18), Vector3(9.0, 0.15, 7.0), Color(0.30, 0.25, 0.17), "ground"],
		["TrainingYard", Vector3(45, 0, 25), Vector3(9.0, 0.15, 7.0), Color(0.34, 0.27, 0.18), "ground"],
		["Quarry", Vector3(-50, 0, -35), Vector3(10.0, 1.0, 8.0), Color(0.39, 0.40, 0.40), "ground"],
		["LumberCamp", Vector3(50, 0, -36), Vector3(8.0, 0.15, 7.0), Color(0.32, 0.23, 0.14), "ground"],
		["ClayPit", Vector3(-57, 0, 0), Vector3(7.0, 0.25, 6.0), Color(0.48, 0.28, 0.18), "ground"],
		["CharcoalKiln", Vector3(56, 0, 0), Vector3(3.0, 2.4, 3.0), Color(0.20, 0.19, 0.17), "cylinder"],
		["PotteryWorkshop", Vector3(-49, 0, 8), Vector3(4.5, 2.5, 4.0), Color(0.55, 0.32, 0.22), "house"],
		["Tannery", Vector3(49, 0, 8), Vector3(5.0, 2.4, 4.0), Color(0.36, 0.25, 0.16), "house"],
		["Tailor", Vector3(-47, 0, -8), Vector3(4.5, 2.6, 4.0), Color(0.45, 0.31, 0.28), "house"],
		["Brewery", Vector3(47, 0, -8), Vector3(5.0, 2.6, 4.0), Color(0.42, 0.31, 0.18), "house"],
		["Butcher", Vector3(-37, 0, 38), Vector3(4.5, 2.5, 4.0), Color(0.49, 0.35, 0.28), "house"],
		["FishSmokehouse", Vector3(37, 0, 38), Vector3(5.0, 2.4, 4.0), Color(0.39, 0.32, 0.24), "house"],
		["OrchardFloor", Vector3(-23, 0, 39), Vector3(12.0, 0.12, 9.0), Color(0.26, 0.32, 0.17), "ground"],
		["BerryGarden", Vector3(23, 0, 39), Vector3(10.0, 0.12, 8.0), Color(0.28, 0.30, 0.16), "ground"],
		["HerbGarden", Vector3(-10, 0, 42), Vector3(8.0, 0.12, 6.0), Color(0.23, 0.34, 0.19), "ground"],
		["Apiary", Vector3(10, 0, 42), Vector3(7.0, 0.12, 6.0), Color(0.32, 0.30, 0.16), "ground"],
		["ChickenCoop", Vector3(31, 0, 31), Vector3(4.0, 1.8, 3.5), Color(0.47, 0.37, 0.24), "house"],
		["PigSty", Vector3(42, 0, 34), Vector3(5.0, 1.6, 4.0), Color(0.39, 0.28, 0.22), "house"],
		["GoatPen", Vector3(-31, 0, 31), Vector3(6.0, 0.12, 5.0), Color(0.35, 0.29, 0.20), "ground"],
		["DuckPond", Vector3(0, 0, 45), Vector3(8.0, 0.18, 5.0), Color(0.15, 0.31, 0.34), "ground"],
		["Fountain", Vector3(0, 0, 20), Vector3(2.8, 1.4, 2.8), Color(0.43, 0.48, 0.48), "cylinder"],
		["StatueHero", Vector3(-5, 0, 18), Vector3(1.0, 3.5, 1.0), Color(0.52, 0.51, 0.45), "tower"],
		["Memorial", Vector3(5, 0, 18), Vector3(2.0, 2.5, 1.0), Color(0.39, 0.40, 0.38), "tower"],
		["Beacon", Vector3(0, 0, -48), Vector3(2.0, 7.0, 2.0), Color(0.30, 0.25, 0.19), "tower"],
		["Crane", Vector3(-45, 0, -30), Vector3(1.0, 5.0, 1.0), Color(0.32, 0.21, 0.12), "tower"],
		["SiegeWorkshop", Vector3(45, 0, -30), Vector3(7.0, 3.0, 5.0), Color(0.30, 0.26, 0.22), "house"],
		["DragonRoost", Vector3(0, 0, -55), Vector3(7.0, 1.0, 7.0), Color(0.24, 0.13, 0.11), "ground"],
		["CaravanStop", Vector3(42, 0, -43), Vector3(8.0, 0.12, 5.0), Color(0.36, 0.29, 0.20), "ground"],
		["PublicKitchen", Vector3(42, 0, -32), Vector3(6.0, 2.8, 4.5), Color(0.52, 0.39, 0.27), "house"],
		["FireStation", Vector3(-32, 0, -42), Vector3(5.0, 2.7, 4.0), Color(0.42, 0.22, 0.16), "house"],
		["WatchBell", Vector3(32, 0, -42), Vector3(2.2, 5.0, 2.2), Color(0.34, 0.31, 0.27), "tower"],
		["WaterWheel", Vector3(-60, 0, 20), Vector3(3.0, 3.5, 1.0), Color(0.34, 0.23, 0.13), "tower"],
		["BridgeNorth", Vector3(0, 0, 57), Vector3(12.0, 0.35, 3.0), Color(0.31, 0.22, 0.14), "ground"],
		["StoneGate", Vector3(0, 0, 32), Vector3(5.0, 4.5, 1.2), Color(0.37, 0.37, 0.35), "tower"],
		["BannerWest", Vector3(-13, 0, -24), Vector3(0.25, 4.0, 0.25), Color(0.45, 0.08, 0.07), "tower"],
		["BannerEast", Vector3(13, 0, -24), Vector3(0.25, 4.0, 0.25), Color(0.45, 0.08, 0.07), "tower"],
		["StreetLampWest", Vector3(-16, 0, 4), Vector3(0.22, 3.2, 0.22), Color(0.20, 0.18, 0.15), "tower"],
		["StreetLampEast", Vector3(16, 0, 4), Vector3(0.22, 3.2, 0.22), Color(0.20, 0.18, 0.15), "tower"],
		["PublicNoticeBoard", Vector3(-8, 0, 13), Vector3(1.5, 1.8, 0.3), Color(0.29, 0.18, 0.10), "tower"],
		["WellOutsideWall", Vector3(0, 0, 39), Vector3(2.0, 1.0, 2.0), Color(0.40, 0.41, 0.38), "cylinder"]
	]
	for item in features:
		_spawn_feature(world, str(item[0]), item[1], item[2], item[3], str(item[4]))
	# Add 100 distinct authored landmarks as real 3D nodes across themed districts.
	CREATIVE_IDEAS.apply(world)
	# Details that make the new districts legible from the camera.
	for i in range(8):
		_spawn_feature(world, "OrchardTree_%02d" % i, Vector3(-28.0 + float(i % 4) * 3.0, 0, 35.0 + float(i / 4) * 5.0), Vector3(0.7, 2.5, 0.7), Color(0.22, 0.31, 0.14), "tree")
	for i in range(6):
		_spawn_feature(world, "MarketCrate_%02d" % i, Vector3(-32.0 + float(i % 3) * 1.5, 0, -0.5 + float(i / 3) * 1.4), Vector3(0.8, 0.8, 0.8), Color(0.34, 0.22, 0.12), "box")
	for i in range(5):
		_spawn_feature(world, "TrainingDummy_%02d" % i, Vector3(42.0 + float(i) * 1.3, 0, 25.0), Vector3(0.45, 1.7, 0.45), Color(0.44, 0.29, 0.16), "tower")

static func _spawn_feature(world, feature_name: String, pos: Vector3, dims: Vector3, color: Color, kind: String) -> void:
	var root := Node3D.new()
	root.name = feature_name
	root.position = pos
	world.add_child(root)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.88
	if kind == "ground":
		var base := MeshInstance3D.new()
		var plane := BoxMesh.new()
		plane.size = dims
		base.mesh = plane
		base.position.y = dims.y * 0.5
		base.material_override = mat
		root.add_child(base)
	elif kind == "cylinder":
		var cylinder := MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.top_radius = dims.x * 0.5
		mesh.bottom_radius = dims.x * 0.5
		mesh.height = dims.y
		cylinder.mesh = mesh
		cylinder.position.y = dims.y * 0.5
		cylinder.material_override = mat
		root.add_child(cylinder)
	elif kind == "tree":
		var trunk := MeshInstance3D.new()
		var trunk_mesh := CylinderMesh.new()
		trunk_mesh.top_radius = 0.16
		trunk_mesh.bottom_radius = 0.24
		trunk_mesh.height = dims.y
		trunk.mesh = trunk_mesh
		trunk.position.y = dims.y * 0.5
		trunk.material_override = mat
		root.add_child(trunk)
		var crown := MeshInstance3D.new()
		var crown_mesh := SphereMesh.new()
		crown_mesh.radius = dims.y * 0.48
		crown_mesh.height = dims.y * 0.9
		crown.mesh = crown_mesh
		crown.position.y = dims.y * 1.15
		var leaf_mat := StandardMaterial3D.new()
		leaf_mat.albedo_color = Color(0.15, 0.29, 0.13)
		crown.material_override = leaf_mat
		root.add_child(crown)
	else:
		var body := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = dims
		body.mesh = mesh
		body.position.y = dims.y * 0.5
		body.material_override = mat
		root.add_child(body)
		if kind == "house":
			var roof := MeshInstance3D.new()
			var roof_mesh := BoxMesh.new()
			roof_mesh.size = Vector3(dims.x * 1.12, 0.45, dims.z * 1.12)
			roof.mesh = roof_mesh
			roof.position.y = dims.y + 0.22
			var roof_mat := StandardMaterial3D.new()
			roof_mat.albedo_color = Color(0.25, 0.13, 0.09)
			roof.material_override = roof_mat
			root.add_child(roof)
