extends Node3D

# First playable migration slice. This is intentionally isolated from the shipped LibGDX app.
# World systems will be replaced/expanded incrementally after the Android export is verified.

const WORLD_SIZE := 72.0
var day_time := 0.0
var selected_unit: Node3D
var status_label: Label
var units: Array[Node3D] = []
const SIMULATION_SCRIPT = preload("res://scripts/demon_simulation.gd")
var simulation = SIMULATION_SCRIPT.new()
var hud_elapsed := 0.0

func _ready() -> void:
	_build_environment()
	_build_ground()
	_build_settlement()
	_build_forest()
	_build_units()
	_build_ui()
	_setup_camera()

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
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	add_child(sun)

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
	# Keep and corner towers form a closed defensive footprint.
	_box(self, "KeepBase", Vector3(0, 1.0, -12), Vector3(9, 2, 8), stone)
	_box(self, "KeepUpper", Vector3(0, 3.0, -12), Vector3(6.8, 2.4, 6.2), dark_stone)
	_box(self, "KeepRoof", Vector3(0, 4.55, -12), Vector3(7.5, 0.7, 6.8), roof)
	for x in [-11.0, 11.0]:
		for z in [-21.0, -3.0]:
			_box(self, "Wall", Vector3(x * 0.5, 1.0, z), Vector3(1.0, 2.0, 18.0), stone)
			_box(self, "CornerTower", Vector3(x * 0.5, 2.0, z), Vector3(2.2, 4.0, 2.2), dark_stone)
	_box(self, "FrontWall", Vector3(0, 1.0, -21), Vector3(11.0, 2.0, 1.0), stone)
	_box(self, "BackWall", Vector3(0, 1.0, -3), Vector3(11.0, 2.0, 1.0), stone)
	# Gate gap is left in the front wall for a visible entrance.
	_box(self, "GateLeft", Vector3(-4.8, 1.0, -21), Vector3(1.4, 2.0, 1.0), stone)
	_box(self, "GateRight", Vector3(4.8, 1.0, -21), Vector3(1.4, 2.0, 1.0), stone)
	_build_house(Vector3(-12, 0, 7), wood, roof, "Workshop")
	_build_house(Vector3(12, 0, 8), _mat(Color(0.48, 0.34, 0.20)), roof, "Farmhouse")
	_box(self, "FarmField", Vector3(17, 0.04, 16), Vector3(12, 0.08, 9), _mat(Color(0.28, 0.22, 0.12)))
	for i in range(7):
		_box(self, "CropRow", Vector3(12.5 + float(i) * 1.45, 0.14, 16), Vector3(0.25, 0.16, 7.5), _mat(Color(0.47, 0.49, 0.20)))

func _build_house(pos: Vector3, wall_mat: Material, roof_mat: Material, label: String) -> void:
	_box(self, label + "Body", pos + Vector3(0, 1.1, 0), Vector3(5.0, 2.2, 4.2), wall_mat)
	_box(self, label + "Roof", pos + Vector3(0, 2.55, 0), Vector3(5.8, 0.65, 5.0), roof_mat)

func _build_forest() -> void:
	var trunk_mat := _mat(Color(0.24, 0.15, 0.09))
	var leaf_mat := _mat(Color(0.12, 0.25, 0.15))
	for i in range(30):
		var x := -30.0 + float((i * 17) % 61)
		var z := -30.0 + float((i * 23) % 61)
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
	for i in range(5):
		var unit := _make_unit("Villager_%d" % (i + 1), Color(0.72, 0.57, 0.34), Vector3(-7.0 + i * 3.5, 0, 2.0 + (i % 2) * 2.0))
		units.append(unit)
	var ruler := _make_unit("PlayerRuler", Color(0.18, 0.48, 0.88), Vector3(0, 0, 0))
	units.append(ruler)
	selected_unit = ruler
	var raider := _make_unit("Raider", Color(0.68, 0.15, 0.12), Vector3(0, 0, 27))
	units.append(raider)
	var dragon := MeshInstance3D.new()
	dragon.name = "Dragon"
	var dragon_mesh := SphereMesh.new()
	dragon_mesh.radius = 1.1
	dragon_mesh.height = 2.2
	dragon.mesh = dragon_mesh
	dragon.position = Vector3(6, 5.2, -2)
	dragon.material_override = _mat(Color(0.55, 0.12, 0.09))
	add_child(dragon)
	var wing_l := _box(dragon, "LeftWing", Vector3(-1.2, 0.1, 0), Vector3(1.6, 0.12, 1.1), _mat(Color(0.32, 0.07, 0.06)))
	var wing_r := _box(dragon, "RightWing", Vector3(1.2, 0.1, 0), Vector3(1.6, 0.12, 1.1), _mat(Color(0.32, 0.07, 0.06)))
	dragon.set_meta("wing_nodes", [wing_l, wing_r])

func _make_unit(unit_name: String, color: Color, pos: Vector3) -> Node3D:
	var root := Node3D.new()
	root.name = unit_name
	root.position = pos
	add_child(root)
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.42
	capsule.height = 1.55
	body.mesh = capsule
	body.position.y = 0.78
	body.material_override = _mat(color)
	root.add_child(body)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.31
	head_mesh.height = 0.62
	head.mesh = head_mesh
	head.position.y = 1.72
	head.material_override = _mat(Color(0.72, 0.54, 0.40))
	root.add_child(head)
	return root

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "HUD"
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(18, 18)
	panel.custom_minimum_size = Vector2(330, 112)
	layer.add_child(panel)
	var column := VBoxContainer.new()
	panel.add_child(column)
	var title := Label.new()
	title.text = "DEMON  |  GODOT MIGRATION"
	title.add_theme_font_size_override("font_size", 20)
	column.add_child(title)
	status_label = Label.new()
	status_label.text = simulation.summary()
	column.add_child(status_label)
	var hint := Label.new()
	hint.text = "Tap a unit to select it. Drag to orbit camera."
	column.add_child(hint)
	var info := Label.new()
	info.text = "Prototype build — separate from the current release"
	info.add_theme_color_override("font_color", Color(0.95, 0.72, 0.42))
	column.add_child(info)

func _setup_camera() -> void:
	var pivot := Node3D.new()
	pivot.name = "CameraPivot"
	pivot.position = Vector3(0, 0, 0)
	add_child(pivot)
	var camera := Camera3D.new()
	camera.position = Vector3(28, 25, 34)
	pivot.add_child(camera)
	# Node3D.look_at() requires the camera to be inside the scene tree.
	camera.look_at(Vector3(0, 0, 0), Vector3.UP)
	camera.current = true

func _process(delta: float) -> void:
	day_time += delta
	simulation.tick(delta)
	hud_elapsed += delta
	if status_label and hud_elapsed >= 1.0:
		hud_elapsed = 0.0
		var selected_text := ""
		if selected_unit:
			selected_text = "\\nSelected: %s | HP: 100 | Goal: %s" % [selected_unit.name, "ruler" if selected_unit.name == "PlayerRuler" else "idle"]
		status_label.text = simulation.summary() + selected_text
	var dragon := get_node_or_null("Dragon")
	if dragon:
		dragon.position.x = 6.0 + sin(day_time * 0.28) * 9.0
		dragon.position.z = -2.0 + cos(day_time * 0.2) * 6.0
		dragon.position.y = 5.0 + sin(day_time * 0.7) * 0.8
		dragon.rotation.z = sin(day_time * 0.7) * 0.08
	for i in range(units.size()):
		var unit := units[i]
		if unit.name.begins_with("Villager"):
			unit.position.x += sin(day_time * 0.35 + i) * delta * 0.35
			unit.position.z += cos(day_time * 0.28 + i) * delta * 0.25

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		_select_nearest_unit(event.position)
	elif event is InputEventMouseButton and event.pressed:
		_select_nearest_unit(event.position)

func _select_nearest_unit(screen_pos: Vector2) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	var origin := camera.project_ray_origin(screen_pos)
	var direction := camera.project_ray_normal(screen_pos)
	var nearest: Node3D
	var best := INF
	for unit in units:
		var distance := origin.distance_to(unit.global_position)
		var projected := camera.unproject_position(unit.global_position + Vector3.UP)
		var screen_distance := projected.distance_to(screen_pos)
		if screen_distance < 65.0 and distance < best:
			best = distance
			nearest = unit
	if nearest:
		selected_unit = nearest
		if status_label:
			status_label.text = "%s\\n%s" % [simulation.summary(), "Selected: %s | HP: 100 | State: %s" % [nearest.name, "idle"]]
