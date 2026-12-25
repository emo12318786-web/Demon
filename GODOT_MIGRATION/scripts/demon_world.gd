extends Node3D

# First playable migration slice. This is intentionally isolated from the shipped LibGDX app.
# World systems will be replaced/expanded incrementally after the Android export is verified.

const WORLD_SIZE := 180.0
const EXPANSION_COLUMNS := 7
const BUILDING_CELL_SPACING := 19.0
var day_time := 0.0
var selected_unit: Node3D
var status_label: Label
var event_label: Label
var faction_label: Label
var population_label: Label
var units: Array[Node3D] = []
const SIMULATION_SCRIPT = preload("res://scripts/demon_simulation.gd")
const VILLAGE_EXPANSION = preload("res://scripts/demon_village_expansion.gd")
var simulation = SIMULATION_SCRIPT.new()
var hud_elapsed := 0.0
var combat_elapsed := 0.0
var camera_pivot: Node3D
var game_camera: Camera3D
var drag_active := false
var last_pointer := Vector2.ZERO
var moved_pointer := false
var first_person_view := false
var camera_pitch := 0.0
var realm_project_cursor := 0
const REALM_PROJECTS := ["sanitation", "housing", "trade_route", "road", "fortification", "library", "hospital", "granary", "blacksmith", "market", "irrigation", "festival", "livestock", "fishing", "harbor", "law", "armor", "siege_engine", "treaty", "scouts", "spy_network", "trap", "dragon_training", "tax_relief", "raise_taxes", "artifact"]
var ruler_target := Vector3.ZERO
var sun_light: DirectionalLight3D
var construction_index: int = 0
var placed_buildings: Array[Dictionary] = []
var restored_building_root: Node3D
var build_positions: Array[Vector3] = [
	Vector3(-36, 0, 10), Vector3(36, 0, 10), Vector3(-36, 0, 22), Vector3(36, 0, 22),
	Vector3(-18, 0, 31), Vector3(18, 0, 31), Vector3(-28, 0, -34), Vector3(28, 0, -34),
	Vector3(-42, 0, -18), Vector3(42, 0, -18), Vector3(-48, 0, 12), Vector3(48, 0, 12),
	Vector3(-15, 0, 42), Vector3(15, 0, 42), Vector3(-52, 0, -30), Vector3(52, 0, -30)
]

func _ready() -> void:
	# Bring up a visible camera and HUD before generating world content.
	# If a later world-building step fails on a device, the screen is not left entirely black.
	_build_environment()
	_setup_camera()
	_build_ui()
	_build_ground()
	_build_settlement()
	VILLAGE_EXPANSION.apply(self)
	_build_forest()
	_build_water_features()
	_build_units()

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.12, 0.19, 0.29)
	sky_mat.sky_horizon_color = Color(0.72, 0.49, 0.32)
	sky_mat.ground_bottom_color = Color(0.07, 0.09, 0.08)
	sky_mat.ground_horizon_color = Color(0.28, 0.25, 0.20)
	env.sky.sky_material = sky_mat
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.52, 0.57, 0.64)
	env.ambient_light_energy = 0.65
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.environment = env
	add_child(world_env)
	sun_light = DirectionalLight3D.new()
	sun_light.name = "DynamicSun"
	sun_light.rotation_degrees = Vector3(-48, -32, 0)
	sun_light.light_energy = 1.25
	sun_light.shadow_enabled = true
	add_child(sun_light)

func _mat(color: Color, roughness := 0.9) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	return m

func _box(parent: Node3D, name: String, pos: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = name
	var mesh := BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.position = pos
	node.material_override = material
	parent.add_child(node)
	return node

func _build_ground() -> void:
	var ground := MeshInstance3D.new()
	ground.name = "Terrain"
	var plane := PlaneMesh.new()
	plane.size = Vector2(WORLD_SIZE, WORLD_SIZE)
	ground.mesh = plane
	ground.material_override = _mat(Color(0.20, 0.28, 0.18))
	ground.position.y = -0.08
	add_child(ground)
	var road_mat := _mat(Color(0.37, 0.31, 0.23))
	_box(self, "MainRoad", Vector3(0, 0.005, 4), Vector3(5.0, 0.04, 42.0), road_mat)
	_box(self, "CrossRoad", Vector3(0, 0.008, -3), Vector3(34.0, 0.045, 3.2), road_mat)

func _build_settlement() -> void:
	var stone := _mat(Color(0.43, 0.42, 0.38))
	var dark_stone := _mat(Color(0.25, 0.27, 0.28))
	var roof := _mat(Color(0.28, 0.13, 0.10))
	var wood := _mat(Color(0.35, 0.22, 0.12))
	# Replace the house-sized keep with a monumental multi-tower stone fortress.
	_build_grand_castle(stone, dark_stone, roof)
	_build_house(Vector3(-12, 0, 7), wood, roof, "Workshop")
	_build_house(Vector3(12, 0, 8), _mat(Color(0.48, 0.34, 0.20)), roof, "Farmhouse")
	_box(self, "FarmField", Vector3(17, 0.04, 16), Vector3(12, 0.08, 9), _mat(Color(0.28, 0.22, 0.12)))
	for i in range(7):
		_box(self, "CropRow", Vector3(12.5 + float(i) * 1.45, 0.14, 16), Vector3(0.25, 0.16, 7.5), _mat(Color(0.47, 0.49, 0.20)))
	_build_lived_in_district()

func _build_grand_castle(stone: Material, dark_stone: Material, roof: Material) -> void:
	# Massive outer curtain wall: four sides, with a guarded gate and walkable-looking battlements.
	const cx := 0.0
	const cz := -43.0
	const half_w := 29.0
	const half_d := 26.0
	const wall_h := 8.5
	var gate_mat := _mat(Color(0.13, 0.085, 0.055))
	_box(self, "GrandCastle_NorthCurtain", Vector3(cx, wall_h * 0.5, cz - half_d), Vector3(half_w * 2.0, wall_h, 2.4), stone)
	# Split the southern curtain to leave a real entrance beneath the gatehouse.
	_box(self, "GrandCastle_SouthCurtain_Left", Vector3(cx - 18.5, wall_h * 0.5, cz + half_d), Vector3(21.0, wall_h, 2.4), stone)
	_box(self, "GrandCastle_SouthCurtain_Right", Vector3(cx + 18.5, wall_h * 0.5, cz + half_d), Vector3(21.0, wall_h, 2.4), stone)
	_box(self, "GrandCastle_WestCurtain", Vector3(cx - half_w, wall_h * 0.5, cz), Vector3(2.4, wall_h, half_d * 2.0), stone)
	_box(self, "GrandCastle_EastCurtain", Vector3(cx + half_w, wall_h * 0.5, cz), Vector3(2.4, wall_h, half_d * 2.0), stone)
	# Tall corner towers are cylindrical and capped by steep conical roofs.
	for corner_x in [-half_w, half_w]:
		for corner_z in [cz - half_d, cz + half_d]:
			var tower := Node3D.new()
			tower.name = "GrandCornerTower_%s_%s" % [str(corner_x), str(corner_z)]
			tower.position = Vector3(corner_x, 0.0, corner_z)
			add_child(tower)
			var shaft := MeshInstance3D.new()
			var shaft_mesh := CylinderMesh.new()
			shaft_mesh.top_radius = 3.6
			shaft_mesh.bottom_radius = 4.5
			shaft_mesh.height = 15.0
			shaft.mesh = shaft_mesh
			shaft.position.y = 7.5
			shaft.material_override = dark_stone
			tower.add_child(shaft)
			var crown := MeshInstance3D.new()
			var crown_mesh := CylinderMesh.new()
			crown_mesh.top_radius = 0.15
			crown_mesh.bottom_radius = 4.2
			crown_mesh.height = 5.0
			crown.mesh = crown_mesh
			crown.position.y = 17.5
			crown.material_override = roof
			tower.add_child(crown)
			for slit in range(3):
				_box(tower, "ArrowSlit_%d" % slit, Vector3(0, 4.5 + float(slit) * 2.8, -4.43), Vector3(0.38, 1.35, 0.12), gate_mat)
	# Stone merlons line the complete curtain walls, not just the front.
	for i in range(21):
		var x := -half_w + 2.8 + float(i) * 2.6
		if absf(x) > 8.0:
			_box(self, "NorthMerlon_%02d" % i, Vector3(x, wall_h + 0.65, cz - half_d), Vector3(1.25, 1.3, 2.5), dark_stone)
			_box(self, "SouthMerlon_%02d" % i, Vector3(x, wall_h + 0.65, cz + half_d), Vector3(1.25, 1.3, 2.5), dark_stone)
	for i in range(17):
		var z := cz - half_d + 3.0 + float(i) * 3.0
		_box(self, "WestMerlon_%02d" % i, Vector3(cx - half_w, wall_h + 0.65, z), Vector3(2.5, 1.3, 1.25), dark_stone)
		_box(self, "EastMerlon_%02d" % i, Vector3(cx + half_w, wall_h + 0.65, z), Vector3(2.5, 1.3, 1.25), dark_stone)
	# Gatehouse projects out from the southern wall; twin towers flank a tall portcullis.
	_box(self, "GatehouseBase_Left", Vector3(-5.0, 3.6, cz + half_d + 1.5), Vector3(4.2, 7.2, 8.0), dark_stone)
	_box(self, "GatehouseBase_Right", Vector3(5.0, 3.6, cz + half_d + 1.5), Vector3(4.2, 7.2, 8.0), dark_stone)
	_box(self, "GatehouseArchDark", Vector3(0, 3.2, cz + half_d - 2.65), Vector3(5.8, 6.0, 0.28), gate_mat)
	_box(self, "PortcullisBeam", Vector3(0, 6.0, cz + half_d - 2.3), Vector3(6.2, 0.45, 0.35), roof)
	for bar in range(9):
		_box(self, "PortcullisBar_%d" % bar, Vector3(-2.6 + float(bar) * 0.65, 3.0, cz + half_d - 2.25), Vector3(0.12, 5.2, 0.16), roof)
	for side in [-1.0, 1.0]:
		var gate_tower := MeshInstance3D.new()
		var gate_mesh := CylinderMesh.new()
		gate_mesh.top_radius = 1.9
		gate_mesh.bottom_radius = 2.5
		gate_mesh.height = 10.5
		gate_tower.mesh = gate_mesh
		gate_tower.position = Vector3(side * 7.1, 5.25, cz + half_d + 1.5)
		gate_tower.material_override = stone
		add_child(gate_tower)
		var gate_roof := MeshInstance3D.new()
		var gate_roof_mesh := CylinderMesh.new()
		gate_roof_mesh.top_radius = 0.1
		gate_roof_mesh.bottom_radius = 2.6
		gate_roof_mesh.height = 3.4
		gate_roof.mesh = gate_roof_mesh
		gate_roof.position = Vector3(side * 7.1, 12.2, cz + half_d + 1.5)
		gate_roof.material_override = roof
		add_child(gate_roof)
	# The central keep has a broad footprint, several stories, buttresses, towers and slit windows.
	_box(self, "GrandKeepFoundation", Vector3(0, 1.2, cz - 2.0), Vector3(23.0, 2.4, 20.0), stone)
	_box(self, "GrandKeepLowerHall", Vector3(0, 7.0, cz - 2.0), Vector3(20.0, 9.2, 17.0), dark_stone)
	_box(self, "GrandKeepUpperHall", Vector3(0, 14.0, cz - 2.0), Vector3(15.0, 5.0, 13.0), stone)
	_box(self, "GrandKeepRoofDeck", Vector3(0, 17.0, cz - 2.0), Vector3(17.0, 1.0, 15.0), roof)
	for side in [-1.0, 1.0]:
		for front_back in [-1.0, 1.0]:
			var buttress := _box(self, "KeepButtress_%s_%s" % [str(side), str(front_back)], Vector3(side * 10.1, 5.0, cz - 2.0 + front_back * 7.8), Vector3(2.0, 10.0, 2.0), stone)
			buttress.rotation.z = side * 0.025
		for window_y in [5.0, 8.0, 11.0]:
			_box(self, "KeepArrowWindow_%s_%s" % [str(side), str(window_y)], Vector3(side * 5.05, window_y, cz - 10.56), Vector3(0.75, 1.6, 0.12), gate_mat)
	# Four smaller turrets on the keep roof break up the skyline.
	for side in [-1.0, 1.0]:
		for forward in [-1.0, 1.0]:
			var turret := MeshInstance3D.new()
			var turret_mesh := CylinderMesh.new()
			turret_mesh.top_radius = 1.3
			turret_mesh.bottom_radius = 1.8
			turret_mesh.height = 5.2
			turret.mesh = turret_mesh
			turret.position = Vector3(side * 7.0, 19.8, cz - 2.0 + forward * 5.5)
			turret.material_override = dark_stone
			add_child(turret)
			var turret_roof := MeshInstance3D.new()
			var turret_roof_mesh := CylinderMesh.new()
			turret_roof_mesh.top_radius = 0.08
			turret_roof_mesh.bottom_radius = 1.8
			turret_roof_mesh.height = 3.6
			turret_roof.mesh = turret_roof_mesh
			turret_roof.position = Vector3(side * 7.0, 24.2, cz - 2.0 + forward * 5.5)
			turret_roof.material_override = roof
			add_child(turret_roof)
	# Courtyard props make the fortress read as a military seat, not a single house.
	_box(self, "CastleCourtyardHall", Vector3(-15.0, 2.2, cz - 7.0), Vector3(7.0, 4.4, 6.0), stone)
	_box(self, "CastleStable", Vector3(15.0, 2.0, cz - 6.0), Vector3(8.0, 4.0, 6.0), stone)
	_box(self, "CastleArmory", Vector3(15.0, 2.0, cz + 7.0), Vector3(7.0, 4.0, 6.0), dark_stone)
	_box(self, "CastleBannerPole", Vector3(-15.0, 7.0, cz + 2.0), Vector3(0.18, 10.0, 0.18), roof)
	_box(self, "CastleBanner", Vector3(-15.0, 10.8, cz + 2.0), Vector3(2.3, 3.4, 0.16), _mat(Color(0.48, 0.035, 0.035)))
	# A long approach road visually connects the gate to the inhabited district.
	_box(self, "CastleApproachRoad", Vector3(0, 0.025, -7.0), Vector3(6.0, 0.05, 54.0), _mat(Color(0.31, 0.27, 0.22)))


func _build_lived_in_district() -> void:
	# A populated settlement: distinct homes, workplaces, public buildings and visible props.
	var plaster := _mat(Color(0.58, 0.48, 0.34))
	var timber := _mat(Color(0.29, 0.18, 0.11))
	var pale_roof := _mat(Color(0.35, 0.20, 0.13))
	var red_roof := _mat(Color(0.42, 0.16, 0.10))
	var stone := _mat(Color(0.40, 0.39, 0.34))
	var dark := _mat(Color(0.18, 0.19, 0.18))
	var door_mat := _mat(Color(0.16, 0.095, 0.055))
	var window_mat := _mat(Color(0.10, 0.18, 0.21), 0.35)
	# Residential lanes around the main road, with several visually different house types.
	var homes := [
		[Vector3(-19, 0, 7), plaster, pale_roof, "Cottage_01"],
		[Vector3(-26, 0, 13), timber, red_roof, "Cottage_02"],
		[Vector3(-19, 0, 20), _mat(Color(0.48, 0.42, 0.31)), timber, "Cottage_03"],
		[Vector3(24, 0, 7), plaster, red_roof, "Cottage_04"],
		[Vector3(28, 0, 15), _mat(Color(0.45, 0.34, 0.24)), pale_roof, "Cottage_05"],
		[Vector3(21, 0, 23), timber, red_roof, "Cottage_06"],
		[Vector3(-8, 0, 25), _mat(Color(0.55, 0.45, 0.32)), pale_roof, "Cottage_07"],
		[Vector3(8, 0, 25), plaster, timber, "Cottage_08"]
	]
	for home in homes:
		_build_house(home[0], home[1], home[2], home[3])
		var p: Vector3 = home[0]
		_box(self, home[3] + "_Door", p + Vector3(0, 0.78, -2.13), Vector3(0.72, 1.55, 0.12), door_mat)
		_box(self, home[3] + "_WindowL", p + Vector3(-1.45, 1.35, -2.16), Vector3(0.72, 0.62, 0.10), window_mat)
		_box(self, home[3] + "_WindowR", p + Vector3(1.45, 1.35, -2.16), Vector3(0.72, 0.62, 0.10), window_mat)
	# Market hall, blacksmith, granary, healer hut, tavern and a central well.
	_build_house(Vector3(-29, 0, -2), stone, dark, "MarketHall")
	_build_house(Vector3(29, 0, -2), _mat(Color(0.33, 0.30, 0.27)), red_roof, "Blacksmith")
	_build_house(Vector3(-28, 0, -12), _mat(Color(0.49, 0.39, 0.27)), pale_roof, "Granary")
	_build_house(Vector3(28, 0, -12), _mat(Color(0.50, 0.45, 0.36)), timber, "HealerHut")
	_build_house(Vector3(-20, 0, -29), _mat(Color(0.40, 0.28, 0.20)), red_roof, "Tavern")
	_box(self, "MarketCounter", Vector3(-29, 0.8, 1.0), Vector3(5.2, 0.22, 1.0), timber)
	_box(self, "MarketAwning", Vector3(-29, 2.5, 1.0), Vector3(5.8, 0.18, 2.4), red_roof)
	_box(self, "ForgeBase", Vector3(29, 0.45, 1.4), Vector3(2.4, 0.9, 2.0), dark)
	_box(self, "ForgeGlow", Vector3(29, 1.05, 0.25), Vector3(0.7, 0.55, 0.12), _mat(Color(1.0, 0.30, 0.04), 0.3))
	_box(self, "GranaryDoor", Vector3(-28, 0.8, -14.15), Vector3(1.1, 1.6, 0.12), door_mat)
	# Stone well and troughs make the central square read as a lived-in village.
	var well := _box(self, "VillageWell", Vector3(0, 0.42, 9), Vector3(2.2, 0.84, 2.2), stone)
	_box(well, "WellOpening", Vector3(0, 0.48, 0), Vector3(1.15, 0.08, 1.15), dark)
	_box(self, "WaterTrough", Vector3(5.5, 0.3, 10), Vector3(2.8, 0.6, 1.0), _mat(Color(0.24, 0.29, 0.29)))
	# Stacked logs and carts around the work yards.
	for i in range(5):
		_box(self, "LogPile_%d" % i, Vector3(-14.0 + i * 0.65, 0.35, 14.5), Vector3(1.4, 0.35, 0.42), timber)
	_box(self, "CartBed", Vector3(7, 0.55, 6), Vector3(2.0, 0.25, 1.2), timber)
	for x in [-7.8, -6.2, 6.2, 7.8]:
		var wheel := MeshInstance3D.new()
		wheel.name = "CartWheel_%s" % str(x)
		var wheel_mesh := CylinderMesh.new()
		wheel_mesh.top_radius = 0.38
		wheel_mesh.bottom_radius = 0.38
		wheel_mesh.height = 0.16
		wheel.mesh = wheel_mesh
		wheel.rotation_degrees.z = 90
		wheel.position = Vector3(x, 0.4, 6)
		wheel.material_override = timber
		add_child(wheel)
	# Fences divide gardens and livestock pens rather than leaving one empty plane.
	var fence_mat := _mat(Color(0.30, 0.20, 0.12))
	for i in range(7):
		_box(self, "GardenFenceN_%d" % i, Vector3(21.0 + i * 1.1, 0.55, 4.0), Vector3(0.12, 1.1, 0.12), fence_mat)
		_box(self, "GardenFenceS_%d" % i, Vector3(21.0 + i * 1.1, 0.55, 11.0), Vector3(0.12, 1.1, 0.12), fence_mat)
	for i in range(5):
		_box(self, "GardenFenceW_%d" % i, Vector3(20.5, 0.55, 4.0 + i * 1.4), Vector3(0.12, 1.1, 0.12), fence_mat)
		_box(self, "GardenFenceE_%d" % i, Vector3(29.0, 0.55, 4.0 + i * 1.4), Vector3(0.12, 1.1, 0.12), fence_mat)
	# A small livestock pen with visible animals.
	_box(self, "LivestockPenFloor", Vector3(34, 0.06, 23), Vector3(9, 0.12, 7), _mat(Color(0.31, 0.27, 0.18)))
	for i in range(4):
		_box(self, "PenRail_%d" % i, Vector3(30.0 + i * 2.6, 0.5, 19.5), Vector3(0.12, 1.0, 0.12), fence_mat)
		_box(self, "PenRailBack_%d" % i, Vector3(30.0 + i * 2.6, 0.5, 26.5), Vector3(0.12, 1.0, 0.12), fence_mat)
	for i in range(3):
		var animal := MeshInstance3D.new()
		animal.name = "Sheep_%d" % i
		var animal_mesh := SphereMesh.new()
		animal_mesh.radius = 0.55
		animal_mesh.height = 0.9
		animal.mesh = animal_mesh
		animal.position = Vector3(32.0 + i * 2.0, 0.52, 21.0 + (i % 2) * 2.0)
		animal.material_override = _mat(Color(0.72, 0.68, 0.57))
		add_child(animal)
	# Small stone paths connect the homes, square and workplaces.
	var path_mat := _mat(Color(0.39, 0.34, 0.27))
	_box(self, "VillageLaneWest", Vector3(-22, 0.015, 7), Vector3(2.2, 0.04, 28), path_mat)
	_box(self, "VillageLaneEast", Vector3(23, 0.018, 7), Vector3(2.2, 0.04, 28), path_mat)
	_box(self, "MarketPath", Vector3(-14, 0.02, -2), Vector3(30, 0.04, 1.8), path_mat)
	# Several visible villagers and workers are seeded even if the simulation starts small.
	for i in range(6):
		var extra := _make_unit("Villager_District_%d" % i, Color(0.68, 0.50 + 0.035 * i, 0.30), Vector3(-9.0 + i * 3.5, 0, 8.0 + float(i % 2) * 2.0))
		extra.set_meta("district_wanderer", true)
		units.append(extra)


func _build_water_features() -> void:
	# A cliff-side waterfall feeds a reflective pool and a spring beside the forest.
	var rock := _mat(Color(0.25, 0.28, 0.27))
	var rock_light := _mat(Color(0.38, 0.39, 0.35))
	var water := _mat(Color(0.08, 0.42, 0.57), 0.22)
	water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water.albedo_color.a = 0.78
	water.metallic = 0.12
	var foam := _mat(Color(0.72, 0.84, 0.82), 0.32)
	# Rocky ledge and stepped cascade on the north-east edge of the playable valley.
	_box(self, "WaterfallCliff_Back", Vector3(61, 5.2, -48), Vector3(22, 10.4, 8), rock)
	_box(self, "WaterfallCliff_Left", Vector3(50, 3.2, -42), Vector3(5, 6.4, 13), rock_light)
	_box(self, "WaterfallCliff_Right", Vector3(72, 3.8, -43), Vector3(5, 7.6, 12), rock)
	_box(self, "WaterfallUpperLip", Vector3(61, 9.0, -42.5), Vector3(13, 1.0, 3.0), rock_light)
	var cascade := _box(self, "WaterfallFlow", Vector3(61, 4.7, -39.9), Vector3(7.0, 8.0, 0.42), water)
	cascade.set_meta("waterfall_flow", true)
	var pool := MeshInstance3D.new()
	pool.name = "WaterfallPool"
	var pool_mesh := CylinderMesh.new()
	pool_mesh.top_radius = 8.0
	pool_mesh.bottom_radius = 8.0
	pool_mesh.height = 0.28
	pool.mesh = pool_mesh
	pool.position = Vector3(61, 0.18, -31.5)
	pool.material_override = water
	add_child(pool)
	_box(self, "WaterfallFoam", Vector3(61, 0.36, -34.8), Vector3(8.5, 0.08, 1.5), foam)
	for i in range(7):
		var boulder := MeshInstance3D.new()
		boulder.name = "WaterfallBoulder_%d" % i
		var mesh := SphereMesh.new()
		mesh.radius = 1.0 + float(i % 3) * 0.45
		mesh.height = 1.4 + float(i % 2) * 0.6
		boulder.mesh = mesh
		boulder.position = Vector3(49.0 + float(i) * 4.0, 0.6 + float(i % 2) * 0.25, -28.0 - float(i % 3) * 2.0)
		boulder.material_override = rock if i % 2 == 0 else rock_light
		add_child(boulder)
	# A small spring with a stone rim, clear water, and a visible source stone.
	var spring := MeshInstance3D.new()
	spring.name = "ForestSpringBasin"
	var spring_mesh := CylinderMesh.new()
	spring_mesh.top_radius = 4.2
	spring_mesh.bottom_radius = 4.0
	spring_mesh.height = 0.65
	spring.mesh = spring_mesh
	spring.position = Vector3(-62, 0.35, -35)
	spring.material_override = rock_light
	add_child(spring)
	var spring_water := MeshInstance3D.new()
	spring_water.name = "ForestSpringWater"
	var spring_water_mesh := CylinderMesh.new()
	spring_water_mesh.top_radius = 3.55
	spring_water_mesh.bottom_radius = 3.55
	spring_water_mesh.height = 0.12
	spring_water.mesh = spring_water_mesh
	spring_water.position = Vector3(-62, 0.72, -35)
	spring_water.material_override = water
	spring_water.set_meta("spring_water", true)
	add_child(spring_water)
	var source_stone := MeshInstance3D.new()
	source_stone.name = "SpringSourceStone"
	var source_mesh := SphereMesh.new()
	source_mesh.radius = 1.1
	source_mesh.height = 1.4
	source_stone.mesh = source_mesh
	source_stone.position = Vector3(-62, 1.0, -36.8)
	source_stone.material_override = rock
	add_child(source_stone)
	# Natural path, stepping stones, reeds and a little footbridge make the water sites reachable.
	var path := _mat(Color(0.42, 0.36, 0.27))
	_box(self, "SpringTrail", Vector3(-43, 0.02, -19), Vector3(2.4, 0.05, 34), path)
	_box(self, "WaterfallTrail", Vector3(47, 0.025, -8), Vector3(2.6, 0.05, 43), path)
	for i in range(9):
		_box(self, "SpringSteppingStone_%d" % i, Vector3(-62 + sin(float(i) * 0.7) * 3.0, 0.12, -24.0 - float(i) * 2.1), Vector3(1.3, 0.22, 1.0), rock_light)
	for i in range(5):
		_box(self, "SpringReed_%d" % i, Vector3(-67.0 + float(i) * 2.2, 0.8, -29.0 + float(i % 2) * 1.4), Vector3(0.12, 1.5, 0.12), _mat(Color(0.26, 0.35, 0.16)))
	_box(self, "WaterfallFootbridgeDeck", Vector3(48, 0.65, -31.0), Vector3(7.0, 0.28, 2.2), _mat(Color(0.31, 0.20, 0.12)))
	for side in [-1.0, 1.0]:
		for i in range(4):
			_box(self, "BridgeRailPost_%s_%d" % [str(side), i], Vector3(45.2 + float(i) * 1.85, 1.15, -31.0 + side * 0.9), Vector3(0.16, 1.0, 0.16), _mat(Color(0.23, 0.15, 0.09)))
	# Warm wayfinding braziers along the path and a quiet rest area.
	for i in range(3):
		var brazier := _box(self, "TrailBrazier_%d" % i, Vector3(45.0, 0.8, -3.0 - float(i) * 12.0), Vector3(0.7, 1.6, 0.7), rock)
		_box(brazier, "Ember", Vector3(0, 0.95, 0), Vector3(0.45, 0.3, 0.45), _mat(Color(1.0, 0.28, 0.035), 0.25))
	_box(self, "SpringRestBench", Vector3(-54, 0.55, -29), Vector3(3.2, 0.25, 0.65), _mat(Color(0.28, 0.18, 0.11)))

func _build_house(pos: Vector3, wall_mat: Material, roof_mat: Material, label: String) -> void:
	_box(self, label + "Body", pos + Vector3(0, 1.1, 0), Vector3(5.0, 2.2, 4.2), wall_mat)
	_box(self, label + "Roof", pos + Vector3(0, 2.55, 0), Vector3(5.8, 0.65, 5.0), roof_mat)
	# Chimney and foundation silhouette differentiate houses from plain blocks.
	_box(self, label + "Foundation", pos + Vector3(0, 0.12, 0), Vector3(5.25, 0.24, 4.45), _mat(Color(0.29, 0.28, 0.25)))
	_box(self, label + "Chimney", pos + Vector3(1.65, 3.0, -0.75), Vector3(0.65, 1.0, 0.7), _mat(Color(0.25, 0.23, 0.21)))

func _build_forest() -> void:
	var trunk_mat := _mat(Color(0.24, 0.15, 0.09))
	var leaf_mat := _mat(Color(0.12, 0.25, 0.15))
	for i in range(100):
		var x := -82.0 + float((i * 37) % 165)
		var z := -82.0 + float((i * 53) % 165)
		if absf(x) < 17.0 and z > -24.0 and z < 20.0:
			continue
		var tree := Node3D.new()
		tree.name = "Tree_%02d" % i
		tree.position = Vector3(x, 0, z)
		add_child(tree)
		_box(tree, "Trunk", Vector3(0, 0.8, 0), Vector3(0.55, 1.6, 0.55), trunk_mat)
		var crown := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = 1.25
		mesh.height = 2.5
		crown.mesh = mesh
		crown.position.y = 2.25
		crown.material_override = leaf_mat
		tree.add_child(crown)

func _build_units() -> void:
	for i in range(simulation.people.size()):
		var unit := _make_unit("Villager_%d" % (i + 1), Color(0.72, 0.57, 0.34), Vector3(-7.0 + i * 3.5, 0, 2.0 + (i % 2) * 2.0))
		units.append(unit)
	var ruler := _make_unit("PlayerRuler", Color(0.18, 0.48, 0.88), Vector3(0, 0, 0))
	ruler.set_meta("hp", 1000.0)
	ruler.set_meta("max_hp", 1000.0)
	units.append(ruler)
	selected_unit = ruler
	var raider := _make_unit("Raider", Color(0.68, 0.15, 0.12), Vector3(0, 0, 27))
	raider.set_meta("hp", 100.0)
	raider.set_meta("max_hp", 100.0)
	units.append(raider)
	# Build the dragon as a visible creature silhouette rather than a single sphere.
	var dragon := Node3D.new()
	dragon.name = "Dragon"
	dragon.position = Vector3(6, 5.2, -2)
	add_child(dragon)
	var dragon_mat := _mat(Color(0.42, 0.075, 0.055))
	var wing_mat := _mat(Color(0.22, 0.035, 0.035))
	var body := MeshInstance3D.new()
	var body_mesh := SphereMesh.new()
	body_mesh.radius = 1.0
	body_mesh.height = 1.8
	body.mesh = body_mesh
	body.scale = Vector3(1.35, 0.68, 0.78)
	body.position = Vector3(0, 0, 0)
	body.material_override = dragon_mat
	dragon.add_child(body)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.48
	head_mesh.height = 0.82
	head.mesh = head_mesh
	head.position = Vector3(0, 0.22, -1.12)
	head.material_override = dragon_mat
	dragon.add_child(head)
	_box(dragon, "Muzzle", Vector3(0, 0.08, -1.56), Vector3(0.56, 0.28, 0.65), dragon_mat)
	for side in [-1.0, 1.0]:
		_box(dragon, "Horn_%s" % str(side), Vector3(side * 0.28, 0.67, -1.08), Vector3(0.12, 0.48, 0.13), _mat(Color(0.12, 0.09, 0.08)))
		_box(dragon, "FrontLeg_%s" % str(side), Vector3(side * 0.78, -0.48, -0.48), Vector3(0.22, 0.72, 0.24), dragon_mat)
		_box(dragon, "RearLeg_%s" % str(side), Vector3(side * 0.72, -0.48, 0.62), Vector3(0.25, 0.68, 0.27), dragon_mat)
	for segment in range(4):
		var tail := _box(dragon, "Tail_%d" % segment, Vector3(0, -0.05, 0.95 + float(segment) * 0.48), Vector3(0.48 - float(segment) * 0.075, 0.42 - float(segment) * 0.06, 0.72), dragon_mat)
		tail.rotation.x = -0.08 * float(segment)
	var wing_l := _box(dragon, "LeftWing", Vector3(-1.25, 0.18, 0.02), Vector3(1.9, 0.12, 1.25), wing_mat)
	var wing_r := _box(dragon, "RightWing", Vector3(1.25, 0.18, 0.02), Vector3(1.9, 0.12, 1.25), wing_mat)
	dragon.set_meta("wing_nodes", [wing_l, wing_r])

func _make_unit(unit_name: String, color: Color, pos: Vector3) -> Node3D:
	var root := Node3D.new()
	root.name = unit_name
	root.position = pos
	add_child(root)
	var cloth := _mat(color)
	var leather := _mat(Color(0.24, 0.13, 0.075))
	var skin := _mat(Color(0.72, 0.54, 0.40))
	var metal := _mat(Color(0.36, 0.39, 0.40), 0.42)
	# A readable humanoid silhouette: tunic, head, articulated limbs, belt and equipment.
	var arm_nodes: Array[Node3D] = []
	var leg_nodes: Array[Node3D] = []
	var torso := MeshInstance3D.new()
	var torso_mesh := CapsuleMesh.new()
	torso_mesh.radius = 0.38
	torso_mesh.height = 1.08
	torso.mesh = torso_mesh
	torso.position.y = 1.02
	torso.material_override = cloth
	root.add_child(torso)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.27
	head_mesh.height = 0.54
	head.mesh = head_mesh
	head.position.y = 1.78
	head.material_override = skin
	root.add_child(head)
	var hair := MeshInstance3D.new()
	var hair_mesh := SphereMesh.new()
	hair_mesh.radius = 0.285
	hair_mesh.height = 0.26
	hair.mesh = hair_mesh
	hair.position = Vector3(0, 1.97, 0.025)
	hair.material_override = leather
	root.add_child(hair)
	_box(root, "Belt", Vector3(0, 0.78, -0.015), Vector3(0.67, 0.12, 0.43), leather)
	for side in [-1.0, 1.0]:
		var arm := MeshInstance3D.new()
		var arm_mesh := CapsuleMesh.new()
		arm_mesh.radius = 0.105
		arm_mesh.height = 0.72
		arm.mesh = arm_mesh
		arm.position = Vector3(side * 0.43, 1.04, 0)
		arm.rotation.z = side * -0.12
		arm.material_override = cloth
		root.add_child(arm)
		arm_nodes.append(arm)
		var leg := MeshInstance3D.new()
		var leg_mesh := CapsuleMesh.new()
		leg_mesh.radius = 0.13
		leg_mesh.height = 0.72
		leg.mesh = leg_mesh
		leg.position = Vector3(side * 0.19, 0.34, 0)
		leg.material_override = leather
		root.add_child(leg)
		leg_nodes.append(leg)
	root.set_meta("arm_nodes", arm_nodes)
	root.set_meta("leg_nodes", leg_nodes)
	root.set_meta("gait_phase", randf_range(0.0, TAU))
	# Equipment silhouettes distinguish workers and soldiers at a glance.
	if unit_name.to_lower().contains("raider") or unit_name.to_lower().contains("ruler"):
		_box(root, "WeaponGrip", Vector3(0.56, 0.88, -0.08), Vector3(0.12, 0.46, 0.12), leather)
		var blade := _box(root, "WeaponBlade", Vector3(0.56, 1.3, -0.08), Vector3(0.09, 0.55, 0.15), metal)
		blade.rotation.z = -0.08
	elif unit_name.to_lower().contains("villager"):
		var tool := _box(root, "WorkTool", Vector3(0.55, 0.9, -0.05), Vector3(0.09, 0.75, 0.09), leather)
		tool.rotation.z = -0.24
		_box(root, "ToolHead", Vector3(0.61, 1.25, -0.05), Vector3(0.32, 0.12, 0.12), metal)
	return root

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "HUD"
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(18, 18)
	panel.custom_minimum_size = Vector2(390, 112)
	panel.layout_direction = Control.LAYOUT_DIRECTION_RTL
	layer.add_child(panel)
	var column := VBoxContainer.new()
	column.layout_direction = Control.LAYOUT_DIRECTION_RTL
	panel.add_child(column)
	var title := Label.new()
	title.text = "دِمون | نسخهٔ گودوت"
	title.add_theme_font_size_override("font_size", 20)
	column.add_child(title)
	status_label = Label.new()
	status_label.text = simulation.summary()
	column.add_child(status_label)
	var hint := Label.new()
	hint.text = "برای انتخاب نیرو لمس کنید؛ برای چرخاندن دوربین انگشت را بکشید."
	column.add_child(hint)
	var action_scroll := ScrollContainer.new()
	action_scroll.custom_minimum_size = Vector2(360, 42)
	action_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	action_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(action_scroll)
	var actions := HBoxContainer.new()
	action_scroll.add_child(actions)
	_add_action_button(actions, "خانه", _on_build_house)
	_add_action_button(actions, "برج", _on_build_tower)
	_add_action_button(actions, "پژوهش", _on_research)
	_add_action_button(actions, "مزرعه", _on_build_farm)
	_add_action_button(actions, "آشیانهٔ اژدها", _on_build_nest)
	_add_action_button(actions, "معدن", _on_build_mine)
	_add_action_button(actions, "پادگان", _on_build_barracks)
	var action_scroll2 := ScrollContainer.new()
	action_scroll2.custom_minimum_size = Vector2(360, 42)
	action_scroll2.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	action_scroll2.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(action_scroll2)
	var actions2 := HBoxContainer.new()
	action_scroll2.add_child(actions2)
	_add_action_button(actions2, "تجارت", _on_trade)
	_add_action_button(actions2, "حمله", _on_attack)
	_add_action_button(actions2, "ذخیره", _on_save)
	_add_action_button(actions2, "بارگذاری", _on_load)
	_add_action_button(actions2, "شغل‌ها", _on_cycle_job)
	_add_action_button(actions2, "دیپلماسی", _on_diplomacy)
	_add_action_button(actions2, "حملهٔ اژدها", _on_dragon_attack)
	_add_action_button(actions2, "فتح", _on_conquer)
	_add_action_button(actions2, "نمای اول‌شخص", _on_toggle_view)
	_add_action_button(actions2, "طرح قلمرو", _on_realm_project)
	_add_action_button(actions2, "مأموریت", _on_quest)

	var civic_scroll := ScrollContainer.new()
	civic_scroll.custom_minimum_size = Vector2(360, 42)
	civic_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	civic_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(civic_scroll)
	var civic_actions := HBoxContainer.new()
	civic_scroll.add_child(civic_actions)
	_add_action_button(civic_actions, "چاه آب", _on_build_well)
	_add_action_button(civic_actions, "بیمارستان", _on_build_hospital)
	_add_action_button(civic_actions, "کتابخانه", _on_build_library)
	_add_action_button(civic_actions, "بازار", _on_build_market)
	_add_action_button(civic_actions, "آهنگری", _on_build_blacksmith)
	_add_action_button(civic_actions, "انبار غله", _on_build_granary)
	_add_action_button(civic_actions, "دیوار", _on_build_wall)
	var info := Label.new()
	info.text = "چرخاندن دوربین: کشیدن انگشت | حرکت فرمانروا: لمس زمین"
	info.add_theme_color_override("font_color", Color(0.95, 0.72, 0.42))
	column.add_child(info)
	event_label = Label.new()
	event_label.text = "رویدادهای قلمرو: هنوز رویدادی ثبت نشده است"
	event_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(event_label)
	faction_label = Label.new()
	faction_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(faction_label)
	population_label = Label.new()
	population_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	population_label.add_theme_color_override("font_color", Color(0.72, 0.92, 0.78))
	column.add_child(population_label)


func _add_action_button(parent: HBoxContainer, text_value: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = text_value
	button.custom_minimum_size = Vector2(76, 32)
	button.pressed.connect(callback)
	parent.add_child(button)

func _on_quest() -> void:
    if simulation.quest_completed:
        if simulation.claim_quest_reward():
            _log_to_hud("پاداش دریافت شد. مأموریت بعدی: " + simulation.quest_title())
        else:
            _log_to_hud("پاداش این مأموریت قبلاً دریافت شده است.")
    else:
        _log_to_hud("مأموریت فعال: " + simulation.quest_title() + " | پیشرفت: " + simulation.quest_progress_text())

func _on_realm_project() -> void:
	var project_name: String = REALM_PROJECTS[realm_project_cursor]
	var project_label: String = simulation._project_fa(project_name)
	realm_project_cursor = (realm_project_cursor + 1) % REALM_PROJECTS.size()
	if simulation.invest_in_realm(project_name):
		_log_to_hud("طرح قلمرو تأمین شد: %s. برای انتخاب طرح بعدی دوباره بزنید." % project_label)
	else:
		_log_to_hud("تأمین %s ممکن نیست؛ منابع کافی نیست. برای رفتن به طرح بعدی بزنید." % project_name.replace("_", " "))

func _on_toggle_view() -> void:
	first_person_view = not first_person_view
	if game_camera == null or camera_pivot == null:
		return
	if first_person_view:
		camera_pitch = 0.0
		game_camera.position = Vector3.ZERO
		game_camera.rotation = Vector3.ZERO
		camera_pivot.position = selected_unit.global_position + Vector3(0, 1.4, 0) if selected_unit else Vector3(0, 1.4, 0)
		_log_to_hud("نمای اول‌شخص فرمانروا فعال شد. برای حرکت روی زمین بزنید و برای نگاه‌کردن بکشید.")
	else:
		camera_pivot.position = Vector3.ZERO
		game_camera.position = Vector3(28, 25, 34)
		game_camera.look_at(Vector3.ZERO, Vector3.UP)
		_log_to_hud("نمای سوم‌شخص قلمرو فعال شد.")

func _next_build_position() -> Vector3:
	# Use authored sites first, then expand the settlement on a deterministic grid.
	# This avoids sending the 17th+ building back on top of the first one.
	var pos: Vector3
	if construction_index < build_positions.size():
		pos = build_positions[construction_index]
	else:
		var extra_index := construction_index - build_positions.size()
		var column := extra_index % EXPANSION_COLUMNS
		var row := int(extra_index / EXPANSION_COLUMNS)
		var direction := 1.0 if row % 2 == 0 else -1.0
		var x := -57.0 + float(column) * BUILDING_CELL_SPACING
		if direction < 0.0:
			x = 57.0 - float(column) * BUILDING_CELL_SPACING
		pos = Vector3(x, 0.0, 60.0 + float(row) * BUILDING_CELL_SPACING)
	construction_index += 1
	return pos

func _register_placed_building(kind: String, pos: Vector3) -> void:
	placed_buildings.append({"kind": kind, "x": pos.x, "z": pos.z})

func _build_civic_structure(kind: String, title_fa: String, cost_hint: String) -> void:
	if not simulation.build(kind):
		_log_to_hud("ساخت %s ممکن نیست؛ منابع لازم: %s" % [title_fa, cost_hint])
		return
	var pos := _next_build_position()
	_register_placed_building(kind, pos)
	var stone_mat := _mat(Color(0.35, 0.34, 0.31))
	var timber_mat := _mat(Color(0.28, 0.16, 0.09))
	var roof_mat := _mat(Color(0.23, 0.12, 0.11))
	var base := _box(self, "%s_%03d" % [kind, construction_index], pos + Vector3(0, 0.3, 0), Vector3(5.2, 0.6, 4.8), stone_mat)
	match kind:
		"well":
			_box(base, "WellOpening", Vector3(0, 0.42, 0), Vector3(2.0, 0.16, 2.0), _mat(Color(0.08, 0.18, 0.23)))
			_box(base, "WellPostL", Vector3(-1.35, 1.0, 0), Vector3(0.16, 1.2, 0.16), timber_mat)
			_box(base, "WellPostR", Vector3(1.35, 1.0, 0), Vector3(0.16, 1.2, 0.16), timber_mat)
			_box(base, "WellBeam", Vector3(0, 1.6, 0), Vector3(2.9, 0.16, 0.16), timber_mat)
		"hospital":
			_box(base, "HospitalWing", Vector3(0, 1.15, 0), Vector3(4.5, 1.7, 3.8), _mat(Color(0.69, 0.61, 0.49)))
			_box(base, "HospitalRoof", Vector3(0, 2.15, 0), Vector3(5.1, 0.3, 4.4), roof_mat)
			_box(base, "MedicalMark", Vector3(0, 1.4, -1.98), Vector3(0.75, 0.75, 0.12), _mat(Color(0.65, 0.08, 0.08)))
		"library":
			_box(base, "LibraryHall", Vector3(0, 1.2, 0), Vector3(4.3, 1.8, 3.8), _mat(Color(0.52, 0.41, 0.29)))
			_box(base, "LibraryRoof", Vector3(0, 2.25, 0), Vector3(4.9, 0.3, 4.4), roof_mat)
			for shelf in range(3):
				_box(base, "BookShelf%d" % shelf, Vector3(-1.3 + shelf * 1.3, 1.0, -1.95), Vector3(0.8, 1.2, 0.15), _mat(Color(0.18, 0.27 + shelf * 0.08, 0.22)))
		"market":
			_box(base, "MarketStall", Vector3(0, 1.0, 0), Vector3(4.4, 1.2, 3.5), _mat(Color(0.51, 0.39, 0.26)))
			_box(base, "MarketCanopy", Vector3(0, 1.9, 0), Vector3(5.0, 0.25, 4.2), _mat(Color(0.52, 0.13, 0.1)))
			for stall in range(3):
				_box(base, "MarketGoods%d" % stall, Vector3(-1.3 + stall * 1.3, 1.75, -0.5), Vector3(0.55, 0.28, 0.55), _mat(Color(0.7, 0.55, 0.25)))
		"blacksmith":
			_box(base, "Forge", Vector3(0, 0.85, 0), Vector3(3.8, 1.1, 3.4), _mat(Color(0.26, 0.25, 0.24)))
			_box(base, "ForgeFire", Vector3(0, 1.05, -1.75), Vector3(0.8, 0.5, 0.15), _mat(Color(0.95, 0.25, 0.04)))
			_box(base, "Anvil", Vector3(1.0, 0.75, 0.5), Vector3(0.8, 0.45, 0.65), _mat(Color(0.22, 0.24, 0.27)))
		"granary":
			_box(base, "GranaryStore", Vector3(0, 1.3, 0), Vector3(4.0, 2.0, 3.6), _mat(Color(0.55, 0.42, 0.27)))
			_box(base, "GranaryRoof", Vector3(0, 2.5, 0), Vector3(4.8, 0.3, 4.2), roof_mat)
			for sack in range(3):
				_box(base, "GrainSack%d" % sack, Vector3(-1.0 + sack * 1.0, 0.8, -1.95), Vector3(0.55, 0.7, 0.35), _mat(Color(0.66, 0.55, 0.3)))
		"wall":
			# One wall order constructs a complete, closed square perimeter with overlapping corners.
			_box(base, "WallNorth", Vector3(0, 1.0, -8.0), Vector3(17.2, 2.6, 1.2), stone_mat)
			_box(base, "WallSouth", Vector3(0, 1.0, 8.0), Vector3(17.2, 2.6, 1.2), stone_mat)
			_box(base, "WallWest", Vector3(-8.0, 1.0, 0), Vector3(1.2, 2.6, 17.2), stone_mat)
			_box(base, "WallEast", Vector3(8.0, 1.0, 0), Vector3(1.2, 2.6, 17.2), stone_mat)
			for side in range(4):
				for merlon in range(9):
					var offset := -7.2 + float(merlon) * 1.8
					var merlon_pos := Vector3(offset, 2.55, -8.0) if side == 0 else Vector3(offset, 2.55, 8.0) if side == 1 else Vector3(-8.0, 2.55, offset) if side == 2 else Vector3(8.0, 2.55, offset)
					var merlon_size := Vector3(0.75, 0.45, 1.3) if side < 2 else Vector3(1.3, 0.45, 0.75)
					_box(base, "WallMerlon_%d_%d" % [side, merlon], merlon_pos, merlon_size, stone_mat)
	_log_to_hud("%s ساخته شد و اثر آن در شبیه‌سازی فعال است." % title_fa)

func _on_build_well() -> void:
	_build_civic_structure("well", "چاه آب", "۸ چوب و ۱۲ سنگ")

func _on_build_hospital() -> void:
	_build_civic_structure("hospital", "بیمارستان", "۲۰ چوب، ۲۵ سنگ و ۸ طلا")

func _on_build_library() -> void:
	_build_civic_structure("library", "کتابخانه", "۱۸ چوب، ۱۲ سنگ و ۵ طلا")

func _on_build_market() -> void:
	_build_civic_structure("market", "بازار", "۱۶ چوب و ۸ سنگ")

func _on_build_blacksmith() -> void:
	_build_civic_structure("blacksmith", "آهنگری", "۱۲ چوب، ۲۰ سنگ و ۶ طلا")

func _on_build_granary() -> void:
	_build_civic_structure("granary", "انبار غله", "۱۴ چوب و ۸ سنگ")

func _on_build_wall() -> void:
	_build_civic_structure("wall", "دیوار دفاعی", "۴ چوب و ۱۰ سنگ")

func _on_build_house() -> void:
	if simulation.build("house"):
		var pos := _next_build_position()
		_register_placed_building("house", pos)
		var label := "خانه_%03d" % construction_index
		_build_house(pos, _mat(Color(0.48, 0.34, 0.20)), _mat(Color(0.28, 0.13, 0.10)), label)
		_box(self, label + "_Door", pos + Vector3(0, 0.78, -2.13), Vector3(0.72, 1.55, 0.12), _mat(Color(0.16, 0.095, 0.055)))
		simulation.housing_capacity += 4
		_log_to_hud("خانهٔ جدید در محلهٔ بعدی ساخته شد؛ ظرفیت سکونت ۴ نفر افزایش یافت.")
	else:
		_log_to_hud("۱۵ چوب و ۵ سنگ لازم است.")

func _on_build_tower() -> void:
	if simulation.build("tower"):
		var pos := _next_build_position()
		_register_placed_building("tower", pos)
		_box(self, "DefenseTower_%03d" % construction_index, pos + Vector3(0, 2.0, 0), Vector3(3.2, 4.0, 3.2), _mat(Color(0.25, 0.27, 0.28)))
		_box(self, "TowerCrown_%03d" % construction_index, pos + Vector3(0, 4.1, 0), Vector3(4.0, 0.35, 4.0), _mat(Color(0.43, 0.42, 0.38)))
		simulation.fortification = minf(100.0, simulation.fortification + 8.0)
		_log_to_hud("برج دفاعی ساخته شد؛ استحکامات قلمرو افزایش یافت.")
	else:
		_log_to_hud("۱۲ چوب و ۱۲ سنگ لازم است.")


func _on_build_farm() -> void:
	if simulation.build("farm"):
		var pos := _next_build_position()
		_register_placed_building("farm", pos)
		_box(self, "Farm_%03d" % construction_index, pos + Vector3(0, 0.05, 0), Vector3(10, 0.1, 8), _mat(Color(0.31, 0.23, 0.12)))
		for row in range(5):
			_box(self, "FarmRow_%03d_%d" % [construction_index, row], pos + Vector3(-3.8 + float(row) * 1.9, 0.16, 0), Vector3(0.22, 0.18, 6.4), _mat(Color(0.47, 0.49, 0.20)))
		simulation.food += 3.0
		_log_to_hud("مزرعه با ردیف‌های کشت ساخته شد؛ ذخیرهٔ غذا تقویت شد.")
	else:
		_log_to_hud("برای ساخت مزرعه ۱۰ چوب لازم است.")

func _on_build_nest() -> void:
	if simulation.build("dragon_nest"):
		var nest_pos := _next_build_position()
		_register_placed_building("dragon_nest", nest_pos)
		var nest := _box(self, "DragonNest_%03d" % construction_index, nest_pos + Vector3(0, 0.35, 0), Vector3(4, 0.7, 4), _mat(Color(0.25, 0.16, 0.12)))
		_box(nest, "NestRim", Vector3(0, 0.5, 0), Vector3(3.0, 0.25, 3.0), _mat(Color(0.39, 0.24, 0.14)))
		simulation.has_dragon_nest = true
		_log_to_hud("آشیانهٔ اژدها ساخته شد.")
	else:
		_log_to_hud("۲۰ چوب و ۱۵ سنگ لازم است.")

func _on_cycle_job() -> void:
	simulation.cycle_job()
	_log_to_hud("وظایف کاری جابه‌جا شد. " + simulation.summary())

func _on_diplomacy() -> void:
	simulation.negotiate()
	_log_to_hud("دیپلماسی: " + simulation.diplomacy_summary())

func _on_build_mine() -> void:
	if simulation.build("mine"):
		var mine_pos := _next_build_position()
		_register_placed_building("mine", mine_pos)
		_box(self, "Mine_%03d" % construction_index, mine_pos + Vector3(0, 0.8, 0), Vector3(5, 1.6, 4), _mat(Color(0.28, 0.28, 0.30)))
		_box(self, "MineEntrance_%03d" % construction_index, mine_pos + Vector3(0, 0.8, -2.05), Vector3(2.2, 1.3, 0.18), _mat(Color(0.10, 0.10, 0.11)))
		_log_to_hud("معدن ساخته شد؛ معدن‌کاران سنگ تولید می‌کنند.")
	else:
		_log_to_hud("۱۲ چوب و ۸ سنگ لازم است.")

func _on_build_barracks() -> void:
	if simulation.build("barracks"):
		var barracks_pos := _next_build_position()
		_register_placed_building("barracks", barracks_pos)
		_build_house(barracks_pos, _mat(Color(0.32, 0.30, 0.28)), _mat(Color(0.20, 0.13, 0.12)), "Barracks_%03d" % construction_index)
		_box(self, "BarracksBanner_%03d" % construction_index, barracks_pos + Vector3(0, 4.1, 0), Vector3(0.18, 1.4, 0.18), _mat(Color(0.55, 0.08, 0.06)))
		_log_to_hud("پادگان ساخته شد؛ یک نگهبان به نیروها پیوست.")
	else:
		_log_to_hud("۱۸ چوب و ۱۵ سنگ لازم است.")

func _on_dragon_attack() -> void:
	if not simulation.dragon_attack():
		_log_to_hud("اژدها هنوز به‌اندازهٔ کافی گرسنه نیست که حمله کند.")
	else:
		_log_to_hud("حملهٔ اژدها انجام شد. " + simulation.summary())

func _on_conquer() -> void:
	for faction in simulation.faction_state.keys():
		if simulation.conquer_faction(faction):
			_log_to_hud("فتح موفق بود. " + simulation.summary())
			return
	_log_to_hud("فتح ممکن نیست؛ ارتش دشمن قوی است یا روابط به‌اندازهٔ کافی تیره نیست.")

func _on_research() -> void:
	if not simulation.research():
		_log_to_hud("برای پژوهش طلا و چوب بیشتری لازم است.")

func _on_trade() -> void:
	if not simulation.trade("wood", 10.0, "gold"):
		_log_to_hud("تجارت انجام نشد؛ ۱۰ چوب لازم است.")
		return
	_spawn_trade_caravan()
	_log_to_hud("کاروان تجاری با ۱۰ چوب راه افتاد؛ ۵ طلا به خزانه افزوده شد.")
 
func _spawn_trade_caravan() -> void:
	var caravan := Node3D.new()
	caravan.name = "TradeCaravan_%03d" % int(Time.get_ticks_msec())
	caravan.position = Vector3(-12.0, 0.0, 0.0)
	add_child(caravan)
	var timber := _mat(Color(0.30, 0.18, 0.09))
	var cloth := _mat(Color(0.55, 0.10, 0.08))
	var wheel_mat := _mat(Color(0.12, 0.10, 0.08))
	_box(caravan, "CartBed", Vector3(0, 0.72, 0), Vector3(2.1, 0.35, 1.35), timber)
	_box(caravan, "Cargo", Vector3(0, 1.18, 0), Vector3(1.25, 0.7, 0.9), cloth)
	for side in [-1.0, 1.0]:
		var wheel := MeshInstance3D.new()
		wheel.name = "Wheel_%s" % str(side)
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.34
		mesh.bottom_radius = 0.34
		mesh.height = 0.16
		wheel.mesh = mesh
		wheel.material_override = wheel_mat
		wheel.position = Vector3(0, 0.36, side * 0.76)
		wheel.rotation_degrees.x = 90.0
		caravan.add_child(wheel)
	var horse := Node3D.new()
	horse.name = "CaravanHorse"
	horse.position = Vector3(-1.65, 0.0, 0.0)
	caravan.add_child(horse)
	var horse_mat := _mat(Color(0.32, 0.19, 0.11))
	var horse_body := MeshInstance3D.new()
	var horse_body_mesh := CapsuleMesh.new()
	horse_body_mesh.radius = 0.34
	horse_body_mesh.height = 1.25
	horse_body.mesh = horse_body_mesh
	horse_body.scale = Vector3(1.0, 0.8, 1.25)
	horse_body.position = Vector3(0, 0.9, 0)
	horse_body.rotation_degrees.z = 90.0
	horse_body.material_override = horse_mat
	horse.add_child(horse_body)
	var horse_neck := _box(horse, "HorseNeck", Vector3(0.38, 1.22, 0), Vector3(0.34, 0.78, 0.38), horse_mat)
	horse_neck.rotation.z = -0.28
	var horse_head := MeshInstance3D.new()
	var horse_head_mesh := SphereMesh.new()
	horse_head_mesh.radius = 0.25
	horse_head_mesh.height = 0.42
	horse_head.mesh = horse_head_mesh
	horse_head.position = Vector3(0.57, 1.58, 0)
	horse_head.scale = Vector3(1.0, 0.8, 1.25)
	horse_head.material_override = horse_mat
	horse.add_child(horse_head)
	for leg_x in [-0.38, 0.38]:
		for leg_z in [-0.22, 0.22]:
			var leg := MeshInstance3D.new()
			var leg_mesh := CylinderMesh.new()
			leg_mesh.top_radius = 0.07
			leg_mesh.bottom_radius = 0.10
			leg_mesh.height = 0.72
			leg.mesh = leg_mesh
			leg.position = Vector3(leg_x, 0.38, leg_z)
			leg.material_override = horse_mat
			horse.add_child(leg)
	_box(horse, "HorseTail", Vector3(-0.65, 1.05, 0), Vector3(0.52, 0.12, 0.12), horse_mat)
	caravan.set_meta("trade_progress", 0.0)
	caravan.set_meta("trade_returning", false)
	caravan.set_meta("trade_origin", Vector3(-12.0, 0.0, 0.0))
	caravan.set_meta("trade_destination", Vector3(44.0, 0.0, 26.0))

func _on_attack() -> void:
	var raider := get_node_or_null("Raider")
	if raider == null:
		_log_to_hud("دیگر مهاجمی باقی نمانده است.")
		return
	if selected_unit == null or selected_unit.name != "PlayerRuler":
		_log_to_hud("ابتدا فرمانروا را انتخاب کنید.")
		return
	if selected_unit.global_position.distance_to(raider.global_position) > 18.0:
		_log_to_hud("به مهاجم نزدیک‌تر شوید.")
		return
	var damage: float = 100.0 * float(simulation.ruler_power_multiplier) / 10.0
	raider.set_meta("hp", maxf(0.0, float(raider.get_meta("hp", 100.0)) - damage))
	if float(raider.get_meta("hp", 0.0)) <= 0.0:
		raider.queue_free()
		units.erase(raider)
		simulation.threat = maxf(0.0, simulation.threat - 20.0)
		simulation.gold += 8.0
		simulation._log("فرمانروا مهاجم را شکست داد و ۸ طلا به دست آورد.")
	else:
		_log_to_hud("ضربهٔ فرمانروا %.0f آسیب وارد کرد." % damage)

func _on_save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("save", "simulation", simulation.to_save_data())
	cfg.set_value("save", "schema_version", 3)
	cfg.set_value("world", "construction_index", construction_index)
	cfg.set_value("world", "ruler_x", ruler_target.x)
	cfg.set_value("world", "ruler_z", ruler_target.z)
	var ruler_to_save := get_node_or_null("PlayerRuler") as Node3D
	var ruler_position := ruler_to_save.position if ruler_to_save != null else ruler_target
	cfg.set_value("world", "ruler_position_x", ruler_position.x)
	cfg.set_value("world", "ruler_position_z", ruler_position.z)
	cfg.set_value("world", "placed_buildings", placed_buildings.duplicate(true))
	var err := cfg.save("user://demon_save.cfg")
	_log_to_hud("ذخیرهٔ شبیه‌سازی، موقعیت فرمانروا و فهرست ساختمان‌ها انجام شد." if err == OK else "ذخیره ناموفق بود.")

func _on_load() -> void:
	var cfg := ConfigFile.new()
	if cfg.load("user://demon_save.cfg") != OK:
		_log_to_hud("هنوز هیچ ذخیره‌ای وجود ندارد.")
		return
	var data = cfg.get_value("save", "simulation", {})
	if not data is Dictionary or not simulation.load_save_data(data):
		_log_to_hud("فایل ذخیره نامعتبر است یا نسخهٔ آن پشتیبانی نمی‌شود.")
		return
	construction_index = maxi(0, int(cfg.get_value("world", "construction_index", construction_index)))
	ruler_target = Vector3(float(cfg.get_value("world", "ruler_x", ruler_target.x)), 0.0, float(cfg.get_value("world", "ruler_z", ruler_target.z)))
	var restored_ruler_position := Vector3(
		float(cfg.get_value("world", "ruler_position_x", ruler_target.x)),
		0.0,
		float(cfg.get_value("world", "ruler_position_z", ruler_target.z))
	)
	# Restore the actual position as well as the movement destination. Older saves
	# without ruler_position_x/z safely fall back to the stored target.
	var saved_ruler := get_node_or_null("PlayerRuler") as Node3D
	if saved_ruler != null:
		saved_ruler.position = restored_ruler_position
	if first_person_view and camera_pivot and saved_ruler:
		camera_pivot.global_position = saved_ruler.global_position + Vector3(0, 1.35, 0)
	var saved_buildings = cfg.get_value("world", "placed_buildings", [])
	placed_buildings.clear()
	if saved_buildings is Array:
		for entry in saved_buildings:
			if entry is Dictionary and entry.has("kind") and entry.has("x") and entry.has("z"):
				placed_buildings.append(entry.duplicate(true))
		_rebuild_saved_building_markers()
	_sync_villager_visuals()
	_log_to_hud("ذخیره بارگذاری شد؛ شبیه‌سازی، موقعیت فرمانروا و %d رکورد ساختمان بازیابی شد." % placed_buildings.size())

func _rebuild_saved_building_markers() -> void:
	_clear_player_building_visuals()
	if is_instance_valid(restored_building_root):
		restored_building_root.queue_free()
	restored_building_root = Node3D.new()
	restored_building_root.name = "RestoredPlayerBuildings"
	add_child(restored_building_root)
	# Recreate recognizable geometry per building type; never replace the saved town
	# with identical generic cubes.
	for i in range(placed_buildings.size()):
		var entry: Dictionary = placed_buildings[i]
		var kind := str(entry.get("kind", "house"))
		var pos := Vector3(float(entry.get("x", 0.0)), 0.0, float(entry.get("z", 0.0)))
		_spawn_restored_building(kind, pos, i)

func _clear_player_building_visuals() -> void:
	# Remove the previous player-placed geometry before rebuilding from the save.
	# Keep the original settlement, trees, roads, actors and neighboring towns intact.
	var generated_prefixes := [
		"well_", "hospital_", "library_", "market_", "blacksmith_", "granary_", "wall_",
		"خانه_", "DefenseTower_", "TowerCrown_", "Farm_", "FarmRow_",
		"DragonNest_", "Mine_", "MineEntrance_", "Barracks_", "BarracksBanner_"
	]
	for child in get_children():
		var child_name := str(child.name)
		var is_generated := false
		for prefix in generated_prefixes:
			if child_name.begins_with(prefix):
				is_generated = true
				break
		if is_generated:
			remove_child(child)
			child.queue_free()

func _spawn_restored_building(kind: String, pos: Vector3, index: int) -> void:
	var root := Node3D.new()
	root.name = "Saved_%s_%03d" % [kind, index]
	root.position = pos
	restored_building_root.add_child(root)
	var stone := _mat(Color(0.38, 0.37, 0.34))
	var wood := _mat(Color(0.34, 0.22, 0.13))
	var roof := _mat(Color(0.25, 0.12, 0.10))
	var dark := _mat(Color(0.17, 0.18, 0.19))
	match kind:
		"house":
			var body := _box(root, "HouseBody", Vector3(0, 1.1, 0), Vector3(5.0, 2.2, 4.2), _mat(Color(0.48, 0.34, 0.20)))
			_box(root, "HouseRoof", Vector3(0, 2.55, 0), Vector3(5.8, 0.65, 5.0), roof)
			_box(root, "HouseFoundation", Vector3(0, 0.12, 0), Vector3(5.25, 0.24, 4.45), stone)
			_box(root, "HouseChimney", Vector3(1.65, 3.0, -0.75), Vector3(0.65, 1.0, 0.7), dark)
		"tower":
			_box(root, "TowerBody", Vector3(0, 2.0, 0), Vector3(3.2, 4.0, 3.2), dark)
			_box(root, "TowerCrown", Vector3(0, 4.1, 0), Vector3(4.0, 0.35, 4.0), stone)
			for slit in range(3):
				_box(root, "ArrowSlit_%d" % slit, Vector3(-0.8 + slit * 0.8, 2.8, -1.62), Vector3(0.18, 0.65, 0.08), _mat(Color(0.08, 0.08, 0.08)))
		"farm":
			_box(root, "FarmSoil", Vector3(0, 0.05, 0), Vector3(10, 0.1, 8), _mat(Color(0.31, 0.23, 0.12)))
			for row in range(5):
				_box(root, "CropRow_%d" % row, Vector3(-3.8 + float(row) * 1.9, 0.16, 0), Vector3(0.22, 0.18, 6.4), _mat(Color(0.47, 0.49, 0.20)))
		"dragon_nest":
			_box(root, "NestBowl", Vector3(0, 0.35, 0), Vector3(4, 0.7, 4), wood)
			_box(root, "NestRim", Vector3(0, 0.75, 0), Vector3(3.0, 0.25, 3.0), _mat(Color(0.39, 0.24, 0.14)))
			_box(root, "DragonEgg", Vector3(0, 1.05, 0), Vector3(0.8, 1.0, 0.7), _mat(Color(0.42, 0.30, 0.24)))
		"mine":
			_box(root, "MineRock", Vector3(0, 0.8, 0), Vector3(5, 1.6, 4), stone)
			_box(root, "MineEntrance", Vector3(0, 0.8, -2.05), Vector3(2.2, 1.3, 0.18), dark)
		"barracks":
			_box(root, "BarracksBody", Vector3(0, 1.1, 0), Vector3(5.0, 2.2, 4.2), stone)
			_box(root, "BarracksRoof", Vector3(0, 2.55, 0), Vector3(5.8, 0.65, 5.0), roof)
			_box(root, "BarracksBannerPole", Vector3(0, 4.0, 0), Vector3(0.18, 1.4, 0.18), wood)
			_box(root, "BarracksBanner", Vector3(0.42, 4.25, 0), Vector3(0.8, 0.65, 0.08), _mat(Color(0.55, 0.08, 0.06)))
		"well":
			_box(root, "WellBase", Vector3(0, 0.3, 0), Vector3(3.2, 0.6, 3.2), stone)
			_box(root, "Water", Vector3(0, 0.65, 0), Vector3(1.8, 0.08, 1.8), _mat(Color(0.08, 0.22, 0.30)))
			_box(root, "WellPostL", Vector3(-1.35, 1.0, 0), Vector3(0.16, 1.2, 0.16), wood)
			_box(root, "WellPostR", Vector3(1.35, 1.0, 0), Vector3(0.16, 1.2, 0.16), wood)
			_box(root, "WellBeam", Vector3(0, 1.6, 0), Vector3(2.9, 0.16, 0.16), wood)
		"hospital":
			_box(root, "HospitalBody", Vector3(0, 1.1, 0), Vector3(5.0, 2.2, 4.2), _mat(Color(0.69, 0.61, 0.49)))
			_box(root, "HospitalRoof", Vector3(0, 2.4, 0), Vector3(5.5, 0.35, 4.7), roof)
			_box(root, "MedicalCrossV", Vector3(0, 1.45, -2.18), Vector3(0.25, 0.9, 0.12), _mat(Color(0.75, 0.06, 0.06)))
			_box(root, "MedicalCrossH", Vector3(0, 1.45, -2.18), Vector3(0.75, 0.25, 0.12), _mat(Color(0.75, 0.06, 0.06)))
		"library":
			_box(root, "LibraryBody", Vector3(0, 1.1, 0), Vector3(5.0, 2.2, 4.2), wood)
			_box(root, "LibraryRoof", Vector3(0, 2.4, 0), Vector3(5.5, 0.35, 4.7), roof)
			for shelf in range(3):
				_box(root, "BookShelf_%d" % shelf, Vector3(-1.3 + shelf * 1.3, 1.0, -2.12), Vector3(0.8, 1.2, 0.12), _mat(Color(0.18, 0.27 + shelf * 0.08, 0.22)))
		"market":
			_box(root, "MarketStall", Vector3(0, 1.0, 0), Vector3(4.4, 1.2, 3.5), wood)
			_box(root, "MarketCanopy", Vector3(0, 1.9, 0), Vector3(5.0, 0.25, 4.2), _mat(Color(0.52, 0.13, 0.1)))
			for goods in range(3):
				_box(root, "Goods_%d" % goods, Vector3(-1.3 + goods * 1.3, 1.75, -0.5), Vector3(0.55, 0.28, 0.55), _mat(Color(0.7, 0.55, 0.25)))
		"blacksmith":
			_box(root, "Forge", Vector3(0, 0.85, 0), Vector3(3.8, 1.1, 3.4), dark)
			_box(root, "ForgeFire", Vector3(0, 1.05, -1.75), Vector3(0.8, 0.5, 0.15), _mat(Color(0.95, 0.25, 0.04)))
			_box(root, "Anvil", Vector3(1.0, 0.75, 0.5), Vector3(0.8, 0.45, 0.65), stone)
		"granary":
			_box(root, "GranaryStore", Vector3(0, 1.3, 0), Vector3(4.0, 2.0, 3.6), _mat(Color(0.55, 0.42, 0.27)))
			_box(root, "GranaryRoof", Vector3(0, 2.5, 0), Vector3(4.8, 0.3, 4.2), roof)
			for sack in range(3):
				_box(root, "GrainSack_%d" % sack, Vector3(-1.0 + sack * 1.0, 0.8, -1.95), Vector3(0.55, 0.7, 0.35), _mat(Color(0.66, 0.55, 0.3)))
		"wall":
			_box(root, "WallNorth", Vector3(0, 1.3, -8.0), Vector3(17.2, 2.6, 1.2), stone)
			_box(root, "WallSouth", Vector3(0, 1.3, 8.0), Vector3(17.2, 2.6, 1.2), stone)
			_box(root, "WallWest", Vector3(-8.0, 1.3, 0), Vector3(1.2, 2.6, 17.2), stone)
			_box(root, "WallEast", Vector3(8.0, 1.3, 0), Vector3(1.2, 2.6, 17.2), stone)
			for side in range(4):
				for merlon in range(9):
					var offset := -7.2 + float(merlon) * 1.8
					var merlon_pos := Vector3(offset, 2.8, -8.0) if side == 0 else Vector3(offset, 2.8, 8.0) if side == 1 else Vector3(-8.0, 2.8, offset) if side == 2 else Vector3(8.0, 2.8, offset)
					var merlon_size := Vector3(0.75, 0.45, 1.3) if side < 2 else Vector3(1.3, 0.45, 0.75)
					_box(root, "WallMerlon_%d_%d" % [side, merlon], merlon_pos, merlon_size, stone)
		_:
			_box(root, "StructureBase", Vector3(0, 0.5, 0), Vector3(4.0, 1.0, 4.0), stone)

func _sync_villager_visuals() -> void:
	var existing: Dictionary = {}
	for unit in units:
		if is_instance_valid(unit) and unit.name.begins_with("Villager_"):
			existing[int(unit.name.trim_prefix("Villager_")) - 1] = unit
	for i in range(simulation.people.size()):
		if not existing.has(i):
			var unit := _make_unit("Villager_%d" % (i + 1), Color(0.72, 0.57, 0.34), Vector3(-7.0 + i * 1.5, 0, 2.0))
			units.append(unit)
	for unit in units:
		if unit.name.begins_with("Villager_"):
			var idx := int(unit.name.trim_prefix("Villager_")) - 1
			unit.visible = idx >= 0 and idx < simulation.people.size() and bool(simulation.people[idx].get("alive", true))

func _log_to_hud(message: String) -> void:
	if status_label:
		status_label.text = simulation.summary() + "\n" + message

func _setup_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.name = "CameraPivot"
	camera_pivot.position = Vector3.ZERO
	add_child(camera_pivot)
	game_camera = Camera3D.new()
	game_camera.position = Vector3(28, 25, 34)
	camera_pivot.add_child(game_camera)
	# Node3D.look_at() requires the camera to be inside the scene tree.
	game_camera.look_at(Vector3.ZERO, Vector3.UP)
	game_camera.current = true

func _process(delta: float) -> void:
	day_time += delta
	# Continuous day/night cycle: light angle, intensity and sky tint move together.
	var solar_phase := fposmod(day_time / 240.0, 1.0)
	var daylight := clampf(sin(solar_phase * TAU - PI * 0.5) * 0.5 + 0.5, 0.08, 1.0)
	if sun_light:
		sun_light.rotation_degrees = Vector3(-15.0 - daylight * 58.0, fposmod(day_time * 0.12, 360.0), 0.0)
		sun_light.light_energy = 0.12 + daylight * 1.25
		sun_light.light_color = Color(1.0, 0.72 + daylight * 0.24, 0.52 + daylight * 0.42)
	simulation.tick(delta)
	hud_elapsed += delta
	combat_elapsed += delta
	if combat_elapsed >= 1.0:
		combat_elapsed = 0.0
		_simulate_actor_combat(delta)
	if status_label and hud_elapsed >= 1.0:
		hud_elapsed = 0.0
		var selected_text := ""
		if selected_unit:
			selected_text = "\nنیروی انتخاب‌شده: %s | جان: %.0f از %.0f" % [_unit_fa_name(selected_unit.name), float(selected_unit.get_meta("hp", 100.0)), float(selected_unit.get_meta("max_hp", 100.0))]
		status_label.text = simulation.summary() + selected_text
		if event_label and not simulation.event_log.is_empty():
			event_label.text = "آخرین رویداد: " + simulation.event_log[simulation.event_log.size() - 1]
		if faction_label:
			faction_label.text = "همسایگان: " + simulation.diplomacy_summary() + "\nآسیب محاصره: %.0f%% | تهدید: %.0f%% | گرسنگی اژدها: %.0f%%\nقلمرو: رضایت %.0f | ثبات %.0f | بیماری %.0f | اعتبار %.0f\nفرهنگ %.0f | آموزش %.0f | ظرفیت خانه %d | دام %d | آثار باستانی %d\nآب %.0f | سلامت جنگل %.0f%% | رطوبت خاک %.0f%% | خطر آتش‌سوزی %.0f%% (رویداد %d)\nخلق‌وخوی اژدها %.0f%% | سازگاری دشمن %.0f%%\nسامانه‌ها: خاک %.0f | کیفیت آب %.0f | نظم عمومی %.0f | پایداری تجارت %.0f%% | برد اژدها %.0f" % [simulation.siege_damage, simulation.threat, simulation.dragon_hunger, simulation.happiness, simulation.stability, simulation.disease_risk, simulation.reputation, simulation.culture, simulation.education, simulation.housing_capacity, simulation.livestock, simulation.artifacts, simulation.water, simulation.forest_health, simulation.soil_moisture, simulation.wildfire_risk, simulation.wildfire_events, simulation.dragon_temperament, simulation.enemy_adaptation, simulation.idea_systems.state.soil, simulation.idea_systems.state.water_quality, simulation.idea_systems.state.public_order, simulation.idea_systems.state.trade_reliability, simulation.idea_systems.state.dragon_range]
		if population_label:
			population_label.text = _population_report()
	_sync_dragon_visuals()
	var dragon := get_node_or_null("Dragon") as Node3D
	if selected_unit and selected_unit.name == "PlayerRuler":
		selected_unit.position = selected_unit.position.move_toward(ruler_target, delta * 6.0)
	if first_person_view and selected_unit and game_camera and camera_pivot:
		camera_pivot.global_position = selected_unit.global_position + Vector3(0, 1.35, 0)
	if dragon:
		dragon.position.x = 6.0 + sin(day_time * 0.28) * 9.0
		dragon.position.z = -2.0 + cos(day_time * 0.2) * 6.0
		dragon.position.y = 5.0 + sin(day_time * 0.7) * 0.8
		dragon.rotation.z = sin(day_time * 0.7) * 0.08
	for i in range(units.size()):
		var unit := units[i]
		if unit.name != "PlayerRuler":
			_animate_walking_unit(unit, delta)
		if unit.has_meta("district_wanderer"):
			var wanderer_index := int(str(unit.name).get_slice("_", 2))
			var wander_target := Vector3(-12.0 + sin(day_time * 0.24 + wanderer_index) * 22.0, 0.0, 8.0 + cos(day_time * 0.21 + wanderer_index * 1.7) * 17.0)
			unit.position = unit.position.move_toward(wander_target, delta * 1.35)
			if unit.position.distance_to(wander_target) > 0.2:
				unit.look_at(Vector3(wander_target.x, unit.position.y, wander_target.z), Vector3.UP)
			continue
		if unit.name.begins_with("Villager"):
			var person_index := int(unit.name.trim_prefix("Villager_")) - 1
			if person_index >= 0 and person_index < simulation.people.size():
				var person: Dictionary = simulation.people[person_index]
				_update_villager_brain(unit, person, person_index, delta)
				if not bool(person.get("alive", true)):
					unit.visible = false
					continue
				unit.visible = true
				var goal := str(person.get("goal", "work"))
				var target: Vector3 = unit.get_meta("personal_work_target", _job_target(str(person.get("job", "farmer")), person_index))
				match goal:
					"rest":
						target = Vector3(-12.0 + float(person_index % 4) * 7.0, 0, 7.0)
					"find_food":
						target = Vector3(14.0 + float(person_index % 3) * 2.0, 0, 16.0)
					"socialize":
						target = Vector3(-2.0 + float(person_index % 4) * 1.8, 0, 3.0)
					"explore":
						target = Vector3(sin(day_time * 0.1 + float(person_index)) * 55.0, 0, cos(day_time * 0.13 + float(person_index)) * 55.0)
					"seek_healer":
						target = Vector3(28.0, 0, -12.0)
					"play":
						target = Vector3(-8.0 + float(person_index % 5) * 3.0, 0, 10.0 + float(person_index % 3) * 2.0)
				unit.position = unit.position.move_toward(target, delta * (2.15 if goal == "work" else 1.55))
				if unit.position.distance_to(target) > 0.2:
					unit.look_at(Vector3(target.x, unit.position.y, target.z), Vector3.UP)
	if dragon:
		var wings = dragon.get_meta("wing_nodes", [])
		if wings.size() == 2:
			wings[0].rotation.z = sin(day_time * 7.0) * 0.32
			wings[1].rotation.z = -sin(day_time * 7.0) * 0.32
	_update_trade_caravans(delta)
	_animate_water_features()



func _animate_water_features() -> void:
	var flow := get_node_or_null("WaterfallFlow") as Node3D
	if flow:
		flow.position.x = 61.0 + sin(day_time * 2.4) * 0.16
		flow.scale.x = 1.0 + sin(day_time * 3.1) * 0.045
	var spring_water := get_node_or_null("ForestSpringWater") as Node3D
	if spring_water:
		spring_water.position.y = 0.72 + sin(day_time * 2.0) * 0.035
		spring_water.scale = Vector3.ONE * (1.0 + sin(day_time * 1.6) * 0.012)

func _update_trade_caravans(delta: float) -> void:
	for child in get_children():
		if not child is Node3D or not str(child.name).begins_with("TradeCaravan_"):
			continue
		var caravan := child as Node3D
		var origin: Vector3 = caravan.get_meta("trade_origin", Vector3(-12.0, 0.0, 0.0))
		var destination: Vector3 = caravan.get_meta("trade_destination", Vector3(44.0, 0.0, 26.0))
		var returning := bool(caravan.get_meta("trade_returning", false))
		var target := origin if returning else destination
		caravan.position = caravan.position.move_toward(target, delta * 4.5)
		if caravan.position.distance_to(target) < 0.35:
			if returning:
				caravan.queue_free()
			else:
				caravan.set_meta("trade_returning", true)


func _sync_dragon_visuals() -> void:
	var wanted := mini(simulation.dragon_count, 4)
	for index in range(1, wanted):
		var dragon_name := "Dragon_%d" % index
		if get_node_or_null(dragon_name) != null:
			continue
		var dragon := Node3D.new()
		dragon.name = dragon_name
		var body := MeshInstance3D.new()
		var body_mesh := SphereMesh.new()
		body_mesh.radius = 0.48 if index > 0 else 1.1
		body_mesh.height = 0.96 if index > 0 else 2.2
		body.mesh = body_mesh
		body.material_override = _mat(Color(0.28 + 0.08 * index, 0.12, 0.08))
		dragon.add_child(body)
		var wing_l := _box(dragon, "LeftWing", Vector3(-0.65, 0.0, 0), Vector3(0.8, 0.08, 0.55), _mat(Color(0.18, 0.06, 0.05)))
		var wing_r := _box(dragon, "RightWing", Vector3(0.65, 0.0, 0), Vector3(0.8, 0.08, 0.55), _mat(Color(0.18, 0.06, 0.05)))
		dragon.set_meta("wing_nodes", [wing_l, wing_r])
		dragon.set_meta("dragon_index", index)
		dragon.position = Vector3(6.0 + index * 2.0, 3.0 + index, -2.0)
		add_child(dragon)
	for child in get_children():
		if child is Node3D and str(child.name).begins_with("Dragon_"):
			var index := int(str(child.name).trim_prefix("Dragon_"))
			child.visible = index < wanted
			if child.visible:
				child.position.x = 6.0 + sin(day_time * (0.22 + index * 0.03) + index) * (8.0 + index * 2.0)
				child.position.z = -2.0 + cos(day_time * 0.19 + index) * (5.0 + index)
				child.position.y = 3.0 + index + sin(day_time * 0.6 + index) * 0.6
				var wings = child.get_meta("wing_nodes", [])
				if wings.size() == 2:
					wings[0].rotation.z = sin(day_time * 6.0 + index) * 0.3
					wings[1].rotation.z = -sin(day_time * 6.0 + index) * 0.3

func _population_report() -> String:
	var working := 0
	var resting := 0
	var hungry := 0
	var socializing := 0
	var children := 0
	var explorers := 0
	var living := 0
	for person in simulation.people:
		if not bool(person.get("alive", true)):
			continue
		living += 1
		var age := int(person.get("age", 18))
		if age < 13:
			children += 1
		var goal := str(person.get("goal", "work"))
		match goal:
			"rest":
				resting += 1
			"find_food":
				hungry += 1
			"socialize":
				socializing += 1
			"explore":
				explorers += 1
			_:
				working += 1
	return "قلمرو زنده | ساکنان %d | کودکان %d\nرفتار هوشمند: کار %d • استراحت %d • جست‌وجوی غذا %d • معاشرت %d • اکتشاف %d\nمأموریت: %s (%s)%s" % [living, children, working, resting, hungry, socializing, explorers, simulation.quest_title(), simulation.quest_progress_text(), " — تکمیل شد؛ پاداش بگیر!" if simulation.quest_completed else ""]

func _simulate_actor_combat(delta: float) -> void:
	var raider := get_node_or_null("Raider") as Node3D
	var ruler := get_node_or_null("PlayerRuler") as Node3D
	if raider == null or ruler == null:
		return
	var distance := raider.global_position.distance_to(ruler.global_position)
	if distance > 2.4:
		var direction := ruler.global_position - raider.global_position
		direction.y = 0.0
		if direction.length_squared() > 0.01:
			raider.position += direction.normalized() * delta * 1.2
			raider.look_at(Vector3(ruler.global_position.x, raider.global_position.y, ruler.global_position.z), Vector3.UP)
	else:
		var next_hp := maxf(0.0, float(ruler.get_meta("hp", 1000.0)) - delta * 10.0)
		ruler.set_meta("hp", next_hp)
		if next_hp <= 0.0:
			simulation._log("The ruler was defeated. Reload a save to continue.")


# Living NPC loop: needs, daily routine, social behaviour and changing destinations.
# Every villager gets an independent decision timer so crowds do not move in lockstep.
func _animate_walking_unit(unit: Node3D, delta: float) -> void:
	var phase := float(unit.get_meta("gait_phase", 0.0)) + delta * 8.0
	unit.set_meta("gait_phase", phase)
	var arms = unit.get_meta("arm_nodes", [])
	var legs = unit.get_meta("leg_nodes", [])
	var swing := sin(phase) * 0.42
	for index in range(arms.size()):
		var arm := arms[index] as Node3D
		if arm:
			arm.rotation.z = (-0.12 if index == 0 else 0.12) + swing * (1.0 if index == 0 else -1.0)
	for index in range(legs.size()):
		var leg := legs[index] as Node3D
		if leg:
			leg.rotation.x = swing * (1.0 if index == 0 else -1.0)


func _update_villager_brain(unit: Node3D, person: Dictionary, person_index: int, delta: float) -> void:
	var decision_timer := float(unit.get_meta("decision_timer", randf_range(1.0, 4.0)))
	decision_timer -= delta
	if decision_timer > 0.0:
		unit.set_meta("decision_timer", decision_timer)
		return
	unit.set_meta("decision_timer", randf_range(2.0, 5.0))
	var hunger := float(person.get("hunger", 0.0))
	var fatigue := float(person.get("fatigue", 0.0))
	var health := float(person.get("health", 100.0))
	var social := float(person.get("social", 60.0))
	var age := int(person.get("age", 18))
	var current_goal := str(person.get("goal", "work"))
	# Needs rise and fall over time; villagers stop working to satisfy urgent needs.
	hunger = clampf(hunger + randf_range(0.2, 1.1), 0.0, 100.0)
	fatigue = clampf(fatigue + randf_range(0.15, 0.8), 0.0, 100.0)
	social = clampf(social - randf_range(0.1, 0.6), 0.0, 100.0)
	if current_goal == "find_food":
		hunger = maxf(0.0, hunger - randf_range(8.0, 18.0))
		var inventory: Dictionary = person.get("inventory", {})
		if inventory.is_empty():
			inventory = {"food": 0.0, "wood": 0.0}
		person["inventory"] = inventory
		inventory["food"] = minf(3.0, float(inventory.get("food", 0.0)) + 0.25)
	elif current_goal == "rest":
		fatigue = maxf(0.0, fatigue - randf_range(8.0, 16.0))
	elif current_goal == "socialize":
		social = minf(100.0, social + randf_range(7.0, 14.0))
	person["hunger"] = hunger
	person["fatigue"] = fatigue
	person["social"] = social
	if health < 45.0:
		person["goal"] = "seek_healer"
	elif hunger > 68.0:
		person["goal"] = "find_food"
	elif fatigue > 78.0:
		person["goal"] = "rest"
	elif social < 24.0 and age >= 13:
		person["goal"] = "socialize"
	elif age < 13:
		person["goal"] = "play"
	elif randf() < 0.18:
		person["goal"] = "explore"
	else:
		person["goal"] = "work"
	# Avoid everyone marching to one exact point: each person has a unique work spot.
	var job_target := _job_target(str(person.get("job", "farmer")), person_index)
	var offset := Vector3(randf_range(-2.2, 2.2), 0.0, randf_range(-2.2, 2.2))
	unit.set_meta("personal_work_target", job_target + offset)
	person["memory"] = "هدف: " + str(person.get("goal", "work"))


func _job_target(job: String, index: int) -> Vector3:
	var lane := float(index % 5) * 2.2
	match job:
		"farmer", "hunter":
			return Vector3(14.0 + lane, 0.0, 16.0)
		"woodcutter":
			return Vector3(-45.0 + lane, 0.0, 30.0)
		"miner":
			return Vector3(-24.0 + lane, 0.0, -24.0)
		"builder":
			return Vector3(0.0 + lane, 0.0, -12.0)
		"guard", "soldier":
			return Vector3(-8.0 + lane, 0.0, -21.0)
		"scout":
			return Vector3(35.0 + lane, 0.0, 20.0)
		"merchant":
			return Vector3(0.0 + lane, 0.0, 4.0)
		"healer":
			return Vector3(0.0 + lane, 0.0, 0.0)
	return Vector3(-7.0 + lane, 0.0, 2.0)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			drag_active = true
			last_pointer = event.position
			moved_pointer = false
		else:
			drag_active = false
			if not moved_pointer:
				_handle_tap(event.position)
	elif event is InputEventScreenDrag:
		if drag_active:
			_orbit_camera(event.position - last_pointer)
			last_pointer = event.position
			moved_pointer = true
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			drag_active = true
			last_pointer = event.position
			moved_pointer = false
		else:
			drag_active = false
			if not moved_pointer:
				_handle_tap(event.position)
	elif event is InputEventMouseMotion and drag_active and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_orbit_camera(event.position - last_pointer)
		last_pointer = event.position
		moved_pointer = true

func _orbit_camera(delta: Vector2) -> void:
	if camera_pivot == null or game_camera == null:
		return
	if first_person_view:
		camera_pivot.rotation.y -= delta.x * 0.006
		camera_pitch = clampf(camera_pitch - delta.y * 0.004, -1.15, 1.15)
		game_camera.rotation = Vector3(camera_pitch, 0.0, 0.0)
	else:
		camera_pivot.rotation.y -= delta.x * 0.006
		var offset := game_camera.position
		offset.y = clampf(offset.y - delta.y * 0.12, 12.0, 42.0)
		game_camera.position = offset
		game_camera.look_at(camera_pivot.global_position, Vector3.UP)

func _handle_tap(screen_pos: Vector2) -> void:
	var nearest := _find_nearest_unit(screen_pos)
	if nearest:
		selected_unit = nearest
		if status_label:
			status_label.text = simulation.summary() + "\nنیروی انتخاب‌شده: %s" % _unit_fa_name(nearest.name)
		return
	if game_camera:
		var origin := game_camera.project_ray_origin(screen_pos)
		var direction := game_camera.project_ray_normal(screen_pos)
		if absf(direction.y) > 0.001:
			var distance := -origin.y / direction.y
			if distance > 0.0:
				var point := origin + direction * distance
				if absf(point.x) < WORLD_SIZE * 0.48 and absf(point.z) < WORLD_SIZE * 0.48:
					ruler_target = Vector3(point.x, 0.0, point.z)

func _find_nearest_unit(screen_pos: Vector2) -> Node3D:
	if game_camera == null:
		return null
	var nearest: Node3D
	var best := INF
	for unit in units:
		if not is_instance_valid(unit):
			continue
		var distance := game_camera.unproject_position(unit.global_position + Vector3.UP).distance_to(screen_pos)
		if distance < 65.0 and distance < best:
			best = distance
			nearest = unit
	return nearest


func _unit_fa_name(unit_name: String) -> String:
	if unit_name == "PlayerRuler":
		return "فرمانروا"
	if unit_name == "Raider":
		return "مهاجم"
	if unit_name.begins_with("Villager_"):
		return "روستایی " + unit_name.trim_prefix("Villager_")
	return unit_name
