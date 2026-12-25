extends RefCounted

# 100 authored creative landmarks. These are visible 3D scene objects, grouped as themed places rather than UI-only idea flags.
const GROUPS := [["MoonflowerGarden","SilverRoseBeds","FireflyLanternWalk","ButterflyMeadow","HerbalistCircle","CrystalFlowerPlanters","SunDialGarden","PetalMosaic","QuietBenchGrove","DewstoneFountain"],["OldKingMemorial","TwinLionStatues","HeroesColumn","AncientRunePillar","VictoryObelisk","FallenCrownMonument","RoyalBannerSquare","GuardianSphinx","StonePoetSeat","EchoBellTower"],["DragonScaleGarden","EmberShrine","DragonEggSanctum","WingedSentinel","AshenFireBowl","DrakeTotem","ObsidianNestRocks","DragonKeeperHut","SkyWatcherPost","WarmStonePerch"],["CaravanRestCamp","MerchantCanopy","PackAnimalTrough","TravelersFire","RoadsideWell","WayfarerSign","WheelwrightStand","SupplyCrates","CaravanBell","RoadsideInnSign"],["RuinedWatchtower","BrokenArchway","ForgottenGate","MossyPillars","CollapsedWall","BuriedStatue","AncientWell","RuneStonePath","LostKingTomb","RuinsLantern"],["RiverReedGarden","FishermansPier","NetDryingRack","StoneSteppingWay","WaterLilyPond","HeronPerch","RiverPebbleCircle","FishingHut","RiversideBench","TideMarker"],["FestivalPavilion","ColorfulPennants","DrumStage","BonfireCircle","DanceGround","FeastTables","LanternArch","FlowerGarlands","StorytellerSeat","FestivalTotem"],["FrontierSignalFire","ScoutLookout","TrailMarkerNorth","TrailMarkerEast","HiddenSupplyCache","BorderStone","RangerLeanTo","HawkPerch","SignalHornStand","NightWatchLantern"],["OrchardBeeHives","AppleCrateStand","BeeSkepRow","FruitPress","SeedExchangeTable","CompostMound","RainBarrel","IrrigationWheel","GardenScarecrow","HarvestBlessingStone"],["StarMapObelisk","AstronomersPlatform","MoonGate","FourSeasonPillars","DreamingDragonStatue","CrystalWaystones","WhisperingArch","SkyLanternCourt","FallenMeteorStone","RealmWonderPedestal"]]
const BASES := [[-67,42],[-48,60],[-23,63],[2,66],[28,62],[53,57],[68,35],[66,-10],[-68,-13],[43,-63]]
const TYPES := ["garden","monument","dragon","camp","ruins","river","festival","frontier","orchard","mystic"]

static func apply(world) -> void:
	var root := Node3D.new()
	root.name = "OneHundredCreativeLandmarks"
	root.set_meta("implemented_idea_count", 100)
	world.add_child(root)
	var created := 0
	for group_index in range(GROUPS.size()):
		var group_root := Node3D.new()
		group_root.name = "CreativeDistrict_%02d_%s" % [group_index + 1, TYPES[group_index]]
		group_root.position = Vector3(float(BASES[group_index][0]), 0.0, float(BASES[group_index][1]))
		root.add_child(group_root)
		for item_index in range(GROUPS[group_index].size()):
			var feature_name: String = str(GROUPS[group_index][item_index])
			var local_pos := Vector3(float(item_index % 5) * 2.5 - 5.0, 0.0, float(int(item_index / 5)) * 3.2 - 1.6)
			_spawn_landmark(group_root, feature_name, local_pos, TYPES[group_index], group_index, item_index)
			created += 1
	root.set_meta("created_landmark_count", created)

static func _material(color: Color, glow := false) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.78
	if glow:
		mat.emission_enabled = true
		mat.emission = color * 0.45
	return mat

static func _mesh(parent: Node3D, name: String, mesh: Mesh, pos: Vector3, mat: Material) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = name
	node.mesh = mesh
	node.position = pos
	node.material_override = mat
	parent.add_child(node)
	return node

static func _spawn_landmark(parent: Node3D, feature_name: String, pos: Vector3, kind: String, group_index: int, item_index: int) -> void:
	var root := Node3D.new()
	root.name = feature_name
	root.position = pos
	root.set_meta("creative_idea", feature_name)
	parent.add_child(root)
	var stone := _material(Color(0.38, 0.39, 0.37))
	var wood := _material(Color(0.30, 0.18, 0.10))
	var leaf := _material(Color(0.18 + float(item_index % 3) * 0.035, 0.34, 0.16))
	var accent_colors := [Color(0.80, 0.24, 0.20), Color(0.94, 0.66, 0.20), Color(0.22, 0.67, 0.78), Color(0.66, 0.42, 0.82), Color(0.86, 0.77, 0.52)]
	var accent: Material = _material(accent_colors[posmod(group_index + item_index, accent_colors.size())], kind in ["festival", "mystic", "dragon"])
	var base := BoxMesh.new()
	base.size = Vector3(1.7, 0.22, 1.5)
	_mesh(root, "StoneOrTimberBase", base, Vector3(0, 0.11, 0), stone if kind in ["monument", "ruins", "mystic"] else wood)
	match kind:
		"garden", "orchard":
			var trunk_mesh := CylinderMesh.new()
			trunk_mesh.top_radius = 0.12
			trunk_mesh.bottom_radius = 0.20
			trunk_mesh.height = 1.5
			_mesh(root, "PlantStem", trunk_mesh, Vector3(0, 0.9, 0), wood)
			var crown := SphereMesh.new()
			crown.radius = 0.85 if kind == "garden" else 0.72
			crown.height = 1.3
			_mesh(root, "LeafCanopy", crown, Vector3(0, 1.85, 0), leaf)
			for j in range(3):
				var bloom := SphereMesh.new()
				bloom.radius = 0.17
				bloom.height = 0.28
				_mesh(root, "Bloom_%d" % j, bloom, Vector3(-0.45 + float(j) * 0.45, 1.55 + float(j % 2) * 0.22, 0.45), accent)
		"monument", "ruins", "mystic":
			var pillar := CylinderMesh.new()
			pillar.top_radius = 0.35 if kind != "mystic" else 0.22
			pillar.bottom_radius = 0.55
			pillar.height = 2.4 + float(item_index % 3) * 0.55
			_mesh(root, "CarvedPillar", pillar, Vector3(0, pillar.height * 0.5 + 0.2, 0), stone)
			var crown := BoxMesh.new()
			crown.size = Vector3(1.2, 0.28, 1.2)
			_mesh(root, "Capstone", crown, Vector3(0, pillar.height + 0.45, 0), accent)
			if kind == "ruins":
				var broken := BoxMesh.new()
				broken.size = Vector3(1.8, 0.35, 0.4)
				var beam := _mesh(root, "FallenBeam", broken, Vector3(0.7, 0.65, 0.45), wood)
				beam.rotation.z = 0.45
		"dragon":
			var nest := CylinderMesh.new()
			nest.top_radius = 1.0
			nest.bottom_radius = 1.25
			nest.height = 0.45
			_mesh(root, "ScaleStoneNest", nest, Vector3(0, 0.35, 0), stone)
			var egg := SphereMesh.new()
			egg.radius = 0.42
			egg.height = 0.78
			_mesh(root, "GlowingDragonRelic", egg, Vector3(0, 0.85, 0), accent)
			for wing_side in [-1.0, 1.0]:
				var wing := BoxMesh.new()
				wing.size = Vector3(0.16, 0.85, 1.15)
				var wing_node := _mesh(root, "RelicWing_%s" % str(wing_side), wing, Vector3(wing_side * 0.72, 0.8, 0), accent)
				wing_node.rotation.z = wing_side * -0.55
		"camp", "frontier", "festival":
			var pole := CylinderMesh.new()
			pole.top_radius = 0.07
			pole.bottom_radius = 0.11
			pole.height = 2.4
			_mesh(root, "WoodPole", pole, Vector3(0, 1.2, 0), wood)
			var banner := BoxMesh.new()
			banner.size = Vector3(1.25, 0.8, 0.12)
			_mesh(root, "ClothOrCanopy", banner, Vector3(0.55, 2.0, 0), accent)
			var flame := SphereMesh.new()
			flame.radius = 0.32
			flame.height = 0.65
			_mesh(root, "LanternOrFire", flame, Vector3(0, 0.72, 0.45), _material(Color(1.0, 0.42, 0.08), true))
		"river":
			var deck := BoxMesh.new()
			deck.size = Vector3(2.0, 0.18, 1.5)
			_mesh(root, "PierOrSteppingDeck", deck, Vector3(0, 0.3, 0), wood)
			for j in range(3):
				var post := CylinderMesh.new()
				post.top_radius = 0.08
				post.bottom_radius = 0.1
				post.height = 0.8
				_mesh(root, "ReedOrPierPost_%d" % j, post, Vector3(-0.65 + float(j) * 0.65, 0.65, -0.5), leaf)
		_ :
			var orb := SphereMesh.new()
			orb.radius = 0.5
			orb.height = 0.95
			_mesh(root, "WonderOrb", orb, Vector3(0, 1.0, 0), accent)
			var ring := TorusMesh.new()
			ring.inner_radius = 0.65
			ring.outer_radius = 0.78
			_mesh(root, "WonderRing", ring, Vector3(0, 1.0, 0), stone)

static func count_ideas(world) -> int:
	var root := world.get_node_or_null("OneHundredCreativeLandmarks")
	if root == null:
		return 0
	return int(root.get_meta("created_landmark_count", 0))
