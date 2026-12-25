package com.demon.realm

import com.badlogic.gdx.ApplicationAdapter
import com.badlogic.gdx.Gdx
import com.badlogic.gdx.graphics.Color
import com.badlogic.gdx.graphics.GL20
import com.badlogic.gdx.graphics.PerspectiveCamera
import com.badlogic.gdx.graphics.VertexAttributes
import com.badlogic.gdx.graphics.g3d.Environment
import com.badlogic.gdx.graphics.g3d.Model
import com.badlogic.gdx.graphics.g3d.ModelBatch
import com.badlogic.gdx.graphics.g3d.ModelInstance
import com.badlogic.gdx.graphics.g3d.attributes.ColorAttribute
import com.badlogic.gdx.graphics.g3d.attributes.TextureAttribute
import com.badlogic.gdx.graphics.g3d.environment.DirectionalLight
import com.badlogic.gdx.graphics.g3d.utils.ModelBuilder
import com.badlogic.gdx.graphics.g3d.Material
import com.badlogic.gdx.graphics.Pixmap
import com.badlogic.gdx.graphics.Texture
import com.badlogic.gdx.math.MathUtils
import com.badlogic.gdx.math.Vector3
import kotlin.random.Random

private data class Enemy3D(var x: Float, var z: Float, var hp: Int = 3, val model: ModelInstance, val head: ModelInstance, var attackCooldown: Float = 0f, val isBoss: Boolean = false)
private data class DefenseTower3D(val x: Float, val z: Float, var level: Int = 1, val type: String = "کماندار", val visuals: MutableList<ModelInstance> = mutableListOf())
private data class Bolt3D(var x: Float, var z: Float, val target: Enemy3D, val model: ModelInstance, val damage: Int)
private data class VillageWallSegment(val x: Float, val z: Float, val instance: ModelInstance, var hp: Int = 100, var repair: Float = 0f)
private data class RealmResident(val homeX: Float, val homeZ: Float, var x: Float, var z: Float, var tx: Float, var tz: Float, val body: ModelInstance, val head: ModelInstance, var timer: Float = 0f)
private data class RealmTraveller(val realm: Int, var progress: Float, var direction: Float, val body: ModelInstance, val head: ModelInstance)
private data class Cavalry3D(var x: Float, var z: Float, var cooldown: Float, val horse: ModelInstance, val neck: ModelInstance, val head: ModelInstance, val rider: ModelInstance, val riderHead: ModelInstance)
private data class Dragonling3D(var x: Float, var z: Float, var attackCooldown: Float = 0f, val body: ModelInstance, val head: ModelInstance, val wingLeft: ModelInstance, val wingRight: ModelInstance, val tail: ModelInstance)
private data class TreeSway3D(val instance: ModelInstance, val x: Float, val y: Float, val z: Float, val scaleX: Float, val scaleY: Float, val scaleZ: Float, val phase: Float)

private data class VoxelBlock3D(
    val id: String,
    val kind: String,
    val x: Float,
    val z: Float,
    val instance: ModelInstance,
    val placedByPlayer: Boolean
)

private data class Person3D(
    var kind: String,
    var x: Float,
    var z: Float,
    var tx: Float,
    var tz: Float,
    var destinationX: Float = tx,
    var destinationZ: Float = tz,
    var gateTransit: Boolean = false,
    var phase: Float = Random.nextFloat() * 6.28f,
    val body: ModelInstance,
    val head: ModelInstance,
    val legs: ModelInstance,
    val arms: ModelInstance,
    val shadow: ModelInstance,
    val helmet: ModelInstance?,
    val shield: ModelInstance?,
    val weapon: ModelInstance?,
    val goalMarker: ModelInstance?,
    var hunger: Float = Random.nextFloat() * 18f,
    var morale: Float = 65f,
    var thoughtTimer: Float = 0f,
    var goal: String = "گشت روزانه",
    var lastMemory: String = "خانه و محل کار را می‌شناسد"
)

class DemonGame : ApplicationAdapter() {
    private lateinit var camera: PerspectiveCamera
    private lateinit var batch: ModelBatch
    private lateinit var env: Environment
    private lateinit var warmSunLight: DirectionalLight
    private lateinit var coolFillLight: DirectionalLight
    private lateinit var builder: ModelBuilder
    private lateinit var groundModel: Model
    private lateinit var groundTexture: Texture
    private lateinit var stoneTexture: Texture
    private lateinit var woodTexture: Texture
    private lateinit var houseRoofModel: Model
    private lateinit var doorModel: Model
    private lateinit var houseWindowModel: Model
    private lateinit var timberBeamModel: Model
    private lateinit var windowFrameModel: Model
    private lateinit var roofRidgeModel: Model
    private lateinit var farmFurrowModel: Model
    private lateinit var cropSproutModel: Model
    private lateinit var grassTuftModel: Model
    private lateinit var guardHelmetModel: Model
    private lateinit var guardShieldModel: Model
    private lateinit var guardWeaponModel: Model
    private lateinit var leatherStrapModel: Model
    private lateinit var workerMarkerModel: Model
    private lateinit var guardMarkerModel: Model
    private lateinit var scoutMarkerModel: Model
    private lateinit var rainDropModel: Model
    private lateinit var snowFlakeModel: Model
    private val rainParticles = mutableListOf<ModelInstance>()
    private val treeSwayInstances = mutableListOf<TreeSway3D>()
    private val snowParticles = mutableListOf<ModelInstance>()
    private lateinit var stonePaverModel: Model
    private lateinit var bushModel: Model
    private lateinit var tileA: Model
    private lateinit var tileB: Model
    private lateinit var voxelWoodBlockModel: Model
    private lateinit var voxelDirtBlockModel: Model
    private lateinit var voxelCrystalBlockModel: Model
    private val voxelBlocks = mutableListOf<VoxelBlock3D>()
    private val minedVoxelIds = mutableSetOf<String>()
    private lateinit var wallModel: Model
    private lateinit var platformModel: Model
    private lateinit var throneBaseModel: Model
    private lateinit var towerModel: Model
    private lateinit var towerDarkModel: Model
    private lateinit var towerFloorModel: Model
    private lateinit var roofModel: Model
    private lateinit var spikeModel: Model
    private lateinit var enemyModel: Model
    private lateinit var enemyHeadModel: Model
    private lateinit var defenseTowerModel: Model
    private lateinit var towerBaseModel: Model
    private lateinit var towerDeckModel: Model
    private lateinit var crenelModel: Model
    private lateinit var campModel: Model
    private lateinit var houseModel: Model
    private lateinit var fountainModel: Model
    private lateinit var farmModel: Model
    private lateinit var workshopModel: Model
    private lateinit var kitchenModel: Model
    private lateinit var villageWallModel: Model
    private lateinit var archerPostModel: Model
    private lateinit var boltModel: Model
    private lateinit var blackMagicModel: Model
    private lateinit var orbModel: Model
    private lateinit var treeModel: Model
    private lateinit var treeTrunkModel: Model
    private lateinit var treeCrownModel: Model
    private lateinit var treeUpperCrownModel: Model
    private lateinit var windowGlowModel: Model
    private lateinit var bannerModel: Model
    private lateinit var roadModel: Model
    private lateinit var mineModel: Model
    private lateinit var oreModel: Model
    private lateinit var ironOreModel: Model
    private lateinit var stoneOreModel: Model
    private lateinit var goldOreModel: Model
    private lateinit var forgeModel: Model
    private lateinit var forgeRoofModel: Model
    private lateinit var anvilModel: Model
    private lateinit var chimneyModel: Model
    private lateinit var horseBodyModel: Model
    private lateinit var horseHeadModel: Model
    private lateinit var riderModel: Model
    private lateinit var riderHeadModel: Model
    private val cavalry = mutableListOf<Cavalry3D>()
    private var godView = true
    private var simulationSpeed = 1f
    private lateinit var dragonSnoutModel: Model
    private lateinit var dragonHornModel: Model
    private lateinit var dragonSpikeModel: Model
    private lateinit var dragonBodyModel: Model
    private lateinit var dragonWingModel: Model
    private lateinit var dragonHeadModel: Model
    private lateinit var dragonTailModel: Model
    private lateinit var dragonNeckModel: Model
    private lateinit var dragonLegModel: Model
    private lateinit var dragonEyeModel: Model
    private lateinit var dragonJawModel: Model
    private lateinit var dragonNeck: ModelInstance
    private lateinit var dragonJaw: ModelInstance
    private lateinit var dragonEyeLeft: ModelInstance
    private lateinit var dragonEyeRight: ModelInstance
    private lateinit var dragonLegFrontLeft: ModelInstance
    private lateinit var dragonLegFrontRight: ModelInstance
    private lateinit var dragonLegBackLeft: ModelInstance
    private lateinit var dragonLegBackRight: ModelInstance
    private lateinit var workerBody: Model
    private lateinit var guardBody: Model
    private lateinit var scoutBody: Model
    private lateinit var skinModel: Model
    private lateinit var legModel: Model
    private lateinit var armModel: Model
    private lateinit var shadowModel: Model
    private val scene = mutableListOf<ModelInstance>()
    private val biomeModels = mutableListOf<Model>()
    // Era-specific meshes are replaced on each transition and rebuilt after loading a save.
    private val civilizationVisuals = mutableListOf<ModelInstance>()
    private val civilizationVisualModels = mutableListOf<Model>()
    private val civilizationVehicleParts = mutableListOf<Triple<ModelInstance, Vector3, Boolean>>()
    private var civilizationVehicleProgress = 0f
    private val people3d = mutableListOf<Person3D>()
    private val realmResidents = mutableListOf<RealmResident>()
    private val realmTravellers = mutableListOf<RealmTraveller>()
    private lateinit var dragonBody: ModelInstance
    private lateinit var magicInstance: ModelInstance
    private var visualDaylight = .65f
    private lateinit var dragonHead: ModelInstance
    private lateinit var dragonWingLeft: ModelInstance
    private lateinit var dragonWingRight: ModelInstance
    private lateinit var dragonTail: ModelInstance
    private lateinit var dragonSnout: ModelInstance
    private lateinit var dragonHornLeft: ModelInstance
    private lateinit var dragonHornRight: ModelInstance
    private lateinit var dragonSpine: ModelInstance
    private val enemies = mutableListOf<Enemy3D>()
    private lateinit var heroBody: ModelInstance
    private lateinit var heroHead: ModelInstance
    private lateinit var heroLegs: ModelInstance
    private var heroX = 0f
    private var heroZ = 11f
    private var heroAutoCombat = true
    @Volatile var roamingMode = false
        private set
    @Volatile private var heroMoveX = 0f
    @Volatile private var heroMoveZ = 0f
    private var heroAttackTimer = 0f
    private var blockHarvestCooldown = 0f
    private val bolts = mutableListOf<Bolt3D>()
    private val defenseTowers = mutableListOf<DefenseTower3D>()
    private var towerUpgradeLevel = 1
    private var towerFireTimer = 0f
    private var guardFireTimer = 0f
    private var blackMagicTimer = 0f
    private var magicFlash = 0f
    private val magicEffects = mutableListOf<ModelInstance>()
    var wave = 0; private set
    private var enemySpawnTimer = 28f
    private var autoGuardTimer = 0f
    private var autoStructureTimer = 0f
    private var villageWallHp = 100
    private var wallRepairTimer = 0f
    private var autoRecruitTimer = 0f
    private var resourceTimer = 0f
    private var waterSourceTimer = 0f
    private var dragonAttackTimer = 0f
    // Persistent dragon husbandry: age, hunger and trust influence flight and combat.
    private var dragonAgeDays = 1
    private var dragonHunger = 18
    private var dragonBond = 55
    private var dragonCareTimer = 0f
    private var dragonWorldX = 0f
    private var dragonWorldZ = 0f
    private var dragonPatrolX = 58f
    private var dragonPatrolZ = -52f
    private var dragonPatrolTimer = 0f
    private var dragonFacingAngle = 90f
    private var dragonBabyX = 18f
    private var dragonBabyZ = -24f
    private var dragonBabyTimer = 0f
    private var dragonBabyAttackTimer = 0f
    private var dragonEggTimer = 0f
    private var nextDragonEggTimer = 0f
    private val additionalDragonlings = mutableListOf<Dragonling3D>()
    private lateinit var dragonBabyBody: ModelInstance
    private lateinit var dragonBabyHead: ModelInstance
    private lateinit var dragonBabyWingLeft: ModelInstance
    private lateinit var dragonBabyWingRight: ModelInstance
    private lateinit var dragonBabyTail: ModelInstance
    private lateinit var dragonNest: ModelInstance
    private lateinit var dragonEgg: ModelInstance
    private var realmMilestone = 0
    private var ironMineTimer = 0f
    private var heroSkillTimer = 0f
    private var autoBuildTimer = 0f
    private var autoTowerTimer = 0f
    private var autoResearchTimer = 0f
    private var autoTradeTimer = 0f
    private var autoAllianceTimer = 0f
    private var eventTimer = 0f
    private var autoSaveTimer = 0f
    private var dynastyTimer = 0f
    private var questProgress = 0
    private var artifactCount = 0
    private var achievementCount = 0
    private var dynastyGeneration = 1
    private var heirReady = false
    private var worldAwayProgress = 0
    private var civilizationAge = 0
    private val worldSystems = DemonWorldSystems()
    private val advancedSystems = DemonAdvancedSystems()
    val forestHealth: Int get() = advancedSystems.forestHealth
    val dragonTemperament: Int get() = advancedSystems.dragonTemperament
    val enemyAdaptation: Int get() = advancedSystems.enemyAdaptation
    private var weather = "آرام"
    private var policyFocus = 0
    // Persistent simulation state for social unrest, rival diplomacy, migration and realm chronicle.
    private var strikeCooldownDays = 0
    private var rivalBorderPressure = 0
    private var migrationCount = 0
    private val realmChronicle = ArrayDeque<String>()
    private val castleParts = mutableListOf<ModelInstance>()

    private fun recordRealmHistory(entry: String) {
        realmChronicle.addLast("روز $day: $entry")
        while (realmChronicle.size > 12) realmChronicle.removeFirst()
    }
    private val villageWalls = mutableListOf<VillageWallSegment>()
    private var lastTick = 0f
    private var time = 0f
    private var cameraYaw = 35f
    private var cameraElevation = 58f
    private var cameraDistance = 68f
    private var cameraTargetX = 0f
    private var cameraTargetZ = 0f
    @Volatile private var pendingCameraDragX = 0f
    @Volatile private var pendingCameraDragY = 0f
    @Volatile private var pendingCameraZoom = 1f
    private val rivalCastlePositions = listOf(-68f to -68f, 68f to -68f, -68f to 68f, 68f to 68f, 0f to -74f, 74f to 0f, 0f to 74f, -74f to 0f)
    private var selectedRivalCastle = -1
    @Volatile private var fatalError = false
    var day = 1; private set
    var season = "بهار"; private set
    var happiness = 72; private set
    var research = 0; private set
    var allies = 0; private set
    var land = 1; private set
    var wood = 120; private set
    var stone = 90; private set
    var food = 100; private set
    var water = 100; private set
    var iron = 60; private set
    var gold = 50; private set
    var army = 8; private set
    var castleHp = 100; private set
    var dynastyName = "خاندان اهریمن"; private set
    var realmReputation = 0; private set
    var completedQuests = 0; private set
    var treasuryLevel = 1; private set
    val people: Int get() = people3d.size
    val dragonAge: Int get() = dragonAgeDays
    val dragonHungerLevel: Int get() = dragonHunger
    val dragonBondLevel: Int get() = dragonBond
    val civilizationEra: String get() = civilizationAgeName()

    private fun civilizationAgeName(): String = when (civilizationAge) {
        0 -> "عصر شمشیر"
        1 -> "عصر آهن و زره"
        2 -> "عصر باروت"
        3 -> "عصر تفنگ"
        4 -> "عصر صنعت و درشکه"
        else -> "عصر موتور و کامیون"
    }

    private fun applyCivilizationVisuals() {
        // Remove the previous era's props so a transition visibly replaces, rather than piles up, its graphics.
        civilizationVisuals.forEach { scene.remove(it) }
        civilizationVisuals.clear()
        civilizationVehicleParts.clear()
        civilizationVisualModels.forEach { it.dispose() }
        civilizationVisualModels.clear()
        civilizationVehicleProgress = 0f

        val attr = (VertexAttributes.Usage.Position or VertexAttributes.Usage.Normal).toLong()
        fun prop(model: Model, x: Float, y: Float, z: Float, sx: Float = 1f, sy: Float = 1f, sz: Float = 1f) {
            civilizationVisualModels.add(model)
            val instance = ModelInstance(model)
            instance.transform.setToTranslation(x, y, z)
            instance.transform.scale(sx, sy, sz)
            civilizationVisuals.add(instance)
            scene.add(instance)
        }
        fun vehiclePart(model: Model, dx: Float, y: Float, dz: Float, wheel: Boolean = false) {
            civilizationVisualModels.add(model)
            val instance = ModelInstance(model)
            civilizationVehicleParts.add(Triple(instance, Vector3(dx, y, dz), wheel))
            civilizationVisuals.add(instance)
            scene.add(instance)
        }

        when (civilizationAge) {
            0 -> {
                // Medieval baseline: the original timber-and-stone settlement remains visible.
            }
            1 -> {
                // Iron age: stronger smithy, metal stock and reinforced workshop fittings.
                prop(box(3.8f, 2.25f, 3.2f, Color.valueOf("424852"), attr), -19f, 1.1f, 17f)
                prop(builder.createCone(2.5f, .9f, 2.5f, 4, Material(ColorAttribute.createDiffuse(Color.valueOf("343945"))), attr), -19f, 2.65f, 17f)
                prop(cylinder(.72f, 1.2f, .72f, Color.valueOf("8996a2"), attr), -17.5f, .8f, 18.2f)
                prop(box(1.35f, .35f, .75f, Color.valueOf("9da8b0"), attr), -20.5f, .55f, 18.7f)
                prop(box(.18f, 1.65f, .18f, Color.valueOf("a5adb5"), attr), -20.4f, 1.45f, 18.7f)
            }
            2 -> {
                // Gunpowder era: a visibly new cannon emplacement and powder stores.
                prop(box(2.6f, .65f, 1.15f, Color.valueOf("4a4b4d"), attr), -22f, .55f, 19f)
                prop(cylinder(.62f, 2.5f, .62f, Color.valueOf("30353c"), attr), -22f, 1.25f, 18.1f)
                civilizationVisuals.last().transform.rotate(Vector3.Z, 90f)
                prop(cylinder(.55f, .85f, .55f, Color.valueOf("5a3825"), attr), -24.2f, .48f, 20.5f)
                prop(cylinder(.55f, .85f, .55f, Color.valueOf("5a3825"), attr), -23f, .48f, 21.2f)
                prop(box(1.5f, .28f, .9f, Color.valueOf("777d85"), attr), -21f, .5f, 20.5f)
            }
            3 -> {
                // Rifle era: armory building and several unmistakable long-barrel rifle silhouettes.
                prop(box(4.2f, 2.5f, 3.2f, Color.valueOf("46404a"), attr), -22f, 1.25f, 18f)
                prop(builder.createCone(3.1f, 1.05f, 2.8f, 4, Material(ColorAttribute.createDiffuse(Color.valueOf("322b37"))), attr), -22f, 3f, 18f)
                for (i in 0..3) {
                    val x = -24.2f + i * 1.45f
                    prop(box(.2f, .55f, .22f, Color.valueOf("5c3b28"), attr), x, .85f, 20.2f)
                    prop(box(.11f, 1.15f, .11f, Color.valueOf("9aa3ad"), attr), x, 1.55f, 20.2f)
                }
                prop(box(2.2f, .3f, .22f, Color.valueOf("777f89"), attr), -22f, .65f, 21.1f)
            }
            4, 5 -> {
                // Industrial age: factory floor, smokestacks, windows and a moving cart/truck.
                val factory = if (civilizationAge == 4) Color.valueOf("65584d") else Color.valueOf("414a50")
                val roof = if (civilizationAge == 4) Color.valueOf("49352f") else Color.valueOf("29343b")
                prop(box(6.2f, 3.1f, 4.5f, factory, attr), -22f, 1.55f, 17f)
                prop(builder.createCone(4.5f, 1.25f, 3.8f, 4, Material(ColorAttribute.createDiffuse(roof)), attr), -22f, 3.7f, 17f)
                prop(box(.85f, 4.8f, .85f, Color.valueOf("34363c"), attr), -19.8f, 4.1f, 15.8f)
                prop(box(.85f, 3.8f, .85f, Color.valueOf("4b4c52"), attr), -24.2f, 3.6f, 15.8f)
                for (x in listOf(-24f, -22f, -20f)) {
                    prop(box(.55f, .8f, .12f, Color.valueOf("e8b65b"), attr), x, 1.6f, 14.72f)
                }
                // Vehicle moves continuously along the settlement road; its parts share one moving anchor.
                val bodyColor = if (civilizationAge == 4) Color.valueOf("765039") else Color.valueOf("3f4a45")
                vehiclePart(box(2.7f, .8f, 1.45f, bodyColor, attr), 0f, .95f, 0f)
                if (civilizationAge == 4) {
                    vehiclePart(box(1.0f, .8f, 1.25f, Color.valueOf("5c3d2c"), attr), -.68f, 1.55f, 0f)
                    vehiclePart(box(2.9f, .16f, 1.6f, Color.valueOf("9b805b"), attr), 0f, 1.38f, 0f)
                } else {
                    vehiclePart(box(1.0f, 1.05f, 1.3f, Color.valueOf("52616a"), attr), -.72f, 1.72f, 0f)
                    vehiclePart(box(1.05f, .75f, 1.35f, Color.valueOf("697982"), attr), .78f, 1.7f, 0f)
                    vehiclePart(box(.08f, .38f, .48f, Color.valueOf("d8e0df"), attr), -1.24f, 1.82f, -.25f)
                }
                for (dx in listOf(-.9f, .9f)) for (dz in listOf(-.57f, .57f)) {
                    vehiclePart(cylinder(.52f, .28f, .52f, Color.valueOf("202126"), attr), dx, .48f, dz, true)
                }
            }
        }
    }

    private fun updateCivilizationVehicles(dt: Float) {
        if (civilizationAge < 4 || civilizationVehicleParts.isEmpty()) return
        civilizationVehicleProgress = (civilizationVehicleProgress + dt * 2.2f) % 66f
        val x = -33f + civilizationVehicleProgress
        civilizationVehicleParts.forEach { part ->
            val offset = part.second
            part.first.transform.setToTranslation(x + offset.x, offset.y, 23f + offset.z)
            if (part.third) part.first.transform.rotate(Vector3.Z, 90f)
        }
    }
    val enemyCount: Int get() = enemies.size
    val villageWallHealth: Int get() = villageWallHp
    var status = "قلمرو اهریمن آماده است؛ مردم برای بقا تلاش می‌کنند."
        private set

    override fun create() {
        try {
            createScene()
        } catch (t: Throwable) {
            fatalError = true
            status = "خطای شروع: ${t.javaClass.simpleName}: ${t.message ?: "بدون جزئیات"}"
            Gdx.app?.error("DEMON_CREATE", status, t)
        }
    }

    private fun createScene() {
        batch = ModelBatch()
        builder = ModelBuilder()
        env = Environment()
        // Dark-fantasy lighting: cool moonlight with a restrained warm key light.
        env.set(ColorAttribute(ColorAttribute.AmbientLight, .46f, .48f, .45f, 1f))
        warmSunLight = DirectionalLight().set(Color(.98f, .91f, .78f, 1f), Vector3(-.6f, -1f, -.4f))
        coolFillLight = DirectionalLight().set(Color(.25f, .22f, .28f, 1f), Vector3(.8f, -.45f, .2f))
        env.add(warmSunLight)
        env.add(coolFillLight)
        camera = PerspectiveCamera(55f, Gdx.graphics.width.toFloat(), Gdx.graphics.height.toFloat())
        camera.position.set(0f, 64f, 32f)
        camera.lookAt(0f, 0f, 0f)
        camera.near = .1f; camera.far = 420f; camera.update()
        val attr = (VertexAttributes.Usage.Position or VertexAttributes.Usage.Normal or VertexAttributes.Usage.TextureCoordinates).toLong()
        groundTexture = createNoiseTexture(1024, Color.valueOf("596b4b"), 701, false)
        stoneTexture = createNoiseTexture(512, Color.valueOf("666a70"), 911, true)
        woodTexture = createNoiseTexture(512, Color.valueOf("70513a"), 303, false)
        groundModel = texturedBox(180f,.3f,180f,groundTexture,attr)
        tileA = box(2f,.035f,2f, Color.valueOf("657b52"), attr)
        tileB = box(2f,.035f,2f, Color.valueOf("5b7049"), attr)
        wallModel = texturedBox(8f,2.4f,7f,stoneTexture,attr)
        platformModel = texturedBox(7.2f,.55f,6.2f,stoneTexture,attr)
        throneBaseModel = box(2.6f,1.2f,2.2f,Color.valueOf("30263e"),attr)
        towerModel = texturedBox(1.55f,4.2f,1.55f, stoneTexture, attr)
        towerDarkModel = texturedBox(4.8f,2.4f,4.8f, stoneTexture, attr)
        towerFloorModel = texturedBox(3.9f,.42f,3.9f, stoneTexture, attr)
        roofModel = builder.createCone(3.2f,.95f,3.2f,5,Material(ColorAttribute.createDiffuse(Color.valueOf("5b263d"))),attr)
        spikeModel = box(.38f,2.3f,.38f, Color.valueOf("171721"), attr)
        enemyModel = cylinder(.78f,.9f,.68f, Color.valueOf("b72d35"), attr)
        enemyHeadModel = box(.62f,.62f,.62f, Color.valueOf("e6b59b"), attr)
        defenseTowerModel = texturedBox(1.65f,4.2f,1.65f,stoneTexture,attr)
        towerBaseModel = texturedBox(2.65f,.55f,2.65f,stoneTexture,attr)
        towerDeckModel = texturedBox(2.15f,.35f,2.15f,stoneTexture,attr)
        crenelModel = box(.42f,.65f,.42f,Color.valueOf("d2d7df"),attr)
        campModel = texturedBox(4.2f,1.2f,3.2f,woodTexture,attr)
        houseModel = texturedBox(2.4f,2.1f,2.4f,woodTexture,attr)
        houseRoofModel = builder.createCone(3.1f,1.15f,3.1f,4,Material(ColorAttribute.createDiffuse(Color.valueOf("4b2929"))),attr)
        doorModel = box(.48f,1.15f,.12f,Color.valueOf("38251d"),attr)
        houseWindowModel = box(.32f,.42f,.12f,Color.valueOf("e7b85b"),attr)
        timberBeamModel = box(.16f,2.15f,.16f,Color.valueOf("39271f"),attr)
        windowFrameModel = box(.54f,.64f,.16f,Color.valueOf("39271f"),attr)
        roofRidgeModel = box(3.0f,.16f,.18f,Color.valueOf("38252a"),attr)
        fountainModel = cylinder(2.1f,.7f,2.1f,Color.valueOf("4b9fbb"),attr)
        farmModel = box(4.2f,.15f,3.4f,Color.valueOf("6b8c42"),attr)
        farmFurrowModel = box(3.8f,.035f,.09f,Color.valueOf("4c6334"),attr)
        cropSproutModel = builder.createCone(.16f,.48f,.16f,5,Material(ColorAttribute.createDiffuse(Color.valueOf("8da94b"))),attr)
        grassTuftModel = builder.createCone(.24f,.52f,.24f,5,Material(ColorAttribute.createDiffuse(Color.valueOf("6d8b4b"))),attr)
        // Equipment silhouettes make guards readable at a glance instead of identical colored blocks.
        guardHelmetModel = builder.createCone(.48f,.48f,.48f,7,Material(ColorAttribute.createDiffuse(Color.valueOf("9aa2aa"))),attr)
        guardShieldModel = box(.58f,.78f,.16f,Color.valueOf("6b2938"),attr)
        guardWeaponModel = box(.12f,1.05f,.12f,Color.valueOf("b8c2c9"),attr)
        leatherStrapModel = box(.11f,.88f,.1f,Color.valueOf("4a3023"),attr)
        workerMarkerModel = builder.createSphere(.24f,.24f,.24f,8,6,Material(ColorAttribute.createDiffuse(Color.valueOf("6fcf79"))),attr)
        guardMarkerModel = builder.createSphere(.24f,.24f,.24f,8,6,Material(ColorAttribute.createDiffuse(Color.valueOf("e45b52"))),attr)
        scoutMarkerModel = builder.createSphere(.24f,.24f,.24f,8,6,Material(ColorAttribute.createDiffuse(Color.valueOf("65b9e8"))),attr)
        rainDropModel = box(.035f,1.05f,.035f,Color.valueOf("8bb5cc"),attr)
        snowFlakeModel = builder.createSphere(.22f,.22f,.22f,6,5,Material(ColorAttribute.createDiffuse(Color.valueOf("e4edf0"))),attr)
        stonePaverModel = box(.72f,.09f,.58f,Color.valueOf("928b7b"),attr)
        bushModel = box(1.45f,.85f,1.45f,Color.valueOf("314d37"),attr)
        workshopModel = texturedBox(3.2f,1.8f,2.8f,woodTexture,attr)
        kitchenModel = texturedBox(2.8f,1.7f,2.4f,woodTexture,attr)
        villageWallModel = texturedBox(3.6f,1.7f,.55f,stoneTexture,attr)
        archerPostModel = box(1.6f,.6f,1.6f,Color.valueOf("40364a"),attr)
        boltModel = sphere(.22f,Color.valueOf("ffd36a"),attr)
        blackMagicModel = sphere(2.2f,Color.valueOf("5a176f"),attr)
        magicInstance = ModelInstance(blackMagicModel)
        orbModel = sphere(.95f, Color.valueOf("ff3157"), attr)
        // Cinematic low-poly conifers: tapered foliage layers and a rounded bark trunk.
        treeModel = builder.createCone(2.35f,3.5f,2.35f,9,Material(ColorAttribute.createDiffuse(Color.valueOf("263f38"))),attr)
        treeTrunkModel = cylinder(.62f,1.85f,.62f,Color.valueOf("49352e"),attr)
        treeCrownModel = builder.createCone(1.9f,2.55f,1.9f,9,Material(ColorAttribute.createDiffuse(Color.valueOf("35584a"))),attr)
        treeUpperCrownModel = builder.createCone(1.42f,2.0f,1.42f,9,Material(ColorAttribute.createDiffuse(Color.valueOf("42684e"))),attr)
        windowGlowModel = box(.28f,.72f,.12f,Color.valueOf("e34b48"),attr)
        bannerModel = box(.12f,1.35f,.48f,Color.valueOf("84283f"),attr)
        roadModel = box(4.8f,.16f,90f,Color.valueOf("9b896d"),attr)
        mineModel = box(3.2f,2.4f,2.8f,Color.valueOf("3d4149"),attr)
        // Mineral deposits use block-shaped silhouettes to match the voxel world.
        oreModel = box(1.05f,1.05f,1.05f,Color.valueOf("68a9bd"),attr)
        ironOreModel = box(1.0f,1.0f,1.0f,Color.valueOf("687b8b"),attr)
        stoneOreModel = box(1.15f,1.15f,1.15f,Color.valueOf("858b98"),attr)
        goldOreModel = box(.9f,.9f,.9f,Color.valueOf("f3c64f"),attr)
        voxelWoodBlockModel = box(1f,1f,1f,Color.valueOf("79513a"),attr)
        voxelDirtBlockModel = box(1f,1f,1f,Color.valueOf("73543b"),attr)
        voxelCrystalBlockModel = box(1f,1f,1f,Color.valueOf("55d9e8"),attr)
        forgeModel = box(3.5f,2.25f,3f,Color.valueOf("55434a"),attr)
        forgeRoofModel = builder.createCone(2.65f,.9f,2.45f,4,Material(ColorAttribute.createDiffuse(Color.valueOf("392b38"))),attr)
        anvilModel = box(1.15f,.38f,.62f,Color.valueOf("353d49"),attr)
        chimneyModel = box(.62f,2.25f,.62f,Color.valueOf("272631"),attr)
        horseBodyModel = box(1.55f,.82f,.62f,Color.valueOf("4b2d24"),attr)
        horseHeadModel = box(.62f,.62f,.62f,Color.valueOf("39231e"),attr)
        riderModel = box(.42f,.82f,.38f,Color.valueOf("a52f45"),attr)
        riderHeadModel = box(.5f,.5f,.5f,Color.valueOf("d7b08a"),attr)
        // Elongated torso reads as a dragon silhouette instead of a round football-like orb.
        // Dragon silhouette: defined torso, raised neck, jaw, glowing eyes, four legs and tapered tail.
        dragonBodyModel = sphere(.86f,Color.valueOf("30202b"),attr)
        dragonWingModel = builder.createCone(3.8f,.12f,2.6f,3,Material(ColorAttribute.createDiffuse(Color.valueOf("67243b"))),attr)
        dragonHeadModel = sphere(.5f,Color.valueOf("49202e"),attr)
        dragonSnoutModel = box(.58f,.34f,.92f,Color.valueOf("783044"),attr)
        dragonHornModel = builder.createCone(.22f,.72f,.22f,5,Material(ColorAttribute.createDiffuse(Color.valueOf("c6b7a2"))),attr)
        dragonSpikeModel = builder.createCone(.24f,.58f,.24f,5,Material(ColorAttribute.createDiffuse(Color.valueOf("bd394b"))),attr)
        dragonTailModel = builder.createCone(.28f,2.7f,.28f,5,Material(ColorAttribute.createDiffuse(Color.valueOf("30202b"))),attr)
        dragonNeckModel = box(.58f,.66f,1.35f,Color.valueOf("49202e"),attr)
        dragonLegModel = box(.32f,.92f,.34f,Color.valueOf("30202b"),attr)
        dragonEyeModel = box(.16f,.16f,.16f,Color.valueOf("ff5a24"),attr)
        dragonJawModel = box(.48f,.18f,.58f,Color.valueOf("301720"),attr)
        workerBody = box(.58f,1.05f,.38f, Color.valueOf("667d70"), attr)
        guardBody = box(.62f,1.12f,.42f, Color.valueOf("6d727d"), attr)
        scoutBody = box(.55f,1.02f,.36f, Color.valueOf("a68d61"), attr)
        skinModel = box(.68f,.68f,.68f,Color.valueOf("d8a47c"),attr)
        legModel = box(.18f,.55f,.22f, Color.valueOf("27303c"), attr)
        heroBody = ModelInstance(guardBody)
        heroHead = ModelInstance(skinModel)
        heroLegs = ModelInstance(legModel)
        armModel = box(.17f,.62f,.2f, Color.valueOf("c59a75"), attr)
        shadowModel = cylinder(.85f,.035f,.85f, Color.valueOf("101b1b"), attr)
        scene.add(ModelInstance(groundModel).apply { transform.setToTranslation(0f,-.2f,0f) })
        // Weather is a visible world simulation, not only a status label: rain and snow move through the scene.
        repeat(72) {
            val p=ModelInstance(rainDropModel)
            rainParticles.add(p); scene.add(p)
        }
        repeat(42) {
            val p=ModelInstance(snowFlakeModel)
            snowParticles.add(p); scene.add(p)
        }
        // Textured terrain replaces the toy-like checkerboard around the keep.
        // رودخانه، درختان و تخته‌سنگ‌ها
        val river = box(1.25f,.08f,27f,Color.valueOf("39b9df"),attr)
        scene.add(ModelInstance(river).apply { transform.setToTranslation(-9f,.06f,1f); transform.rotate(Vector3.Y, -38f) })
        // Layered trees replace the old single-sphere forest with trunks and overlapping crowns.
        for (i in 0 until 125) {
            val x = Random.nextFloat()*164f-82f
            val z = Random.nextFloat()*164f-82f
            // Leave room for the keep, village, roads and river so foliage frames rather than hides play.
            val awayFromKeep = kotlin.math.abs(x)>11f || kotlin.math.abs(z)>11f
            val awayFromRiver = !(x < -7f && x > -13f && kotlin.math.abs(z)<17f)
            if (awayFromKeep && awayFromRiver) {
                val h = .85f + Random.nextFloat()*.9f
                scene.add(ModelInstance(treeTrunkModel).apply { transform.setToTranslation(x,.82f*h,z); transform.scale(1f,h,1f) })
                scene.add(ModelInstance(treeModel).apply { transform.setToTranslation(x,1.75f*h,z); transform.scale(.85f,h,.85f) })
                val lowerCrown = ModelInstance(treeCrownModel).apply {
                    transform.setToTranslation(x-.12f,1.32f*h,z+.08f)
                    transform.scale(.88f,1.05f,.88f)
                }
                scene.add(lowerCrown)
                val upperY = 2.45f*h
                val upperScale = .78f + Random.nextFloat()*.16f
                val upperCrown = ModelInstance(treeUpperCrownModel)
                scene.add(upperCrown)
                treeSwayInstances.add(TreeSway3D(upperCrown,x,upperY,z,upperScale,.82f,upperScale,Random.nextFloat()*MathUtils.PI2))
                if (i%2==0) scene.add(ModelInstance(bushModel).apply {
                    transform.setToTranslation(x+Random.nextFloat()*1.8f-.9f,.38f,z+Random.nextFloat()*1.8f-.9f)
                    transform.scale(.55f+Random.nextFloat()*.4f,.55f,.55f+Random.nextFloat()*.4f)
                })
            }
        }
        // Small grass clumps and weathered rocks add scale to the terrain without hiding units.
        repeat(210) {
            val x = Random.nextFloat()*156f-78f
            val z = Random.nextFloat()*156f-78f
            val nearKeep = kotlin.math.abs(x)<13f && kotlin.math.abs(z)<13f
            val nearVillage = kotlin.math.abs(x)<22f && kotlin.math.abs(z)<22f
            val nearRiver = x < -7f && x > -13f && kotlin.math.abs(z)<17f
            if (!nearKeep && !nearRiver && (!nearVillage || Random.nextFloat()>.72f)) {
                scene.add(ModelInstance(grassTuftModel).apply {
                    transform.setToTranslation(x,.22f,z)
                    transform.rotate(Vector3.Y,Random.nextFloat()*360f)
                    val s=.45f+Random.nextFloat()*.8f
                    transform.scale(s,s,s)
                })
            }
        }
        repeat(34) {
            val x = if (Random.nextBoolean()) (Random.nextFloat()*18f+23f) else -(Random.nextFloat()*18f+23f)
            val z = Random.nextFloat()*100f-50f
            scene.add(ModelInstance(stoneOreModel).apply {
                transform.setToTranslation(x,.28f,z)
                transform.scale(.45f+Random.nextFloat()*.8f,.35f+Random.nextFloat()*.5f,.5f+Random.nextFloat()*.7f)
            })
        }
        // Irregular paving stones make the settlement lanes read as travelled medieval roads.
        for (row in -7..7) {
            for (col in -2..2) {
                if (Random.nextFloat()>.18f) scene.add(ModelInstance(stonePaverModel).apply {
                    transform.setToTranslation(col*.92f+Random.nextFloat()*.18f,.015f,16f+row*1.02f+Random.nextFloat()*.22f)
                    transform.rotate(Vector3.Y,Random.nextFloat()*18f-9f)
                    transform.scale(.8f+Random.nextFloat()*.45f,1f,.8f+Random.nextFloat()*.35f)
                })
            }
        }
        rebuildCastle()
        // Automated defense towers and a soldier camp around the keep.
        for (x in listOf(-8.2f,8.2f)) for (z in listOf(-6.8f,6.8f)) {
            val tower = DefenseTower3D(x,z)
            defenseTowers.add(tower)
            buildTowerVisual(tower)
        }
        // Barracks and cavalry staging ground deliberately sit OUTSIDE the main wall.
        scene.add(ModelInstance(campModel).apply { transform.setToTranslation(13.5f,.65f,19.5f) })
        scene.add(ModelInstance(roofModel).apply { transform.setToTranslation(13.5f,1.45f,19.5f).scale(1.1f,.8f,1f) })
        scene.add(ModelInstance(forgeModel).apply { transform.setToTranslation(-13.5f,1.05f,19.5f) })
        scene.add(ModelInstance(forgeRoofModel).apply { transform.setToTranslation(-13.5f,2.25f,19.5f) })
        // Cavalry waits in a readable formation outside the gate; they sortie automatically.
        repeat(6) { i ->
            val x = (i - 2.5f) * 2.05f
            val unit = Cavalry3D(x,22f,Random.nextFloat(),ModelInstance(horseBodyModel),ModelInstance(horseHeadModel),ModelInstance(horseHeadModel),ModelInstance(riderModel),ModelInstance(riderHeadModel))
            cavalry.add(unit)
            listOf(unit.horse,unit.neck,unit.head,unit.rider,unit.riderHead).forEach { scene.add(it) }
        }
        // Initial village: homes, spring, farms, workshop and communal kitchen.
        addStructure(houseModel,-13f,0f,-9f)
        addStructure(houseModel,-16f,0f,-5f)
        addStructure(houseModel,13f,0f,9f)
        addStructure(fountainModel,-12f,.35f,1f)
        // Automatic cistern and waterworks beside the spring; villagers refill it continuously.
        addStructure(cylinder(2.2f,1.65f,2.2f,Color.valueOf("557b91"),attr),-9.2f,.82f,2.5f)
        addStructure(cylinder(2.35f,.18f,2.35f,Color.valueOf("4aaed0"),attr),-9.2f,1.7f,2.5f)
        addStructure(farmModel,-17f,.12f,7f)
        addStructure(workshopModel,14f,.9f,-7f)
        addStructure(kitchenModel,-7f,.85f,13f)
        buildVillageWalls()
        rivalCastlePositions.forEachIndexed { index, pos -> addRivalCastle(pos.first, pos.second, index) }
        buildRealmRoadsAndMines()
        createRealmResidents()
        dragonBody = ModelInstance(dragonBodyModel)
        dragonBabyBody = ModelInstance(dragonBodyModel)
        dragonBabyHead = ModelInstance(dragonHeadModel)
        dragonBabyWingLeft = ModelInstance(dragonWingModel)
        dragonBabyWingRight = ModelInstance(dragonWingModel)
        dragonBabyTail = ModelInstance(dragonTailModel)
        dragonNest = ModelInstance(campModel).apply { transform.setToTranslation(18f,.45f,-24f).scale(1.7f,.7f,1.7f) }
        dragonEgg = ModelInstance(dragonHeadModel).apply { transform.setToTranslation(18f,1.1f,-24f).scale(.48f,.72f,.48f) }
        scene.add(dragonNest)
        scene.add(ModelInstance(roofModel).apply { transform.setToTranslation(18f,1.25f,-24f).scale(1.8f,.55f,1.8f) })
        dragonHead = ModelInstance(dragonHeadModel)
        dragonWingLeft = ModelInstance(dragonWingModel)
        dragonWingRight = ModelInstance(dragonWingModel)
        dragonTail = ModelInstance(dragonTailModel)
        dragonSnout = ModelInstance(dragonSnoutModel)
        dragonHornLeft = ModelInstance(dragonHornModel)
        dragonHornRight = ModelInstance(dragonHornModel)
        dragonSpine = ModelInstance(dragonSpikeModel)
        dragonNeck = ModelInstance(dragonNeckModel)
        dragonJaw = ModelInstance(dragonJawModel)
        dragonEyeLeft = ModelInstance(dragonEyeModel)
        dragonEyeRight = ModelInstance(dragonEyeModel)
        dragonLegFrontLeft = ModelInstance(dragonLegModel)
        dragonLegFrontRight = ModelInstance(dragonLegModel)
        dragonLegBackLeft = ModelInstance(dragonLegModel)
        dragonLegBackRight = ModelInstance(dragonLegModel)
        repeat(15) { addPerson(if(it%3==0) "scout" else if(it%3==1) "guard" else "worker", Random.nextFloat()*12f-6f, Random.nextFloat()*12f-6f) }
        createBiomeLandmarks(attr)
        createVoxelWorld()
        loadSave()
        // Recreate offspring recorded in the save after their shared meshes are initialized.
        repeat(Gdx.app.getPreferences("demon-save").getInteger("dragonlingCount", 0).coerceIn(0, 5)) {
            additionalDragonlings.add(createDragonling(18f + it * 1.4f, -24f - it * 1.1f))
        }
    }

    private fun addBiomePart(model: Model, x: Float, y: Float, z: Float, sx: Float = 1f, sy: Float = 1f, sz: Float = 1f) {
        biomeModels.add(model)
        val instance = ModelInstance(model)
        instance.transform.setToTranslation(x, y, z)
        instance.transform.scale(sx, sy, sz)
        scene.add(instance)
    }

    // Distinct, explorable landmarks make the distant regions readable and give resource blocks
    // different distributions by biome. These are actual 3D objects, not event-log descriptions.
    private fun createBiomeLandmarks(attr: Long) {
        val darkStone = Material(ColorAttribute.createDiffuse(Color.valueOf("34313a")))
        val ruinStone = Material(ColorAttribute.createDiffuse(Color.valueOf("77716a")))
        val lava = Material(ColorAttribute.createDiffuse(Color.valueOf("ff512f")))
        val leaf = Material(ColorAttribute.createDiffuse(Color.valueOf("285743")))
        val trunk = Material(ColorAttribute.createDiffuse(Color.valueOf("4c3025")))

        // Volcanic ridge with a visible lava vent and scattered basalt blocks.
        addBiomePart(builder.createCone(15f, 17f, 15f, 8, darkStone, attr), 58f, 7.5f, -58f)
        addBiomePart(box(4.5f, .8f, 4.5f, Color.valueOf("ff512f"), attr), 58f, 15.2f, -58f)
        addBiomePart(box(1.4f, .5f, 1.4f, Color.valueOf("ffd05a"), attr), 56.8f, 15.8f, -58.3f)
        addBiomePart(box(3f, 2f, 3f, Color.valueOf("3b3339"), attr), 48f, 1f, -54f)
        addBiomePart(box(2.4f, 1.5f, 2.4f, Color.valueOf("3b3339"), attr), 67f, .75f, -63f)

        // Abandoned ruin: broken columns and a fallen lintel.
        addBiomePart(box(1.2f, 5.5f, 1.2f, Color.valueOf("77716a"), attr), -64f, 2.75f, -36f)
        addBiomePart(box(1.2f, 3.2f, 1.2f, Color.valueOf("77716a"), attr), -56f, 1.6f, -36f)
        addBiomePart(box(8.5f, .9f, 1.5f, Color.valueOf("77716a"), attr), -60f, 5.1f, -36f)
        addBiomePart(box(3f, 1f, 2f, Color.valueOf("625c58"), attr), -67f, .5f, -31f)
        addBiomePart(box(2.5f, .8f, 2.5f, Color.valueOf("625c58"), attr), -53f, .4f, -40f)

        // Ancient world tree, built from stacked cubes so its silhouette matches the voxel style.
        addBiomePart(box(4f, 14f, 4f, Color.valueOf("4c3025"), attr), 62f, 7f, 47f)
        addBiomePart(box(12f, 8f, 12f, Color.valueOf("285743"), attr), 62f, 17f, 47f)
        addBiomePart(box(8f, 6f, 8f, Color.valueOf("326b4b"), attr), 57f, 22f, 45f)
        addBiomePart(box(8f, 6f, 8f, Color.valueOf("326b4b"), attr), 67f, 22f, 49f)
        addBiomePart(box(.8f, .8f, .8f, Color.valueOf("e8bd54"), attr), 59f, 20f, 41f)
        addBiomePart(box(.8f, .8f, .8f, Color.valueOf("e8bd54"), attr), 65f, 18f, 52f)

        // Cave mouth: a dark opening framed by blocky rock pillars.
        addBiomePart(box(8f, 7f, 1.2f, Color.valueOf("181820"), attr), -58f, 3.5f, 55f)
        addBiomePart(box(2f, 7f, 2.2f, Color.valueOf("55545c"), attr), -63f, 3.5f, 55f)
        addBiomePart(box(2f, 7f, 2.2f, Color.valueOf("55545c"), attr), -53f, 3.5f, 55f)
        addBiomePart(box(12f, 1.8f, 2.5f, Color.valueOf("66616b"), attr), -58f, 7.5f, 55f)
        addBiomePart(box(1f, 1f, 1f, Color.valueOf("55d9e8"), attr), -60f, 1.1f, 53.8f)
        addBiomePart(box(1f, 1f, 1f, Color.valueOf("55d9e8"), attr), -56f, 1.1f, 53.8f)

        // Floating island with a block-built underside, a small grove and a crystal landmark.
        addBiomePart(box(13f, 2f, 12f, Color.valueOf("6c765a"), attr), 0f, 24f, -78f)
        addBiomePart(box(10f, 2f, 9f, Color.valueOf("56525c"), attr), 0f, 21.8f, -78f)
        addBiomePart(box(7f, 2f, 6f, Color.valueOf("45424d"), attr), 0f, 19.8f, -78f)
        addBiomePart(box(1.2f, 4f, 1.2f, Color.valueOf("49352e"), attr), -3f, 27f, -79f)
        addBiomePart(box(4f, 3f, 4f, Color.valueOf("35584a"), attr), -3f, 30f, -79f)
        addBiomePart(box(1.2f, 1.2f, 1.2f, Color.valueOf("55d9e8"), attr), 3f, 26f, -76f)

        // A stone crossing marks the route between the home region and distant biomes.
        repeat(9) { i ->
            addBiomePart(box(3.2f, .3f, 1.8f, Color.valueOf("8b8177"), attr), -12f + i * 3f, .18f, 36f)
        }
    }

    private fun createVoxelWorld() {
        val prefs = Gdx.app.getPreferences("demon-save")
        minedVoxelIds.clear()
        minedVoxelIds.addAll(prefs.getString("minedVoxelIds", "").split(',').filter { it.isNotBlank() })
        voxelBlocks.clear()
        val rng = Random(1701)
        repeat(96) { index ->
            var x = 0f
            var z = 0f
            var attempts = 0
            do {
                x = rng.nextInt(-86, 87).toFloat()
                z = rng.nextInt(-86, 87).toFloat()
                attempts++
            } while (attempts < 30 && kotlin.math.abs(x) < 23f && kotlin.math.abs(z) < 23f)
            val kind = when {
                z < -52f && x > 30f -> when (index % 3) { 0 -> "crystal"; 1 -> "gold"; else -> "stone" }
                x < -45f && z < -15f -> if (index % 2 == 0) "crystal" else "iron"
                z > 40f -> if (index % 3 == 0) "wood" else "dirt"
                x > 40f -> if (index % 2 == 0) "iron" else "stone"
                else -> when (index % 12) {
                    0 -> "iron"
                    1 -> "gold"
                    2 -> "crystal"
                    in 3..6 -> "stone"
                    in 7..9 -> "wood"
                    else -> "dirt"
                }
            }
            val id = "natural-$index"
            if (id !in minedVoxelIds) addVoxelBlock(id, kind, x, z, false)
        }
        prefs.getString("placedVoxelBlocks", "").split(';').filter { it.isNotBlank() }.forEach { record ->
            val part = record.split('|')
            if (part.size == 4) {
                val kind = part[0]
                val x = part[1].toFloatOrNull()
                val z = part[2].toFloatOrNull()
                val id = part[3]
                if (x != null && z != null && id.isNotBlank()) addVoxelBlock(id, kind, x, z, true)
            }
        }
    }

    private fun addVoxelBlock(id: String, kind: String, x: Float, z: Float, placed: Boolean) {
        val model = when (kind) {
            "wood" -> voxelWoodBlockModel
            "stone" -> stoneOreModel
            "iron" -> ironOreModel
            "gold" -> goldOreModel
            "crystal" -> voxelCrystalBlockModel
            else -> voxelDirtBlockModel
        }
        val instance = ModelInstance(model)
        instance.transform.setToTranslation(x, .55f, z)
        scene.add(instance)
        voxelBlocks.add(VoxelBlock3D(id, kind, x, z, instance, placed))
    }

    private fun createDragonling(x: Float, z: Float): Dragonling3D = Dragonling3D(
        x = x, z = z,
        body = ModelInstance(dragonBodyModel),
        head = ModelInstance(dragonHeadModel),
        wingLeft = ModelInstance(dragonWingModel),
        wingRight = ModelInstance(dragonWingModel),
        tail = ModelInstance(dragonTailModel)
    )

    private fun createNoiseTexture(size:Int, base:Color, seed:Int, masonry:Boolean):Texture {
        // Low-resolution tile painting with nearest-neighbour sampling gives every surface
        // a crisp Minecraft-like pixel/block texture instead of smooth photographic noise.
        val pixmap=Pixmap(size,size,Pixmap.Format.RGBA8888)
        val rng=Random(seed)
        val pixel=maxOf(1,size/64)
        for(y in 0 until size step pixel) for(x in 0 until size step pixel) {
            val cellX=x/pixel
            val cellY=y/pixel
            val broad = if(masonry) 1f else .88f + .20f * kotlin.math.sin(cellX*.72f) * kotlin.math.cos(cellY*.61f)
            var factor=(.78f+rng.nextFloat()*.34f)*broad
            if(masonry && (cellY%7==0 || (cellX+(if((cellY/7)%2==0) 0 else 4))%10==0)) factor*=.56f
            if(!masonry) {
                val speck=rng.nextFloat()
                if(speck<.035f) factor*=.62f
                else if(speck>.965f) factor*=1.22f
                if(cellX%8==0 || cellY%8==0) factor*=.96f
            }
            pixmap.setColor((base.r*factor).coerceIn(0f,1f),(base.g*factor).coerceIn(0f,1f),(base.b*factor).coerceIn(0f,1f),1f)
            pixmap.fillRectangle(x,y,pixel,pixel)
        }
        val texture=Texture(pixmap)
        texture.setFilter(Texture.TextureFilter.Nearest,Texture.TextureFilter.Nearest)
        pixmap.dispose()
        return texture
    }

    private fun texturedBox(w:Float,h:Float,d:Float,texture:Texture,attr:Long):Model =
        builder.createBox(w,h,d,Material(TextureAttribute.createDiffuse(texture),ColorAttribute.createDiffuse(Color.WHITE)),attr)

    private fun box(w:Float,h:Float,d:Float,c:Color,attr:Long):Model =
        builder.createBox(w,h,d, Material(ColorAttribute.createDiffuse(c)), attr)
    private fun sphere(r:Float,c:Color,attr:Long):Model =
        builder.createSphere(r*2,r*2,r*2,16,12,Material(ColorAttribute.createDiffuse(c)),attr)
    private fun cylinder(w:Float,h:Float,d:Float,c:Color,attr:Long):Model =
        builder.createCylinder(w,h,d,12,Material(ColorAttribute.createDiffuse(c)),attr)

    private fun rebuildCastle() {
        castleParts.forEach { scene.remove(it) }; castleParts.clear()
        val scale = 1f + (land-1).coerceAtMost(30)*.075f
        fun part(model:Model,x:Float,y:Float,z:Float,sx:Float=1f,sy:Float=1f,sz:Float=1f) {
            val i=ModelInstance(model); i.transform.setToTranslation(x,y,z); i.transform.scale(sx,sy,sz)
            castleParts.add(i); scene.add(i)
        }
        // Original dark-fantasy tower-defense keep: layered tower, battlements, spires and a living crystal.
        part(wallModel,0f,1.1f,0f,scale,1f,scale)
        part(platformModel,0f,2.55f,0f,scale,1f,scale)
        for (x in listOf(-4.2f,4.2f)) for (z in listOf(-3.7f,3.7f)) {
            part(towerModel,x,3f,z,scale,1f,scale)
            part(spikeModel,x,5.1f,z,.8f,1f,.8f)
        }
        part(towerDarkModel,0f,4.1f,0f,scale,1.1f,scale)
        part(towerFloorModel,0f,5.45f,0f,scale,1f,scale)
        part(towerDarkModel,0f,6.65f,0f,.72f*scale,.9f,.72f*scale)
        part(roofModel,0f,7.65f,0f,.85f*scale,1f,.85f*scale)
        part(spikeModel,0f,9.0f,0f,1.15f,1.25f,1.15f)
        // Crown-like battlements and blood-red windows give the keep a readable silhouette.
        // Add stone-framed arrow slits, lintels and a complete crenellated parapet.
        for (z in listOf(-3.05f,3.05f)) for (x in listOf(-2.35f,-.8f,.8f,2.35f)) {
            part(crenelModel,x,5.78f,z,.8f,.75f,.8f)
        }
        for (x in listOf(-3.05f,3.05f)) for (z in listOf(-2.25f,0f,2.25f)) {
            part(crenelModel,x,5.78f,z,.8f,.75f,.8f)
        }
        for (x in listOf(-3.1f,-1.55f,0f,1.55f,3.1f)) {
            part(spikeModel,x,3.55f,-3.18f,.42f,.42f,.42f)
            part(spikeModel,x,3.55f,3.18f,.42f,.42f,.42f)
        }
        for (z in listOf(-2.2f,0f,2.2f)) {
            part(windowFrameModel,-2.43f,4.35f,z,.8f,.9f,.8f)
            part(windowFrameModel,2.43f,4.35f,z,.8f,.9f,.8f)
            part(windowGlowModel,-2.43f,4.35f,z,.62f,.72f,.62f)
            part(windowGlowModel,2.43f,4.35f,z,.62f,.72f,.62f)
        }
        part(bannerModel,-4.55f,3.2f,0f)
        part(bannerModel,4.55f,3.2f,0f)
        part(throneBaseModel,0f,3.3f,0f)
        part(orbModel,0f,4.7f,0f,1.2f,1.2f,1.2f)
    }

    private fun buildTowerVisual(tower: DefenseTower3D) {
        tower.visuals.forEach { scene.remove(it) }; tower.visuals.clear()
        fun piece(model: Model, x: Float, y: Float, z: Float, sx: Float = 1f, sy: Float = 1f, sz: Float = 1f) {
            val inst = ModelInstance(model)
            inst.transform.setToTranslation(x,y,z); inst.transform.scale(sx,sy,sz)
            tower.visuals.add(inst); scene.add(inst)
        }
        val h = 1f + (tower.level-1).coerceAtMost(5)*.32f
        piece(towerBaseModel,tower.x,.35f,tower.z)
        piece(if(tower.type=="جادویی") towerDarkModel else defenseTowerModel,tower.x,1.9f+h*.5f,tower.z,1f,1f+h*.18f,1f)
        piece(towerDeckModel,tower.x,3.9f+h,tower.z)
        for (dx in listOf(-.72f,.72f)) for (dz in listOf(-.72f,.72f)) piece(crenelModel,tower.x+dx,4.35f+h,tower.z+dz)
        piece(roofModel,tower.x,4.65f+h,tower.z,.46f,.55f,.46f)
        piece(bannerModel,tower.x+1.05f,3.9f+h,tower.z,.75f,.85f,.75f)
        if(tower.type=="جادویی") piece(orbModel,tower.x,5.25f+h,tower.z,.5f,.5f,.5f)
        if(tower.type=="توپخانه") piece(spikeModel,tower.x,5.1f+h,tower.z,.9f,.6f,.9f)
    }

    private fun addStructure(
        model: Model, x: Float, y: Float, z: Float,
        sx: Float = 1f, sy: Float = 1f, sz: Float = 1f
    ) {
        scene.add(ModelInstance(model).apply {
            transform.setToTranslation(x,y,z)
            transform.scale(sx,sy,sz)
        })
        // Give every house a pitched roof, a door and lit windows instead of a plain box silhouette.
        if (model === houseModel) {
            // Timber-framed cottages: roof, ridge, chimney, framed windows and a proper doorway.
            scene.add(ModelInstance(houseRoofModel).apply { transform.setToTranslation(x,y+1.42f,z); transform.scale(sx,1f,sz) })
            scene.add(ModelInstance(roofRidgeModel).apply { transform.setToTranslation(x,y+2.03f,z); transform.scale(sx,1f,sz) })
            scene.add(ModelInstance(chimneyModel).apply { transform.setToTranslation(x+(.72f*sx),y+1.92f,z-.48f*sz).scale(.52f,.62f,.52f) })
            scene.add(ModelInstance(doorModel).apply { transform.setToTranslation(x,y+.58f,z+1.22f) })
            scene.add(ModelInstance(windowFrameModel).apply { transform.setToTranslation(x-.72f*sx,y+.95f,z+1.24f) })
            scene.add(ModelInstance(windowFrameModel).apply { transform.setToTranslation(x+.72f*sx,y+.95f,z+1.24f) })
            scene.add(ModelInstance(houseWindowModel).apply { transform.setToTranslation(x-.72f*sx,y+.95f,z+1.34f) })
            scene.add(ModelInstance(houseWindowModel).apply { transform.setToTranslation(x+.72f*sx,y+.95f,z+1.34f) })
            for (dx in listOf(-1.08f,1.08f)) {
                scene.add(ModelInstance(timberBeamModel).apply { transform.setToTranslation(x+dx*sx,y+.95f,z+1.19f).scale(1f,.92f,1f) })
            }
            scene.add(ModelInstance(timberBeamModel).apply { transform.setToTranslation(x,y+.28f,z+1.2f).scale(8f,.12f,.9f) })
        }
        if (model === farmModel) {
            // Parallel crop rows break the flat green rectangle into readable cultivated soil.
            for (row in -2..2) {
                scene.add(ModelInstance(farmFurrowModel).apply {
                    transform.setToTranslation(x,y+.105f,z+row*.53f)
                })
                // Paired crop shoots give the field a planted, harvestable look rather than bare stripes.
                for (col in -3..3) {
                    val cropX=x+col*.48f
                    val cropZ=z+row*.53f
                    scene.add(ModelInstance(cropSproutModel).apply {
                        transform.setToTranslation(cropX,y+.34f,cropZ)
                        transform.rotate(Vector3.Y,((row+col)*17).toFloat())
                        transform.scale(.72f,.7f,.72f)
                    })
                }
            }
            for (side in listOf(-1f,1f)) {
                scene.add(ModelInstance(timberBeamModel).apply {
                    transform.setToTranslation(x+side*2.08f,y+.55f,z).scale(.42f,.5f,.42f)
                })
            }
        }
    }

    private fun addWallSegment(x: Float, z: Float) {
        val inst = ModelInstance(villageWallModel)
        inst.transform.setToTranslation(x,.85f,z)
        val sideWall = kotlin.math.abs(x) == 18f
        if (sideWall) inst.transform.rotate(Vector3.Y, 90f)
        scene.add(inst)
        villageWalls.add(VillageWallSegment(x,z,inst))
        // Stone merlons along the top make the rampart read as a fortified medieval wall.
        for (offset in listOf(-1.05f,1.05f)) {
            scene.add(ModelInstance(crenelModel).apply {
                transform.setToTranslation(
                    if (sideWall) x else x+offset,
                    1.98f,
                    if (sideWall) z+offset else z
                )
            })
        }
    }

    private fun buildVillageWalls() {
        // Dense overlapping masonry closes oversized gaps. One narrow gate remains on each face.
        for (x in -18..18 step 3) {
            if (kotlin.math.abs(x.toFloat()) > 1.5f) addWallSegment(x.toFloat(),-15f)
            if (kotlin.math.abs(x.toFloat()) > 1.5f) addWallSegment(x.toFloat(),15f)
        }
        // Extend side walls to the exact corners of the north/south walls.
        // The previous -12..12 range left a 3-unit hole at every corner.
        for (z in -15..15 step 3) {
            if (kotlin.math.abs(z.toFloat()) > 1.5f) addWallSegment(-18f,z.toFloat())
            if (kotlin.math.abs(z.toFloat()) > 1.5f) addWallSegment(18f,z.toFloat())
        }
        // Reinforced corner towers cover the visual seams where perpendicular wall meshes meet.
        for (x in listOf(-18f,18f)) for (z in listOf(-15f,15f)) {
            addStructure(towerModel,x,1.05f,z,1.08f,1.15f,1.08f)
            addStructure(spikeModel,x,2.95f,z,.72f,.8f,.72f)
        }
        // Gateposts and dark spikes frame each narrow entrance.
        for (z in listOf(-15f,15f)) for (x in listOf(-1.8f,1.8f)) {
            addStructure(towerModel,x,.95f,z,.82f,1f,.82f)
            addStructure(spikeModel,x,2.85f,z,.65f,.7f,.65f)
        }
        for (x in listOf(-18f,18f)) for (z in listOf(-1.8f,1.8f)) {
            addStructure(towerModel,x,.95f,z,.82f,1f,.82f)
            addStructure(spikeModel,x,2.85f,z,.65f,.7f,.65f)
        }
        for (x in listOf(-12f,0f,12f)) {
            if (x != 0f) {
                addStructure(archerPostModel,x,1.9f,-15f)
                addStructure(archerPostModel,x,1.9f,15f)
            }
        }
        for (z in listOf(-9f,9f)) {
            addStructure(archerPostModel,-18f,1.9f,z)
            addStructure(archerPostModel,18f,1.9f,z)
        }
    }

    private fun addRivalWallSegment(x: Float, z: Float, sideWall: Boolean) {
        scene.add(ModelInstance(villageWallModel).apply {
            transform.setToTranslation(x,.85f,z)
            if(sideWall) transform.rotate(Vector3.Y,90f)
        })
        // Stone battlements follow the wall direction, not the camera.
        for(offset in listOf(-1.05f,1.05f)) {
            scene.add(ModelInstance(crenelModel).apply {
                transform.setToTranslation(if(sideWall) x else x+offset,1.98f,if(sideWall) z+offset else z)
            })
        }
    }

    private fun addRivalCastle(x: Float, z: Float, index: Int) {
        val scale = if(index % 2 == 0) 1f else .88f
        addStructure(wallModel, x, 1.1f, z, scale, 1f, scale)
        addStructure(platformModel, x, 2.45f, z, scale, 1f, scale)
        addStructure(towerDarkModel, x, 3.8f, z, .72f*scale, .85f, .72f*scale)
        addStructure(towerFloorModel, x, 4.9f, z, .8f*scale, 1f, .8f*scale)
        addStructure(roofModel, x, 6.05f, z, .72f*scale, .9f, .72f*scale)
        for (dx in listOf(-4.3f,4.3f)) for (dz in listOf(-3.8f,3.8f)) {
            addStructure(towerModel, x+dx, 2.8f, z+dz, .82f, .9f, .82f)
            addStructure(spikeModel, x+dx, 4.9f, z+dz, .55f, .8f, .55f)
        }
        // Continuous rival-fortress walls with one narrow gate on each face.
        for (dx in listOf(-7f,-3.5f,3.5f,7f)) {
            addRivalWallSegment(x+dx,z-6.5f,false)
            addRivalWallSegment(x+dx,z+6.5f,false)
        }
        // Complete both side walls up to corner towers; only the central gate stays open.
        for (dz in listOf(-5.5f,-3.5f,3.5f,5.5f)) {
            addRivalWallSegment(x-7f,z+dz,true)
            addRivalWallSegment(x+7f,z+dz,true)
        }
        // Corner joints receive perpendicular overlapping wall pieces so the mesh cannot leave an open seam.
        for (gx in listOf(-7f,7f)) for (gz in listOf(-6.5f,6.5f)) {
            addRivalWallSegment(x+gx,z+gz,false)
            addRivalWallSegment(x+gx,z+gz,true)
            addStructure(towerModel,x+gx,1.15f,z+gz,.9f,1.05f,.9f)
            addStructure(spikeModel,x+gx,2.95f,z+gz,.62f,.72f,.62f)
        }
        for (gz in listOf(-3.25f,3.25f)) for (gx in listOf(-7f,7f)) {
            addStructure(towerModel,x+gx,.95f,z+gz,.72f,.8f,.72f)
        }
        addStructure(bannerModel, x-4.8f, 2.8f, z)
        addStructure(bannerModel, x+4.8f, 2.8f, z)
        repeat(4) { n ->
            val px = x + (n%2)*2.2f - 1.1f
            val pz = z + (n/2)*2.2f - 1.1f
            scene.add(ModelInstance(if(index%2==0) guardBody else workerBody).apply { transform.setToTranslation(px,.65f,pz) })
            scene.add(ModelInstance(skinModel).apply { transform.setToTranslation(px,1.45f,pz) })
        }
    }

    private fun buildRealmRoadsAndMines() {
        // Eight paved spokes connect every neighboring realm to the central trade crossroads.
        rivalCastlePositions.forEachIndexed { i, pos ->
            addStructure(roadModel, pos.first*.49f, .035f, pos.second*.49f, 1f, 1f, .82f)
            scene.last().transform.rotate(Vector3.Y, MathUtils.atan2(pos.first, pos.second) * MathUtils.radiansToDegrees)
            val mx = pos.first*.62f + if(pos.first<0) -3f else 3f
            val mz = pos.second*.62f + if(pos.second<0) -3f else 3f
            addStructure(mineModel,mx,1.15f,mz)
            addStructure(roofModel,mx,2.55f,mz,.65f,.7f,.65f)
            repeat(3) { n ->
                addStructure(oreModel,mx-1.1f+n*1.1f,.72f,mz+1.65f)
                addStructure(ironOreModel,mx-1.0f+n*1.0f,.62f,mz-1.7f)
                addStructure(stoneOreModel,mx-1.0f+n*1.0f,.68f,mz+2.65f,.8f,.8f,.8f)
                addStructure(goldOreModel,mx-1.0f+n*1.0f,.62f,mz-2.65f,.85f,.85f,.85f)
            }
            // A working-looking forge district sits beside each rival mine.
            val fx=mx + if(pos.first<0) 5.2f else -5.2f
            val fz=mz + if(pos.second<0) 2.8f else -2.8f
            addStructure(forgeModel,fx,1.15f,fz)
            addStructure(forgeRoofModel,fx,2.55f,fz,.78f,.8f,.78f)
            addStructure(chimneyModel,fx+1.0f,3.1f,fz-.65f,.8f,1f,.8f)
            addStructure(anvilModel,fx-1.65f,.48f,fz+1.0f)
            for(t in 1..3) {
                addStructure(bannerModel,pos.first*t*.22f,.8f,pos.second*t*.22f,.55f,.65f,.55f)
            }
        }
    }

    private fun createRealmResidents() {
        rivalCastlePositions.forEachIndexed { index, pos ->
            repeat(7) { n ->
                val x=pos.first+(Random.nextFloat()*7f-3.5f)
                val z=pos.second+(Random.nextFloat()*7f-3.5f)
                realmResidents.add(RealmResident(pos.first,pos.second,x,z,
                    pos.first+(Random.nextFloat()*7f-3.5f),pos.second+(Random.nextFloat()*7f-3.5f),
                    ModelInstance(if((n+index)%3==0) guardBody else workerBody),ModelInstance(skinModel)))
            }
            repeat(2) { n ->
                realmTravellers.add(RealmTraveller(index,n*.45f,if(n%2==0) 1f else -1f,
                    ModelInstance(if(index%2==0) scoutBody else workerBody),ModelInstance(skinModel)))
            }
        }
    }

    private fun returnToHomeCastle() {
        selectedRivalCastle = -1
        cameraTargetX = 0f; cameraTargetZ = 0f
        cameraDistance = 58f; cameraYaw = 35f; cameraElevation = 48f
        status = "به قلعه اصلی برگشتی؛ اژدهای نگهبان بالای قلمرو گشت می‌زند."
    }

    fun toggleRoamingMode() {
        roamingMode = !roamingMode
        if (roamingMode) {
            heroAutoCombat = false
            selectedRivalCastle = -1
            cameraDistance = 10f
            cameraElevation = 22f
            cameraTargetX = heroX
            cameraTargetZ = heroZ
        } else {
            heroMoveX = 0f
            heroMoveZ = 0f
            cameraDistance = 52f
            cameraElevation = 55f
            cameraTargetX = 0f
            cameraTargetZ = 0f
        }
        save()
        status = if (roamingMode)
            "گشت‌وگذار سوم‌شخص فعال شد؛ جوی‌استیک پایین چپ برای حرکت و کشیدن سمت راست برای چرخاندن دوربین."
        else "به نمای مدیریت قلمرو برگشتی؛ قهرمان در نقشه باقی می‌ماند."
    }

    fun setHeroMovement(x: Float, z: Float) {
        heroMoveX = x.coerceIn(-1f, 1f)
        heroMoveZ = z.coerceIn(-1f, 1f)
    }

    // Mine a real, visible voxel in the world. No random resource reward is given when no block is nearby.
    fun harvestNearbyBlock() {
        if (!roamingMode) return
        if (blockHarvestCooldown > 0f) {
            status = "برای کندن بلوک بعدی کمی صبر کن."
            return
        }
        val target = voxelBlocks.minByOrNull { block ->
            val dx = block.x - heroX
            val dz = block.z - heroZ
            dx * dx + dz * dz
        }
        if (target == null) {
            status = "اطراف تو بلوکی باقی نمانده؛ کمی دورتر برو."
            return
        }
        val dx = target.x - heroX
        val dz = target.z - heroZ
        if (dx * dx + dz * dz > 25f) {
            status = "برای استخراج باید به بلوک نزدیک‌تر شوی."
            return
        }
        voxelBlocks.remove(target)
        scene.remove(target.instance)
        if (!target.placedByPlayer) minedVoxelIds.add(target.id)
        when (target.kind) {
            "wood" -> { wood = (wood + 2).coerceAtMost(9999); status = "⛏ بلوک چوب واقعی شکسته شد: +۲ چوب." }
            "stone" -> { stone = (stone + 2).coerceAtMost(9999); status = "⛏ بلوک سنگ واقعی شکسته شد: +۲ سنگ." }
            "iron" -> { iron = (iron + 2).coerceAtMost(9999); status = "⛏ رگهٔ آهن استخراج شد: +۲ آهن." }
            "gold" -> { gold = (gold + 1).coerceAtMost(9999); status = "⛏ بلوک طلا استخراج شد: +۱ طلا." }
            "crystal" -> { research = (research + 1).coerceAtMost(999); gold = (gold + 1).coerceAtMost(9999); status = "💎 کریستال کهن استخراج شد: +۱ پژوهش و +۱ طلا." }
            else -> { stone = (stone + 1).coerceAtMost(9999); status = "🧱 بلوک خاک شکسته شد: +۱ سنگ." }
        }
        blockHarvestCooldown = 1.0f
        save()
    }

    // Place a persistent stone voxel in front of the hero; this consumes real resources.
    fun placeVoxelBlock() {
        if (!roamingMode) return
        if (wood < 1 || stone < 2) {
            status = "برای ساخت بلوک به ۱ چوب و ۲ سنگ نیاز داری."
            return
        }
        val angle = (cameraYaw + 180f) * MathUtils.degreesToRadians
        val rawX = heroX + MathUtils.sin(angle) * 2.4f
        val rawZ = heroZ + MathUtils.cos(angle) * 2.4f
        val x = (kotlin.math.round(rawX / 1.5f) * 1.5f).coerceIn(-89f, 89f)
        val z = (kotlin.math.round(rawZ / 1.5f) * 1.5f).coerceIn(-89f, 89f)
        if (voxelBlocks.any { block ->
                val dx = block.x - x
                val dz = block.z - z
                dx * dx + dz * dz < 1.8f
            }) {
            status = "اینجا جا برای بلوک نیست؛ کمی جابه‌جا شو."
            return
        }
        wood -= 1
        stone -= 2
        addVoxelBlock("placed-${System.currentTimeMillis()}", "stone", x, z, true)
        status = "🧱 بلوک سنگی ساخته و در جهان قرار گرفت؛ ۱ چوب و ۲ سنگ مصرف شد."
        save()
    }

    private fun updateHeroRoaming(dt: Float) {
        if (!roamingMode) return
        val magnitude = kotlin.math.sqrt(heroMoveX * heroMoveX + heroMoveZ * heroMoveZ)
        if (magnitude > .05f) {
            val sx = heroMoveX / magnitude
            val sz = heroMoveZ / magnitude
            val yaw = cameraYaw * MathUtils.degreesToRadians
            val worldX = sx * MathUtils.cos(yaw) + sz * MathUtils.sin(yaw)
            val worldZ = sz * MathUtils.cos(yaw) - sx * MathUtils.sin(yaw)
            val speed = 7.0f * dt
            heroX = (heroX + worldX * speed).coerceIn(-92f, 92f)
            heroZ = (heroZ + worldZ * speed).coerceIn(-92f, 92f)
        }
        cameraTargetX = heroX
        cameraTargetZ = heroZ
    }

    fun queueCameraGesture(dx: Float, dy: Float, zoomFactor: Float = 1f) {
        pendingCameraDragX += dx
        pendingCameraDragY += dy
        if(zoomFactor.isFinite() && zoomFactor > 0f) pendingCameraZoom = (pendingCameraZoom * zoomFactor).coerceIn(.75f,1.35f)
    }

    private fun updateCameraFromInput() {
        val dx = pendingCameraDragX; val dy = pendingCameraDragY; val zoom = pendingCameraZoom
        pendingCameraDragX = 0f; pendingCameraDragY = 0f; pendingCameraZoom = 1f
        cameraYaw = (cameraYaw - dx*.28f) % 360f
        if (roamingMode) {
            cameraElevation = (cameraElevation + dy*.18f).coerceIn(8f,45f)
            cameraDistance = (cameraDistance / zoom).coerceIn(7f,16f)
            cameraTargetX = heroX
            cameraTargetZ = heroZ
        } else {
            cameraElevation = (cameraElevation + dy*.18f).coerceIn(18f,72f)
            cameraDistance = (cameraDistance / zoom).coerceIn(18f,155f)
        }
        val elev = cameraElevation * MathUtils.degreesToRadians
        val yaw = cameraYaw * MathUtils.degreesToRadians
        val horizontal = cameraDistance * MathUtils.cos(elev)
        camera.position.set(cameraTargetX + MathUtils.sin(yaw)*horizontal,
            cameraDistance * MathUtils.sin(elev), cameraTargetZ + MathUtils.cos(yaw)*horizontal)
        camera.lookAt(cameraTargetX, 0f, cameraTargetZ)
        camera.update()
    }

    private fun focusCastle(index: Int) {
        selectedRivalCastle = (index + rivalCastlePositions.size) % rivalCastlePositions.size
        cameraTargetX = rivalCastlePositions[selectedRivalCastle].first
        cameraTargetZ = rivalCastlePositions[selectedRivalCastle].second
        cameraDistance = 25f
        status = "نمای قلعه همسایه " + (selectedRivalCastle+1) + "؛ با کشیدن انگشت دوربین را بچرخان و با دو انگشت بزرگ‌نمایی کن."
    }

    private fun buildSpecialTower(type:String) {
        val cost = when(type) { "کماندار" -> Triple(10,12,3); "جادویی" -> Triple(14,12,8); else -> Triple(16,18,10) }
        if(wood<cost.first || stone<cost.second || iron<cost.third) {
            status="منابع برای ساخت برج $type کافی نیست."
            return
        }
        val spots=listOf(-15f to -12f,15f to -12f,-15f to 12f,15f to 12f,-22f to 0f,22f to 0f,-18f to -18f,18f to 18f)
        val spot=spots.firstOrNull { (x,z)-> defenseTowers.none { kotlin.math.abs(it.x-x)<2f && kotlin.math.abs(it.z-z)<2f } }
        if(spot==null) { status="جای خالی برای برج تازه نداریم؛ برج‌ها را ارتقا بده."; return }
        wood-=cost.first; stone-=cost.second; iron-=cost.third
        defenseTowers.add(DefenseTower3D(spot.first,spot.second,towerUpgradeLevel,type))
        val model=when(type) { "کماندار" -> defenseTowerModel; "جادویی" -> towerDarkModel; else -> towerModel }
        buildTowerVisual(defenseTowers.last())
        status="برج $type ساخته شد؛ ${defenseTowers.size} برج از قلمرو دفاع می‌کنند."
    }

    private fun addPerson(kind:String,x:Float,z:Float) {
        val bodyModel=when(kind){"guard"->guardBody;"scout"->scoutBody;else->workerBody}
        val p=Person3D(kind,x,z,x+Random.nextFloat()*5f-2.5f,z+Random.nextFloat()*5f-2.5f,
            body=ModelInstance(bodyModel),head=ModelInstance(skinModel),legs=ModelInstance(legModel),
            arms=ModelInstance(armModel),shadow=ModelInstance(shadowModel),
            helmet=if(kind=="guard") ModelInstance(guardHelmetModel) else null,
            shield=if(kind=="guard") ModelInstance(guardShieldModel) else null,
            weapon=if(kind=="guard") ModelInstance(guardWeaponModel) else null,
            goalMarker=ModelInstance(when(kind) { "guard" -> guardMarkerModel; "scout" -> scoutMarkerModel; else -> workerMarkerModel }))
        people3d.add(p)
    }

    fun action(label:String) {
        when(label) {
            "نمای خدا" -> {
                godView = !godView
                cameraTargetX = 0f; cameraTargetZ = 0f
                cameraElevation = if(godView) 68f else 48f
                cameraDistance = if(godView) 62f else 36f
                status = if(godView) "نمای خدا فعال شد؛ تمام قلمرو را از بالا می‌بینی." else "نمای نزدیک فعال شد؛ با کشیدن انگشت زاویه را تغییر بده."
            }
            "سرعت" -> {
                simulationSpeed = if(simulationSpeed < 1.5f) 2f else if(simulationSpeed < 2.5f) 3f else 1f
                status = "سرعت شبیه‌سازی: ${simulationSpeed.toInt()} برابر."
            }
            "دفاع خودکار" -> { heroAutoCombat = !heroAutoCombat; status = if(heroAutoCombat) "فرمان دفاع خودکار فعال شد؛ قهرمان و سواره‌نظام به مهاجمان یورش می‌برند." else "دفاع خودکار قهرمان خاموش شد؛ برج‌ها و نگهبانان همچنان دفاع می‌کنند." }
            "ساخت" -> {
                if(wood>=15 && stone>=8) {
                    wood-=15; stone-=8; land=(land+1).coerceAtMost(40); rebuildCastle()
                    status="قلمرو گسترش یافت؛ قلعه بزرگ‌تر شد."
                } else status="برای گسترش قلعه چوب و سنگ کافی نیست."
            }
            "سربازگیری" -> if(wood>=4 && food>=5) {wood-=4;food-=5;army++;addPerson("guard",Random.nextFloat()*8f-4f,Random.nextFloat()*8f-4f);status="سرباز تازه به نگهبانان پیوست."} else status="غذا یا چوب کافی نیست."
            "جاسوسان" -> if(food>=3) {food-=3;addPerson("scout",Random.nextFloat()*12f-6f,Random.nextFloat()*12f-6f);status="جاسوس تازه برای یافتن منابع فرستاده شد."} else status="غذای کافی برای جاسوس نداریم."
            "فتح" -> {land=(land+1).coerceAtMost(30);wood+=12;stone+=8;gold+=5;rebuildCastle();status="سرزمین تازه فتح شد و منابع به دست آمد."}
            "آب‌وآذوقه" -> {food+=25;water+=20;status="مردم برای بقا به جست‌وجوی آب و غذا فرستاده شدند."}
            "ارتقا" -> if(gold>=20 && stone>=10){gold-=20;stone-=10;castleHp=(castleHp+20).coerceAtMost(100);army+=2;status="قلعه ارتقا یافت؛ دو نگهبان جادویی اضافه شدند."}else status="برای ارتقا ۲۰ طلا و ۱۰ سنگ لازم است."
            "برج‌ها" -> {
                val spots=listOf(-15f to -12f,15f to -12f,-15f to 12f,15f to 12f,-22f to 0f,22f to 0f)
                val spot=spots.firstOrNull { (x,z)-> defenseTowers.none { kotlin.math.abs(it.x-x)<2f && kotlin.math.abs(it.z-z)<2f } }
                if(spot==null) status="تمام جایگاه‌های دفاعی پر شده‌اند؛ برج‌های موجود را ارتقا بده."
                else if(wood>=12 && stone>=15 && iron>=5) {
                    wood-=12;stone-=15;iron-=5
                    val newTower = DefenseTower3D(spot.first,spot.second,towerUpgradeLevel)
                    defenseTowers.add(newTower)
                    buildTowerVisual(newTower)
                    status="برج دفاعی تازه ساخته شد؛ اکنون ${defenseTowers.size} برج از قلمرو محافظت می‌کنند."
                } else status="برای ساخت برج به ۱۲ چوب، ۱۵ سنگ و ۵ آهن نیاز داری."
            }
            "برج کماندار" -> buildSpecialTower("کماندار")
            "برج جادویی" -> buildSpecialTower("جادویی")
            "برج توپخانه" -> buildSpecialTower("توپخانه")
            "ارتقای برج" -> if(gold>=18 && iron>=10 && stone>=10) {
                gold-=18;iron-=10;stone-=10;towerUpgradeLevel=(towerUpgradeLevel+1).coerceAtMost(8)
                defenseTowers.forEach { tower ->
                    tower.level=towerUpgradeLevel
                    buildTowerVisual(tower)
                }
                status="ارتقای سطح $towerUpgradeLevel انجام شد؛ تاج برج‌ها نمایان شد و برد و قدرت حمله بیشتر شد."
            } else status="برای ارتقای برج‌ها به ۱۸ طلا، ۱۰ آهن و ۱۰ سنگ نیاز داری."
            "ذخیره" -> save()
            "قلعه‌ها" -> focusCastle(selectedRivalCastle+1)
            "بازگشت" -> returnToHomeCastle()
            "اتحاد" -> {
                if(gold>=12 && food>=10) {
                    gold-=12; food-=10; allies=(allies+1).coerceAtMost(8)
                    status="پیمان با قلعه همسایه بسته شد؛ متحدان "+allies+"/4."
                } else status="برای پیمان، ۱۲ طلا و ۱۰ غذا لازم است."
            }
            "پژوهش" -> {
                if(gold>=10 && iron>=5) {
                    gold-=10; iron-=5; research++
                    status="دانش اهریمنی به سطح "+research+" رسید؛ بهره‌وری قلمرو افزایش یافت."
                } else status="برای پژوهش ۱۰ طلا و ۵ آهن لازم است."
            }
            "معدن‌ها" -> {
                if(ironMineTimer<=0f) {
                    val mined=15+land*2
                    iron=(iron+mined).coerceAtMost(9999)
                    ironMineTimer=18f
                    status="معدن آهن فعال شد: $mined آهن استخراج شد. تولید خودکار هم هر روز ادامه دارد."
                } else status="معدن در حال استخراج است؛ ${ironMineTimer.toInt()} ثانیه دیگر آماده می‌شود."
            }
            "آذرخش" -> {
                if(heroSkillTimer<=0f && gold>=8) {
                    gold-=8
                    val defeated=minOf(enemies.size,3)
                    repeat(defeated){if(enemies.isNotEmpty()) enemies.removeAt(enemies.lastIndex)}
                    heroSkillTimer=12f
                    status="قدرت اهریمنی آذرخش فعال شد؛ $defeated دشمن نابود شدند."
                } else status=if(gold<8) "برای آذرخش ۸ طلا لازم است." else "قدرت قهرمان هنوز در حال بازیابی است."
            }
            "شفا" -> {
                if(heroSkillTimer<=0f && food>=5) {
                    food-=5;castleHp=(castleHp+18).coerceAtMost(100);heroSkillTimer=12f
                    status="جادوی شفا فعال شد؛ استحکام قلعه افزایش یافت."
                } else status=if(food<5) "برای شفا ۵ غذا لازم است." else "قدرت قهرمان هنوز در حال بازیابی است."
            }
            "قهرمان" -> {
                heroAutoCombat = !heroAutoCombat
                status = if(heroAutoCombat) "قهرمان وارد حالت نبرد خودکار شد؛ به دشمن نزدیک می‌شود و حمله می‌کند." else "قهرمان در کنار قلعه ایستاد؛ نبرد خودکار خاموش شد."
            }
            "یورش" -> {
                if(heroSkillTimer<=0f) {
                    army+=2
                    heroSkillTimer=12f
                    status="فرمان یورش صادر شد؛ دو جنگجوی اهریمنی به سپاه پیوستند."
                } else status="فرمان قهرمان در حال بازیابی است."
            }
            "تجارت" -> {
                if(selectedRivalCastle < 0) status = "ابتدا «قلعه‌ها» را بزن و یک همسایه را انتخاب کن؛ سپس تجارت کن."
                else if(wood >= 15) { wood -= 15; gold += 8; status = "با قلعه همسایه " + (selectedRivalCastle+1) + " دادوستد شد: ۱۵ چوب در برابر ۸ طلا." }
                else if(food >= 20) { food -= 20; stone += 8; status = "با قلعه همسایه " + (selectedRivalCastle+1) + " دادوستد شد: ۲۰ غذا در برابر ۸ سنگ." }
                else status = "برای تجارت به ۱۵ چوب یا ۲۰ غذا نیاز داری."
            }
            "راهنما" -> status="همه‌چیز خودکار است؛ با یک انگشت دوربین را بچرخان، با دو انگشت بزرگ‌نمایی کن. نمای خدا دید کلی می‌دهد."
            "رویدادها" -> { eventTimer=0f; triggerRealmEvent() }
            "ماموریت" -> {
                if(enemies.isEmpty()) { completedQuests++; questProgress=0; gold+=15; research++; status="ماموریت تکمیل شد؛ ۱۵ طلا و یک پژوهش پاداش گرفتی." }
                else { questProgress++; status="ماموریت دفاع: ${enemies.size} مهاجم باقی مانده؛ با دفاع خودکار آنها را شکست بده." }
            }
            "یادگار" -> {
                if(gold>=25 && research>=2) { gold-=25; artifactCount++; castleHp=(castleHp+10).coerceAtMost(100); status="یادگار باستانی پیدا شد؛ اثرش سلامت قلعه و شهرت را تقویت کرد." }
                else status="برای کاوش یادگار به ۲۵ طلا و سطح پژوهش ۲ نیاز داری."
            }
            "سیاست" -> {
                policyFocus=(policyFocus+1)%4
                status=when(policyFocus) {0->"سیاست قلمرو: اقتصاد؛ تولید چوب و غذا تقویت می‌شود.";1->"سیاست قلمرو: دفاع؛ نگهبان‌گیری و تعمیر دیوار اولویت دارد.";2->"سیاست قلمرو: پژوهش؛ دانش و درآمد طلا تقویت می‌شود.";else->"سیاست قلمرو: جمعیت؛ رشد مردم و شادی اولویت دارد."}
            }
            "خاندان" -> {
                if(heirReady) { dynastyGeneration++; heirReady=false; dynastyName="خاندان اهریمن نسل $dynastyGeneration"; realmReputation+=10; status="جانشینی با موفقیت انجام شد؛ $dynastyName بر تخت نشست." }
                else status="وارث هنوز آماده نیست؛ جمعیت و رضایت مردم را بالا نگه دار."
            }
            "آب‌وهوا" -> { weather=when(weather) {"آرام"->"بارانی";"بارانی"->"مه‌آلود";"مه‌آلود"->"طوفانی";else->"آرام"}; status="آب‌وهوای قلمرو تغییر کرد: $weather." }
            "خزانه" -> {
                if(gold>=30 && stone>=20) {gold-=30;stone-=20;treasuryLevel=(treasuryLevel+1).coerceAtMost(10);realmReputation+=5;status="خزانه به سطح $treasuryLevel ارتقا یافت؛ تجارت و درآمد آینده بهتر می‌شود."}
                else status="برای ارتقای خزانه ۳۰ طلا و ۲۰ سنگ لازم است."
            }
            "پیشرفت" -> status="پیشرفت امپراتوری: سطح $land، نسل $dynastyGeneration، یادگار $artifactCount، ماموریت $completedQuests، دستاورد $achievementCount، شهرت $realmReputation."
        }
    }

    override fun render() {
        if (fatalError) {
            Gdx.gl.glClearColor(.08f,.025f,.04f,1f)
            Gdx.gl.glClear(GL20.GL_COLOR_BUFFER_BIT or GL20.GL_DEPTH_BUFFER_BIT)
            return
        }
        try {
            renderScene()
        } catch (t: Throwable) {
            fatalError = true
            status = "خطای گرافیک: ${t.javaClass.simpleName}: ${t.message ?: "بدون جزئیات"}"
            Gdx.app?.error("DEMON_RENDER", status, t)
        }
    }

    private fun updateWeatherParticles(dt: Float) {
        val raining = weather == "بارانی" || weather == "طوفانی"
        val snowing = season == "زمستان" && weather != "طوفانی"
        rainParticles.forEachIndexed { index, p ->
            if (raining) {
                var y=p.transform.getTranslation(Vector3()).y
                if (y < .15f || y > 22f || index==0) {
                    p.transform.setToTranslation(cameraTargetX+Random.nextFloat()*58f-29f,8f+Random.nextFloat()*13f,cameraTargetZ+Random.nextFloat()*58f-29f)
                    y=p.transform.getTranslation(Vector3()).y
                }
                val pos=p.transform.getTranslation(Vector3())
                p.transform.setToTranslation(pos.x-.12f,y-dt*(if(weather=="طوفانی") 23f else 16f),pos.z+.08f)
            } else p.transform.setToTranslation(0f,-150f,0f)
        }
        snowParticles.forEachIndexed { index, p ->
            if (snowing) {
                val pos=p.transform.getTranslation(Vector3())
                var y=pos.y
                if(y<.2f || y>18f || index==0) {
                    p.transform.setToTranslation(cameraTargetX+Random.nextFloat()*60f-30f,7f+Random.nextFloat()*10f,cameraTargetZ+Random.nextFloat()*60f-30f)
                    y=p.transform.getTranslation(Vector3()).y
                }
                val now=p.transform.getTranslation(Vector3())
                p.transform.setToTranslation(now.x+MathUtils.sin(time+index)*dt*.7f,y-dt*2.1f,now.z+MathUtils.cos(time*.7f+index)*dt*.5f)
            } else p.transform.setToTranslation(0f,-150f,0f)
        }
    }

    private fun renderScene() {
        val dt=Gdx.graphics.deltaTime.coerceAtMost(.05f) * simulationSpeed
        blockHarvestCooldown = (blockHarvestCooldown - dt).coerceAtLeast(0f)
        time+=dt
        updateCivilizationVehicles(dt)
        // Dynamic day-night lighting makes the realm visibly change without manual commands.
        val cycle = ((time % 180f) / 180f) * MathUtils.PI2
        visualDaylight = .28f + .52f * ((MathUtils.sin(cycle - MathUtils.PI/2f) + 1f) * .5f)
        val ambient = env.get(ColorAttribute.AmbientLight) as ColorAttribute
        ambient.color.set(.20f + visualDaylight*.58f, .23f + visualDaylight*.52f, .31f + visualDaylight*.42f, 1f)
        // Sunlight warms the scene by day; cool fill light becomes dominant at night.
        warmSunLight.color.set(.28f + visualDaylight*.70f, .30f + visualDaylight*.62f, .38f + visualDaylight*.48f, 1f)
        coolFillLight.color.set(.20f + (1f-visualDaylight)*.24f, .22f + (1f-visualDaylight)*.25f, .34f + (1f-visualDaylight)*.34f, 1f)
        eventTimer += dt
        autoSaveTimer += dt
        dynastyTimer += dt
        if(autoSaveTimer>=45f) { autoSaveTimer=0f; save() }
        if(dynastyTimer>=90f) {
            dynastyTimer=0f
            if(people3d.size>=25 && happiness>=55) heirReady=true
        }
        if(eventTimer>=58f) { eventTimer=0f; triggerRealmEvent() }
        // Thirty autonomous world systems feed back into the live simulation.
        worldSystems.advance(
            dt, day, season, weather, people3d.size, enemies.size, army, food, water,
            wood, stone, iron, gold, allies, research, castleHp
        )?.let { pulse ->
            food = (food + pulse.food).coerceIn(0, 9999)
            water = (water + pulse.water).coerceIn(0, 9999)
            wood = (wood + pulse.wood).coerceIn(0, 9999)
            stone = (stone + pulse.stone).coerceIn(0, 9999)
            iron = (iron + pulse.iron).coerceIn(0, 9999)
            gold = (gold + pulse.gold).coerceIn(0, 9999)
            happiness = (happiness + pulse.happiness).coerceIn(0, 100)
            research = (research + pulse.research).coerceIn(0, 999)
            army = (army + pulse.army).coerceIn(0, 999)
            castleHp = (castleHp + pulse.castleHp).coerceIn(0, 100)
            allies = (allies + pulse.allies).coerceIn(0, 8)
            realmReputation = (realmReputation + pulse.reputation).coerceAtLeast(0)
            artifactCount = (artifactCount + pulse.artifacts).coerceAtLeast(0)
            completedQuests = (completedQuests + pulse.quest).coerceAtLeast(0)
            repeat(pulse.people.coerceAtLeast(0)) {
                if (people3d.size < 180 && food > 2 && water > 2) {
                    addPerson("worker", Random.nextFloat() * 40f - 20f, Random.nextFloat() * 40f - 20f)
                    food -= 2
                    water -= 2
                }
            }
            if (pulse.enemyDamage > 0) {
                enemies.sortedBy { it.x * it.x + it.z * it.z }.take(6).forEach { it.hp -= pulse.enemyDamage }
                enemies.removeAll { it.hp <= 0 }
            }
            status = pulse.message
            save()
        }
        val dragonNearEnemy = enemies.any { enemy ->
            val dx = enemy.x - dragonWorldX
            val dz = enemy.z - dragonWorldZ
            dx * dx + dz * dz < 400f
        }
        advancedSystems.advance(
            dt, season, weather, people3d.count { it.kind == "worker" }, people3d.size,
            food, water, enemies.size, defenseTowers.size, dragonNearEnemy
        )?.let { pulse ->
            wood = (wood + pulse.wood).coerceIn(0, 9999)
            food = (food + pulse.food).coerceIn(0, 9999)
            water = (water + pulse.water).coerceIn(0, 9999)
            happiness = (happiness + pulse.happiness).coerceIn(0, 100)
            castleHp = (castleHp - pulse.castleDamage).coerceAtLeast(0)
            if (pulse.enemyDamage > 0) {
                enemies.sortedBy { it.x * it.x + it.z * it.z }.take(6).forEach { it.hp -= pulse.enemyDamage }
                enemies.removeAll { it.hp <= 0 }
            }
            status = pulse.message
        }
        waterSourceTimer += dt
        if(waterSourceTimer >= 5f) {
            waterSourceTimer = 0f
            val workers = people3d.count { it.kind == "worker" }
            water = (water + 2 + land/4 + workers/12).coerceAtMost(9999)
        }
        // No numbered waves: small enemy patrols arrive occasionally and unpredictably.
        enemySpawnTimer -= dt
        if(enemySpawnTimer <= 0f) {
            wave++
            val count = (3 + wave).coerceAtMost(10)
            repeat(count) {
                val side=Random.nextInt(4)
                val edge=Random.nextFloat()*32f-16f
                val ex=when(side){0->-78f;1->78f;else->edge*4.8f}
                val ez=when(side){2->-78f;3->78f;else->edge*4.8f}
                enemies.add(Enemy3D(ex,ez,3 + wave/2,ModelInstance(enemyModel),ModelInstance(enemyHeadModel)))
            }
            enemySpawnTimer = (38f - wave.coerceAtMost(20)*.7f).coerceAtLeast(22f) + Random.nextFloat()*7f
            if(wave % 5 == 0) {
                val bossX = if(Random.nextBoolean()) -26f else 26f
                enemies.add(Enemy3D(bossX,0f,18+wave*2,ModelInstance(enemyModel),ModelInstance(enemyHeadModel),isBoss=true))
                status = "فرماندهٔ دشمن ظاهر شد! همهٔ برج‌ها و اژدها به دفاع برخیزند."
            }
            status = if(wave % 5 == 0) "فرماندهٔ دشمن ظاهر شد؛ $count مهاجم نیز حمله می‌کنند!" else "موج $wave حمله آغاز شد؛ $count مهاجم به سوی دیوارها می‌آیند!"
            // Every third raid is a rewarding realm milestone; growth and economy remain automatic.
            if(wave % 3 == 0) {
                gold = (gold + 12 + wave).coerceAtMost(9999)
                iron = (iron + 8 + land).coerceAtMost(9999)
                stone = (stone + 10).coerceAtMost(9999)
                if(land < 40 && wood >= 18 && stone >= 18) {
                    wood -= 18; stone -= 18; land++
                    rebuildCastle()
                    status = "پیروزی بزرگ! قلمرو به سطح $land رسید؛ قلعه گسترش یافت و پاداش منابع دریافت شد."
                } else status = "پاداش یورش بزرگ دریافت شد: طلا، آهن و سنگ؛ قلعه برای سطح بعدی آماده می‌شود."
            }
        }
        autoRecruitTimer += dt
        if(autoRecruitTimer >= 24f && people3d.count { it.kind == "guard" } < 36) {
            autoRecruitTimer = 0f
            val gx = Random.nextFloat()*4f-2f
            addPerson("guard",gx,18.5f)
            army++
            status = "سربازخانه خودکار یک نگهبان تازه به صف دفاع بیرونی فرستاد."
        }
        ironMineTimer=(ironMineTimer-dt).coerceAtLeast(0f)
        heroSkillTimer=(heroSkillTimer-dt).coerceAtLeast(0f)
        heroAttackTimer=(heroAttackTimer-dt).coerceAtLeast(0f)
        updateHeroRoaming(dt)
        if(!roamingMode && heroAutoCombat && enemies.isNotEmpty()) {
            val target=enemies.minByOrNull { (it.x-heroX)*(it.x-heroX)+(it.z-heroZ)*(it.z-heroZ) }
            if(target!=null) {
                val dx=target.x-heroX; val dz=target.z-heroZ
                val dist=kotlin.math.sqrt(dx*dx+dz*dz).coerceAtLeast(.001f)
                if(dist>1.5f) { heroX+=dx/dist*dt*4.2f; heroZ+=dz/dist*dt*4.2f }
                else if(heroAttackTimer<=0f) { target.hp-=2; heroAttackTimer=1.1f; status="قهرمان به دشمن ضربه زد!" }
            }
        }
        if(time-lastTick>12f) {
            lastTick=time;day++
            dragonAgeDays = (dragonAgeDays + 1).coerceAtMost(3650)
            dragonHunger = (dragonHunger + 2).coerceAtMost(100)
            val workers=people3d.count{it.kind=="worker"}
            val scouts=people3d.count{it.kind=="scout"}
            food=(food+workers/2+scouts-maxOf(1,people3d.size/8)).coerceIn(0,9999)
            // Spring + cistern produce water automatically every game day, independent of scout count.
            val waterProduced = 12 + land + workers/4 + research/2
            water=(water+waterProduced+scouts/2-maxOf(1,people3d.size/10)).coerceIn(0,9999)
            if(water < 25) status="آب‌انبار خودکار در حال پرشدن است؛ چشمهٔ قلمرو آب تازه فراهم می‌کند."
            wood+=(workers/3)*(1+research/3);stone+=(workers/5)*(1+research/3);gold+=scouts/3
            iron=(iron+maxOf(2, land + workers/18 + research)).coerceAtMost(9999)
            if(day%4==0) {
                season=when(season) {"بهار"->"تابستان";"تابستان"->"پاییز";"پاییز"->"زمستان";else->"بهار"}
                status="فصل تازه: "+season+". منابع و نیازهای مردم را بررسی کن."
                // Weather is a real state transition, not only a random event description.
                val oldWeather = weather
                weather = when (Random.nextInt(100)) {
                    in 0..27 -> "آرام"
                    in 28..49 -> "بارانی"
                    in 50..66 -> "مه‌آلود"
                    else -> "طوفانی"
                }
                if (season == "زمستان" && weather == "بارانی") weather = "آرام"
                if (oldWeather != weather) status = "آب‌وهوا تغییر کرد: $oldWeather ← $weather؛ تولید و رفت‌وآمد تحت تأثیر قرار می‌گیرد."
            }
            // Seasonal production, upkeep, morale and weather now have measurable consequences.
            when (season) {
                "زمستان" -> {
                    food = (food - maxOf(1, workers / 3)).coerceAtLeast(0)
                    wood = (wood - maxOf(0, people3d.size / 35)).coerceAtLeast(0)
                    happiness = (happiness - if (weather == "طوفانی") 3 else 2).coerceAtLeast(0)
                }
                "تابستان" -> {
                    food = (food + workers / 3).coerceAtMost(9999)
                    water = (water - maxOf(1, people3d.size / 30)).coerceAtLeast(0)
                    if (weather == "بارانی") water = (water + 3).coerceAtMost(9999)
                }
                "بهار" -> {
                    food = (food + workers / 4).coerceAtMost(9999)
                    if (weather == "بارانی") { food = (food + workers / 5).coerceAtMost(9999); water = (water + 4).coerceAtMost(9999) }
                    happiness = (happiness + 1).coerceAtMost(100)
                }
                else -> {
                    food = (food + workers / 5).coerceAtMost(9999)
                    happiness = (happiness + if (weather == "آرام") 1 else 0).coerceAtMost(100)
                }
            }
            when (weather) {
                "طوفانی" -> { wood = (wood - 1).coerceAtLeast(0); castleHp = (castleHp - if (day % 2 == 0) 1 else 0).coerceAtLeast(0) }
                "بارانی" -> water = (water + 2).coerceAtMost(9999)
                "مه‌آلود" -> if (day % 2 == 0) research = (research + 1).coerceAtMost(999)
            }
            if(food<0)food=0;if(water<0)water=0
            if(day%3==0 && food>20 && water>20 && people3d.size<180) {
                addPerson("worker",Random.nextFloat()*10f-5f,Random.nextFloat()*10f-5f)
                food-=5;water-=4;status="خانواده‌ای تازه در قلمرو متولد شد."
            }
            // A scarcity-driven local market: prices react to the realm's actual stock.
            if (day % 5 == 0) {
                val foodPrice = when { food < 20 -> 5; food < 60 -> 3; food > 180 -> 1; else -> 2 }
                val woodPrice = when { wood < 20 -> 4; wood < 60 -> 3; wood > 180 -> 1; else -> 2 }
                if (food > 35 && wood > 20) {
                    val foodSold = minOf(8 + land, (food - 20).coerceAtLeast(0))
                    val woodSold = minOf(5 + land / 2, (wood - 12).coerceAtLeast(0))
                    food = (food - foodSold).coerceAtLeast(0)
                    wood = (wood - woodSold).coerceAtLeast(0)
                    gold = (gold + foodSold * foodPrice / 2 + woodSold * woodPrice / 2).coerceAtMost(9999)
                    status = "بازار پویا معامله کرد: $foodSold غذا و $woodSold چوب فروخته شد؛ قیمت‌ها با کمبود منابع تنظیم شدند."
                } else if (gold >= 5 && (food < 25 || wood < 18)) {
                    val boughtFood = if (food < 25) minOf(12, gold / 2) else 0
                    val boughtWood = if (wood < 18) minOf(6, (gold - boughtFood * 2).coerceAtLeast(0) / 3) else 0
                    food = (food + boughtFood).coerceAtMost(9999)
                    wood = (wood + boughtWood).coerceAtMost(9999)
                    gold = (gold - boughtFood * 2 - boughtWood * 3).coerceAtLeast(0)
                    status = "بازار کمبود انبار را جبران کرد: $boughtFood غذا و $boughtWood چوب خریداری شد."
                }
                worldAwayProgress++
                realmReputation++
                if(worldAwayProgress%3==0) gold=(gold+5).coerceAtMost(9999)
            }
            // Upkeep and specialist progression make population/economy choices consequential.
            if (day % 2 == 0) {
                val guards = people3d.count { it.kind == "guard" }
                val scoutsNow = people3d.count { it.kind == "scout" }
                val upkeep = (guards / 12 + scoutsNow / 15).coerceAtMost(12)
                gold = (gold - upkeep).coerceAtLeast(0)
                if (guards > 0 && food > 0) food = (food - maxOf(1, guards / 18)).coerceAtLeast(0)
                if (gold < 8 && guards > 12) {
                    happiness = (happiness - 1).coerceAtLeast(0)
                    status = "هزینهٔ نگهداری سپاه خزانه را تحت فشار گذاشت؛ تجارت یا کاهش هزینه لازم است."
                }
                if (scoutsNow >= 3 && day % 4 == 0) research = (research + 1).coerceAtMost(999)
            }
            if(day%7==0 && people3d.size>=25 && happiness>=55) heirReady=true

            // Social unrest is a real production penalty and can end when living conditions recover.
            if (strikeCooldownDays > 0) strikeCooldownDays--
            val workersNow = people3d.count { it.kind == "worker" }
            if (strikeCooldownDays == 0 && workersNow >= 6 && (food < 18 || water < 15 || happiness < 28)) {
                strikeCooldownDays = 3
                val lostWork = maxOf(1, workersNow / 8)
                wood = (wood - lostWork).coerceAtLeast(0)
                stone = (stone - lostWork / 2).coerceAtLeast(0)
                happiness = (happiness - 2).coerceAtLeast(0)
                status = "اعتصاب کارگران: کمبود غذا، آب یا رضایت، تولید را برای چند روز مختل کرد."
                recordRealmHistory("اعتصاب کارگران به‌دلیل شرایط نامناسب زندگی")
            } else if (strikeCooldownDays == 0 && happiness >= 65 && food >= 30 && water >= 25 && day % 6 == 0) {
                wood = (wood + maxOf(1, workersNow / 6)).coerceAtMost(9999)
                stone = (stone + maxOf(1, workersNow / 10)).coerceAtMost(9999)
            }

            // Neighboring realms change pressure based on military strength and diplomacy.
            if (day % 5 == 0) {
                rivalBorderPressure = (rivalBorderPressure + if (army < 10 || castleHp < 35) 2 else -1).coerceIn(0, 20)
                if (rivalBorderPressure >= 8) {
                    if (allies > 0 && gold >= 4) {
                        gold = (gold - 4).coerceAtLeast(0)
                        rivalBorderPressure = (rivalBorderPressure - 4).coerceAtLeast(0)
                        status = "شورای دیپلماسی با پرداخت هزینه، تنش مرزی را کاهش داد."
                        recordRealmHistory("توافق دیپلماتیک و کاهش تنش مرزی")
                    } else {
                        val damage = if (castleHp < 50) 3 else 1
                        castleHp = (castleHp - damage).coerceAtLeast(0)
                        happiness = (happiness - 1).coerceAtLeast(0)
                        status = "تنش مرزی بالا رفت؛ همسایگان به مرزهای ضعیف فشار آوردند."
                        recordRealmHistory("افزایش تنش مرزی با قلمروهای همسایه")
                    }
                }
            }

            // Refugees migrate into a prosperous realm; people consume resources and join the workforce.
            if (day % 9 == 0 && people3d.size < 180 && food >= 35 && water >= 30 && happiness >= 45) {
                val arrivals = if (allies > 2) 2 else 1
                repeat(minOf(arrivals, 180 - people3d.size)) {
                    addPerson("worker", Random.nextFloat() * 18f - 9f, Random.nextFloat() * 18f - 9f)
                }
                food = (food - arrivals * 3).coerceAtLeast(0)
                water = (water - arrivals * 2).coerceAtLeast(0)
                migrationCount += arrivals
                status = "$arrivals پناهنده به قلمرو مهاجرت کردند و به نیروی کار پیوستند."
                recordRealmHistory("مهاجرت $arrivals نفر به قلمرو؛ جمع مهاجران $migrationCount")
            }

            // Autonomous policy director reacts to real shortages and threats each game week.
            if(day%7==0) {
                policyFocus = when {
                    food < 45 || water < 45 -> 3
                    castleHp < 65 || villageWallHp < 55 -> 1
                    gold < 35 || research < land -> 2
                    else -> 0
                }
                when(policyFocus) {
                    0 -> { wood=(wood+5).coerceAtMost(9999); food=(food+4).coerceAtMost(9999) }
                    1 -> { castleHp=(castleHp+4).coerceAtMost(100); villageWalls.filter { it.hp in 1..99 }.take(4).forEach { it.hp=(it.hp+12).coerceAtMost(100); it.instance.transform.setToTranslation(it.x,.85f,it.z) } }
                    2 -> { if(gold>=5) { gold-=5; research++ } }
                    else -> { food=(food+8).coerceAtMost(9999); water=(water+8).coerceAtMost(9999); happiness=(happiness+2).coerceAtMost(100) }
                }
            }
            // Scouts explore automatically; after several expeditions they return with a relic and rewards.
            if(day%9==0 && people3d.any { it.kind=="scout" }) {
                questProgress++
                if(questProgress>=3) {
                    questProgress=0; completedQuests++; artifactCount++
                    gold=(gold+14).coerceAtMost(9999); realmReputation+=3
                    status="گروه اکتشاف به‌طور خودکار یک یادگار پیدا کرد؛ مأموریت و شهرت افزایش یافت."
                }
            }
            if(day%4==0) {
                achievementCount++
                if(achievementCount%3==0) { gold+=8; happiness=(happiness+4).coerceAtMost(100); status="دستاورد قلمرو باز شد؛ پاداش طلا و شادی دریافت شد." }
            }
            if(Random.nextFloat()<.28f) {
                castleHp=(castleHp-4).coerceAtLeast(0)
                status="مهاجمان به قلعه نزدیک شدند؛ نگهبانان دفاع می‌کنند."
                if(army>people3d.count{it.kind=="guard"}) { castleHp=(castleHp+3).coerceAtMost(100);status="نگهبانان یورش دشمن را دفع کردند." }
            }
        }
        realmResidents.forEach { r ->
            r.timer += dt
            if(r.timer > 2.2f || (r.tx-r.x)*(r.tx-r.x)+(r.tz-r.z)*(r.tz-r.z) < .7f) {
                r.timer = 0f
                r.tx = r.homeX + Random.nextFloat()*9f-4.5f
                r.tz = r.homeZ + Random.nextFloat()*9f-4.5f
            }
            val dx=r.tx-r.x; val dz=r.tz-r.z
            val d=kotlin.math.sqrt(dx*dx+dz*dz).coerceAtLeast(.001f)
            r.x += dx/d*dt*1.25f; r.z += dz/d*dt*1.25f
        }
        realmTravellers.forEach { t ->
            t.progress += dt*.035f*t.direction
            if(t.progress >= 1f) { t.progress=1f; t.direction=-1f; status="کاروان به قلعه همسایه ${t.realm+1} رسید." }
            if(t.progress <= 0f) { t.progress=0f; t.direction=1f }
        }
        // Cavalry forms up beyond the gate, charges nearby attackers, then regroups outside.
        cavalry.forEachIndexed { index, unit ->
            unit.cooldown = (unit.cooldown - dt).coerceAtLeast(0f)
            val target = enemies.minByOrNull { (it.x-unit.x)*(it.x-unit.x) + (it.z-unit.z)*(it.z-unit.z) }
            if(target != null) {
                val dx = target.x-unit.x; val dz = target.z-unit.z
                val dist = kotlin.math.sqrt(dx*dx+dz*dz).coerceAtLeast(.001f)
                if(dist < 2.8f) {
                    if(unit.cooldown <= 0f) { target.hp -= 3; unit.cooldown = 1.1f }
                } else { unit.x += dx/dist*dt*5.2f; unit.z += dz/dist*dt*5.2f }
            } else {
                val homeX=(index-2.5f)*2.05f; val homeZ=22f
                val dx=homeX-unit.x; val dz=homeZ-unit.z
                val dist=kotlin.math.sqrt(dx*dx+dz*dz).coerceAtLeast(.001f)
                if(dist>.35f) { unit.x+=dx/dist*dt*3.5f; unit.z+=dz/dist*dt*3.5f }
            }
            unit.x=unit.x.coerceIn(-82f,82f); unit.z=unit.z.coerceIn(-82f,82f)
            unit.horse.transform.setToTranslation(unit.x,.85f,unit.z)
            unit.neck.transform.setToTranslation(unit.x+.55f,1.1f,unit.z-.05f)
            unit.head.transform.setToTranslation(unit.x+.78f,1.32f,unit.z-.05f)
            unit.rider.transform.setToTranslation(unit.x,1.58f,unit.z)
            unit.riderHead.transform.setToTranslation(unit.x,2.08f,unit.z-.03f)
        }
        // Fully autonomous population: citizens travel across the whole world, not only the castle perimeter.
        // The world is a 180 x 180 field; the central walls are crossed only through one of four gates.
        people3d.forEachIndexed { index, p ->
            p.phase += dt*3f
            p.thoughtTimer += dt
            p.hunger = (p.hunger + dt * (if (p.kind == "guard") .035f else .055f)).coerceAtMost(100f)
            if (food > 0 && p.hunger > 62f && Random.nextFloat() < dt * .12f) {
                food = (food - 1).coerceAtLeast(0); p.hunger = (p.hunger - 38f).coerceAtLeast(0f)
                p.goal = "غذا خوردن"; p.lastMemory = "غذا را از انبار دریافت کرد"
            }
            val arrived = (p.tx-p.x)*(p.tx-p.x)+(p.tz-p.z)*(p.tz-p.z) < 1.4f
            if(arrived || p.thoughtTimer > 8f) {
                p.thoughtTimer = 0f
                val targetPair = when (p.kind) {
                    "worker" -> {
                        if (food < 28) { p.goal = "کشاورزی و جمع‌آوری غذا"; p.lastMemory = "ذخیرهٔ غذا کم است"; (-18f + Random.nextFloat()*7f) to (18f + Random.nextFloat()*7f) }
                        else if (wood < 35) { p.goal = "جمع‌آوری چوب"; p.lastMemory = "کارگاه به چوب نیاز دارد"; (if (Random.nextBoolean()) -1f else 1f) * (28f + Random.nextFloat()*20f) to (Random.nextFloat()*70f-35f) }
                        else if (stone < 25) { p.goal = "جمع‌آوری سنگ"; p.lastMemory = "ساخت‌وساز به سنگ نیاز دارد"; (if (Random.nextBoolean()) -1f else 1f) * (25f + Random.nextFloat()*25f) to (Random.nextFloat()*70f-35f) }
                        else { p.goal = "کار روزانه و نگهداری"; (Random.nextFloat()*44f-22f) to (Random.nextFloat()*44f-22f) }
                    }
                    "scout" -> { p.goal = "شناسایی مرزها"; p.lastMemory = "مسیرهای تازه را بررسی می‌کند"; (Random.nextFloat()*150f-75f) to (Random.nextFloat()*150f-75f) }
                    "guard" -> {
                        val enemy = enemies.minByOrNull { (it.x-p.x)*(it.x-p.x)+(it.z-p.z)*(it.z-p.z) }
                        if (enemy != null) { p.goal = "رهگیری مهاجم"; p.lastMemory = "تهدید دشمن را به خاطر سپرده"; enemy.x to enemy.z }
                        else { p.goal = "گشت‌زنی و حفاظت"; (Random.nextFloat()*34f-17f) to (if (Random.nextBoolean()) -16f else 16f) }
                    }
                    else -> { p.goal = "گشت روزانه"; (Random.nextFloat()*100f-50f) to (Random.nextFloat()*100f-50f) }
                }
                val targetX = targetPair.first
                val targetZ = targetPair.second
                val currentlyInside = kotlin.math.abs(p.x)<17f && kotlin.math.abs(p.z)<14f
                val targetInside = kotlin.math.abs(targetX)<17f && kotlin.math.abs(targetZ)<14f
                p.gateTransit = currentlyInside != targetInside
                if(p.gateTransit) {
                    // Choose the gate on the side of the destination (leaving) or current position (entering).
                    val referenceX = if(currentlyInside) targetX else p.x
                    val referenceZ = if(currentlyInside) targetZ else p.z
                    val gateSide = if(kotlin.math.abs(referenceX) > kotlin.math.abs(referenceZ)) {
                        if(referenceX < 0f) 2 else 3
                    } else {
                        if(referenceZ < 0f) 0 else 1
                    }
                    p.destinationX=targetX; p.destinationZ=targetZ
                    when(gateSide) {
                        0 -> { p.tx=Random.nextFloat()*2.7f-1.35f; p.tz=-14.1f }
                        1 -> { p.tx=Random.nextFloat()*3.6f-1.8f; p.tz=14.1f }
                        2 -> { p.tx=-17.1f; p.tz=Random.nextFloat()*3.6f-1.8f }
                        else -> { p.tx=17.1f; p.tz=Random.nextFloat()*3.6f-1.8f }
                    }
                } else {
                    p.destinationX=targetX; p.destinationZ=targetZ
                    p.tx=targetX; p.tz=targetZ
                }
            }
            if(p.gateTransit && (p.tx-p.x)*(p.tx-p.x)+(p.tz-p.z)*(p.tz-p.z)<1.2f) {
                p.tx=p.destinationX; p.tz=p.destinationZ; p.gateTransit=false
            }
            val speed=when(p.kind) { "scout"->3.15f; "guard"->2.65f; else->2.45f }
            val stepX=(p.tx-p.x).coerceIn(-speed*dt,speed*dt)
            val stepZ=(p.tz-p.z).coerceIn(-speed*dt,speed*dt)
            var nextX=p.x+stepX; var nextZ=p.z+stepZ
            // Collision is only applied at the wall perimeter. Gate openings remain clear.
            val crossingEastWest = (p.x < 18f && nextX >= 18f) || (p.x > -18f && nextX <= -18f)
            val crossingNorthSouth = (p.z < 15f && nextZ >= 15f) || (p.z > -15f && nextZ <= -15f)
            // Side walls occupy only the castle's central span; do not block movement once outside that span.
            if(crossingEastWest && kotlin.math.abs(p.z)>1.7f && kotlin.math.abs(p.z)<15f) nextX=p.x
            if(crossingNorthSouth && kotlin.math.abs(p.x)>1.7f && kotlin.math.abs(p.x)<18f) nextZ=p.z
            p.x=nextX.coerceIn(-86f,86f); p.z=nextZ.coerceIn(-86f,86f)
            if(arrived && (kotlin.math.abs(p.x)>15f || kotlin.math.abs(p.z)>15f)) {
                when(p.kind) {
                    "scout" -> { gold=(gold+1).coerceAtMost(9999); research=(research+1).coerceAtMost(9999); if(Random.nextFloat()<.3f) food=(food+1).coerceAtMost(9999) }
                    "worker" -> when(p.goal) {
                        "کشاورزی و جمع‌آوری غذا" -> food=(food+2).coerceAtMost(9999)
                        "جمع‌آوری چوب" -> wood=(wood+2).coerceAtMost(9999)
                        "جمع‌آوری سنگ" -> stone=(stone+2).coerceAtMost(9999)
                        else -> { if(food<100) food=(food+1).coerceAtMost(9999); if(wood<100) wood=(wood+1).coerceAtMost(9999) }
                    }
                }
            }
        }
        // Autonomous kingdom director: expand, upgrade, research and trade without manual buttons.
        autoTowerTimer += dt
        if (autoTowerTimer >= 34f) {
            autoTowerTimer = 0f
            val spots = listOf(-15f to -12f, 15f to -12f, -15f to 12f, 15f to 12f, -22f to 0f, 22f to 0f, -18f to -18f, 18f to 18f, 0f to -21f, 0f to 21f)
            val spot = spots.firstOrNull { (x,z) -> defenseTowers.none { kotlin.math.abs(it.x-x)<2f && kotlin.math.abs(it.z-z)<2f } }
            if (spot != null && defenseTowers.size < 10 && wood >= 16 && stone >= 18 && iron >= 8) {
                wood -= 16; stone -= 18; iron -= 8
                val type = when (defenseTowers.size % 3) { 0 -> "کماندار"; 1 -> "جادویی"; else -> "توپخانه" }
                val tower = DefenseTower3D(spot.first, spot.second, towerUpgradeLevel, type)
                defenseTowers.add(tower); buildTowerVisual(tower)
                status = "فرماندهی خودکار یک برج $type در جایگاه دفاعی ساخت."
            } else if (towerUpgradeLevel < 5 && gold >= 18 && iron >= 10 && stone >= 10) {
                gold -= 18; iron -= 10; stone -= 10
                towerUpgradeLevel++
                defenseTowers.forEach { it.level = towerUpgradeLevel; buildTowerVisual(it) }
                status = "مهندسان خودکار تمام برج‌ها را به سطح $towerUpgradeLevel ارتقا دادند."
            }
        }
        autoResearchTimer += dt
        if (autoResearchTimer >= 42f) {
            autoResearchTimer = 0f
            if (research < 50 && gold >= 10 && iron >= 5) {
                gold -= 10; iron -= 5; research++
                val nextAge = when {
                    research >= 50 -> 5
                    research >= 35 -> 4
                    research >= 22 -> 3
                    research >= 12 -> 2
                    research >= 5 -> 1
                    else -> 0
                }
                if (nextAge > civilizationAge) {
                    civilizationAge = nextAge
                    army = (army + nextAge * 2).coerceAtMost(999)
                    realmReputation += 3
                    applyCivilizationVisuals()
                    save()
                    status = "پیشرفت بزرگ تمدن: عصر ${civilizationAgeName()} آغاز شد؛ فناوری جنگ و حمل‌ونقل ارتقا یافت."
                }
            }
        }
        autoTradeTimer += dt
        if (autoTradeTimer >= 30f) {
            autoTradeTimer = 0f
            if (wood >= 100) { wood -= 20; gold += 8; status = "کاروان خودکار ۲۰ چوب را با ۸ طلا مبادله کرد." }
            else if (food >= 110 && stone < 120) { food -= 20; stone += 8; status = "کاروان خودکار آذوقه را با سنگ مبادله کرد." }
            else if (iron >= 90 && gold < 100) { iron -= 12; gold += 7; status = "کاروان آهن بازرگانی به قلعه همسایه رسید و طلا آورد." }
        }
        autoAllianceTimer += dt
        if (autoAllianceTimer >= 75f) {
            autoAllianceTimer = 0f
            if (allies < 8 && gold >= 24 && food >= 20) {
                gold -= 24; food -= 20; allies++
                status = "دیپلماسی خودکار با یکی از قلمروهای همسایه پیمان بست؛ متحدان $allies/4."
            }
        }
        // Defense towers automatically fire bolts at enemies within range.
        towerFireTimer += dt
        if(towerFireTimer >= 1.1f && enemies.isNotEmpty()) {
            towerFireTimer = 0f
            defenseTowers.forEach { tower ->
                val tx=tower.x; val tz=tower.z
                val target = enemies.minByOrNull { (it.x-tx)*(it.x-tx)+(it.z-tz)*(it.z-tz) }
                val range=when(tower.type) { "کماندار" -> 20f+tower.level*2f; "جادویی" -> 15f+tower.level*2f; else -> 12f+tower.level*1.5f }
                if(target != null && (target.x-tx)*(target.x-tx)+(target.z-tz)*(target.z-tz) < range*range) {
                    val damage=when(tower.type) { "کماندار" -> 1+tower.level; "جادویی" -> 3+tower.level*2; else -> 6+tower.level*3 }
                    bolts.add(Bolt3D(tx,tz,target,ModelInstance(boltModel),damage))
                }
            }
        }
        // Wall archers fire at nearby enemies independently of the mobile guard squad.
        if(enemies.isNotEmpty() && Random.nextFloat() < dt*1.5f) {
            val target = enemies.minByOrNull { it.x*it.x + it.z*it.z }
            if(target != null && target.x*target.x + target.z*target.z < 625f) {
                bolts.add(Bolt3D(if(target.x < 0f) -12f else 12f, if(target.z < 0f) -15f else 15f, target, ModelInstance(boltModel), 1))
            }
        }
        // Guards sortie from the camp and damage nearby attackers.
        guardFireTimer += dt
        if(guardFireTimer >= 1.4f && enemies.isNotEmpty()) {
            guardFireTimer = 0f
            val guards = people3d.filter { it.kind == "guard" }
            guards.forEach { g ->
                val target = enemies.minByOrNull { (it.x-g.x)*(it.x-g.x)+(it.z-g.z)*(it.z-g.z) }
                if(target != null && (target.x-g.x)*(target.x-g.x)+(target.z-g.z)*(target.z-g.z) < 100f) {
                    target.hp -= 1
                    g.tx = target.x
                    g.tz = target.z
                }
            }
        }
        // Black magic periodically blasts a group of enemies near the tower crystal.
        blackMagicTimer += dt
        magicFlash = (magicFlash-dt).coerceAtLeast(0f)
        if(blackMagicTimer >= 12f && enemies.isNotEmpty()) {
            blackMagicTimer = 0f
            var hit = 0
            enemies.forEach { e ->
                if(e.x*e.x+e.z*e.z < 196f) { e.hp -= 5; hit++ }
            }
            magicFlash = .8f
            status = "جادوی سیاه از کریستال آزاد شد؛ $hit دشمن آسیب دیدند!"
        }
        val boltIter = bolts.iterator()
        while(boltIter.hasNext()) {
            val b = boltIter.next()
            if(!enemies.contains(b.target)) { boltIter.remove(); continue }
            val dx=b.target.x-b.x; val dz=b.target.z-b.z
            val dist=kotlin.math.sqrt(dx*dx+dz*dz).coerceAtLeast(.001f)
            if(dist < .8f) {
                b.target.hp -= b.damage
                boltIter.remove()
            } else {
                b.x += dx/dist*dt*14f
                b.z += dz/dist*dt*14f
            }
        }
        // Automatic workers rebuild damaged walls after a raid when materials are available.
        wallRepairTimer += dt
        // Workers repair individual wall segments; each segment visibly grows back.
        villageWalls.forEach { wall ->
            if(wall.hp < 100 && wood >= 2 && stone >= 1) {
                wall.repair += dt
                if(wall.repair >= 2.2f) {
                    wood -= 2; stone -= 1
                    wall.hp = (wall.hp + 25).coerceAtMost(100)
                    wall.repair = 0f
                    wall.instance.transform.setToTranslation(wall.x, if(wall.hp > 0) .85f else .25f, wall.z)
                    wall.instance.transform.scale(1f, if(wall.hp > 0) (0.45f + wall.hp/180f) else .12f, 1f)
                    status = if(wall.hp == 100) "کارگران بخش آسیب‌دیدهٔ دیوار را دوباره ساختند." else "کارگران در حال تعمیر دیوار شکسته هستند."
                }
            }
        }
        villageWallHp = if(villageWalls.isEmpty()) 100 else villageWalls.sumOf { it.hp } / villageWalls.size
        if(castleHp < 100 && wood >= 2 && stone >= 1 && wallRepairTimer >= 2.5f) {
            wood -= 2
            stone -= 1
            castleHp = (castleHp + 2).coerceAtMost(100)
            wallRepairTimer = 0f
            if(castleHp == 100) status = "کارگران دیوارهای آسیب‌دیده را خودکار تعمیر کردند."
        }
        // Villagers autonomously add homes, farms, workshops and kitchens as the population grows.
        autoStructureTimer += dt
        if(autoStructureTimer >= 38f) {
            autoStructureTimer = 0f
            val workersForBuild = people3d.count { it.kind == "worker" }
            if(workersForBuild >= 3 && wood >= 18 && stone >= 10) {
                wood -= 18; stone -= 10
                when {
                    people3d.size >= 24 && food < 120 -> { addStructure(farmModel,Random.nextFloat()*22f-11f,.12f,Random.nextFloat()*22f-11f); status="روستاییان زمین کشاورزی تازه‌ای ساختند." }
                    people3d.size >= 18 && gold < 100 -> { addStructure(workshopModel,Random.nextFloat()*22f-11f,.9f,Random.nextFloat()*22f-11f); status="کارگاه تازه‌ای برای ساخت ابزار و سلاح ساخته شد." }
                    people3d.size >= 12 -> { addStructure(kitchenModel,Random.nextFloat()*22f-11f,.85f,Random.nextFloat()*22f-11f); status="آشپزخانهٔ عمومی تازه‌ای ساخته شد." }
                    else -> { addStructure(houseModel,Random.nextFloat()*22f-11f,1.05f,Random.nextFloat()*22f-11f); status="خانهٔ تازه‌ای برای خانواده‌ها ساخته شد." }
                }
            }
        }
        // Auto-replace lost defenders with trained workers and craft basic weapons.
        autoGuardTimer += dt
        val currentGuards = people3d.count { it.kind == "guard" }
        if(autoGuardTimer >= 30f && currentGuards < (army.coerceAtMost(24))) {
            autoGuardTimer = 0f
            val worker = people3d.firstOrNull { it.kind == "worker" }
            if(worker != null && wood >= 3 && iron >= 1) {
                wood -= 3; iron -= 1
                worker.kind = "guard"
                status = "کارگاه خودکار سلاح ساخت و یک مدافع تازه جایگزین شد."
            }
        }
        // Workers automatically expand the settlement when enough materials have been collected.
        autoBuildTimer += dt
        if(autoBuildTimer >= 45f) {
            autoBuildTimer = 0f
            val workersForBuild = people3d.count { it.kind == "worker" }
            if(workersForBuild >= 3 && wood >= 40 && stone >= 25 && land < 40) {
                wood -= 40
                stone -= 25
                land++
                rebuildCastle()
                status = "کارگران به‌طور خودکار دیوارها و بخش تازه‌ای از قلعه را ساختند."
            }
        }
        // Villagers automatically gather supplies; scouts improve gold and water production.
        resourceTimer += dt
        if(resourceTimer >= 6f) {
            resourceTimer = 0f
            val workersNow = people3d.count { it.kind == "worker" }
            val scoutsNow = people3d.count { it.kind == "scout" }
            val forestMultiplier = when {
                advancedSystems.forestHealth >= 75 -> 1.0f
                advancedSystems.forestHealth >= 50 -> .65f
                advancedSystems.forestHealth >= 30 -> .35f
                else -> .1f
            }
            wood = (wood + (workersNow.coerceAtMost(30) / 3 * forestMultiplier).toInt()).coerceAtMost(9999)
            stone = (stone + workersNow.coerceAtMost(30) / 5).coerceAtMost(9999)
            food = (food + workersNow.coerceAtMost(30) / 4).coerceAtMost(9999)
            water = (water + scoutsNow.coerceAtMost(20) / 3).coerceAtMost(9999)
            gold = (gold + scoutsNow.coerceAtMost(20) / 5 + if (land >= 3) 1 else 0).coerceAtMost(9999)
            // Mines are real production systems, not decorative zero-stock props: iron, stone and gold replenish automatically.
            iron = (iron + (workersNow / 6).coerceAtMost(5) + if (land >= 2) 1 else 0).coerceAtMost(9999)
            stone = (stone + (workersNow / 4).coerceAtMost(6)).coerceAtMost(9999)
        }
        // During an attack, some able villagers automatically join the guard force.
        autoRecruitTimer += dt
        if(enemies.isNotEmpty() && autoRecruitTimer >= 10f) {
            autoRecruitTimer = 0f
            val guardsNow = people3d.count { it.kind == "guard" }
            val workersNow = people3d.count { it.kind == "worker" }
            if(workersNow > 3 && guardsNow < (people3d.size / 3).coerceAtLeast(3)) {
                val recruit = people3d.firstOrNull { it.kind == "worker" }
                if(recruit != null) {
                    recruit.kind = "guard"
                    status = "یک روستایی خودکار به نگهبانان پیوست تا از برج دفاع کند."
                }
            }
        }
        val enemyIter=enemies.iterator()
        while(enemyIter.hasNext()) {
            val e=enemyIter.next()
            val dx=-e.x; val dz=-e.z
            val dist=kotlin.math.sqrt(dx*dx+dz*dz).coerceAtLeast(.001f)
            val nearbyGuard = people3d.firstOrNull { it.kind == "guard" && (it.x-e.x)*(it.x-e.x)+(it.z-e.z)*(it.z-e.z) < 1.5f }
            if(nearbyGuard != null && Random.nextFloat() < dt*1.8f) {
                people3d.remove(nearbyGuard)
                army = (army - 1).coerceAtLeast(0)
                status = "یکی از مدافعان در نبرد سقوط کرد؛ کارگاه برای جایگزینی او سلاح می‌سازد."
                enemyIter.remove()
                continue
            }
            e.attackCooldown=(e.attackCooldown-dt).coerceAtLeast(0f)
            val wall = villageWalls.filter { it.hp > 0 }.minByOrNull { (it.x-e.x)*(it.x-e.x)+(it.z-e.z)*(it.z-e.z) }
            val wallDx = if(wall==null) -e.x else wall.x-e.x
            val wallDz = if(wall==null) -e.z else wall.z-e.z
            val wallDist = kotlin.math.sqrt(wallDx*wallDx+wallDz*wallDz)
            if(wall != null && wallDist < 2.15f) {
                if(e.attackCooldown<=0f) {
                wall.hp=(wall.hp-12).coerceAtLeast(0)
                e.attackCooldown=.85f
                wall.instance.transform.setToTranslation(wall.x,if(wall.hp>0) .85f else .25f,wall.z)
                wall.instance.transform.scale(1f,if(wall.hp>0) (0.45f+wall.hp/180f) else .12f,1f)
                villageWallHp=villageWalls.sumOf { it.hp }/villageWalls.size
                if(wall.hp==0) enemyIter.remove()
                status=if(wall.hp==0) "یک بخش دیوار فرو ریخت؛ کارگران برای بازسازی می‌روند." else "دشمن به دیوار ضربه زد؛ سلامت این بخش ${wall.hp}٪ است."
                }
            } else if(wall != null) {
                e.x += wallDx/wallDist.coerceAtLeast(.001f)*dt*.72f
                e.z += wallDz/wallDist.coerceAtLeast(.001f)*dt*.72f
            } else if(dist<3.2f) {
                castleHp=(castleHp-1).coerceAtLeast(0)
                enemyIter.remove()
                status="دشمن به برج رسید؛ سلامت قلعه $castleHp٪"
            } else {
                e.x += dx/dist*dt*.72f
                e.z += dz/dist*dt*.72f
            }
        }
        enemies.forEach { e -> if(kotlin.math.sqrt(e.x*e.x+e.z*e.z)<9f && Random.nextFloat()<dt*.55f) e.hp-- }
        enemies.removeAll { it.hp<=0 }
        if(enemies.isEmpty() && people3d.any { it.kind == "guard" }) {
            // After the wave, guards return to village work so the economy recovers.
            people3d.filter { it.kind == "guard" }.take(1).forEach { it.kind = "worker" }
        }
        Gdx.gl.glViewport(0,0,Gdx.graphics.width,Gdx.graphics.height)
        val skyDim = (1f-visualDaylight)*.055f
        val skyR:Float; val skyG:Float; val skyB:Float
        when(weather) {
            "بارانی" -> { skyR=.045f; skyG=.065f; skyB=.075f }
            "مه‌آلود" -> { skyR=.095f; skyG=.105f; skyB=.11f }
            "طوفانی" -> { skyR=.025f; skyG=.035f; skyB=.055f }
            else -> { skyR=.035f; skyG=.09f; skyB=.075f }
        }
        Gdx.gl.glClearColor((skyR-skyDim).coerceAtLeast(.005f),(skyG-skyDim).coerceAtLeast(.005f),(skyB-skyDim).coerceAtLeast(.008f),1f)
        Gdx.gl.glClear(GL20.GL_COLOR_BUFFER_BIT or GL20.GL_DEPTH_BUFFER_BIT)
        Gdx.gl.glEnable(GL20.GL_DEPTH_TEST)
        camera.viewportWidth=Gdx.graphics.width.toFloat();camera.viewportHeight=Gdx.graphics.height.toFloat()
        updateCameraFromInput()
        updateWeatherParticles(dt)
        // A restrained wind animation keeps the forest alive without moving trunks or increasing draw calls.
        treeSwayInstances.forEach { tree ->
            tree.instance.transform.setToTranslation(tree.x,tree.y,tree.z)
            tree.instance.transform.rotate(Vector3.Z,MathUtils.sin(time*1.15f+tree.phase)*1.6f)
            tree.instance.transform.scale(tree.scaleX,tree.scaleY,tree.scaleZ)
        }
        batch.begin(camera)
        scene.forEach { batch.render(it,env) }
        enemies.forEach { e ->
            e.model.transform.setToTranslation(e.x,if(e.isBoss) .9f else .55f,e.z)
            e.head.transform.setToTranslation(e.x,if(e.isBoss) 2.0f else 1.12f,e.z)
            if(e.isBoss) { e.model.transform.scale(2.0f,2.0f,2.0f); e.head.transform.scale(1.6f,1.6f,1.6f) }
            batch.render(e.model,env)
            batch.render(e.head,env)
        }
        // A visible player-hero silhouette, scaled larger than ordinary guards.
        heroBody.transform.setToTranslation(heroX,.95f,heroZ)
        heroBody.transform.scale(1.25f,1.3f,1.25f)
        heroHead.transform.setToTranslation(heroX,1.85f,heroZ)
        heroHead.transform.scale(1.15f,1.15f,1.15f)
        heroLegs.transform.setToTranslation(heroX,.28f,heroZ)
        heroLegs.transform.scale(1.25f,1.1f,1.25f)
        batch.render(heroBody,env); batch.render(heroHead,env); batch.render(heroLegs,env)
        bolts.forEach { b ->
            b.model.transform.setToTranslation(b.x,1.4f,b.z)
            batch.render(b.model,env)
        }
        if(magicFlash > 0f) {
            magicInstance.transform.setToTranslation(0f,1.8f,0f)
            val magicScale = 1f+(.8f-magicFlash)*1.5f
            magicInstance.transform.scale(magicScale,magicScale,magicScale)
            batch.render(magicInstance,env)
        }
        // Dragon husbandry: regular feeding builds trust; neglect weakens its attacks.
        dragonCareTimer += dt
        if (dragonCareTimer >= 20f) {
            dragonCareTimer = 0f
            if (food >= 3) {
                food -= 3
                dragonHunger = (dragonHunger - 32).coerceAtLeast(0)
                dragonBond = (dragonBond + 2).coerceAtMost(100)
                if (dragonHunger < 25 && dragonBond % 10 < 2) status = "اژدها تغذیه شد و پیوندش با فرمانروا قوی‌تر شد."
            } else {
                dragonBond = (dragonBond - 2).coerceAtLeast(0)
                if (dragonHunger >= 70) status = "اژدها گرسنه است؛ ذخیرهٔ غذا برای شکار و دفاع کافی نیست."
            }
        }
        // Dragon patrols the whole map, hunts enemies, and fires homing firebolts.
        dragonAttackTimer=(dragonAttackTimer-dt).coerceAtLeast(0f)
        dragonPatrolTimer-=dt
        val dragonTarget=enemies.minByOrNull { (it.x-dragonWorldX)*(it.x-dragonWorldX)+(it.z-dragonWorldZ)*(it.z-dragonWorldZ) }
        var dragonMoveX=dragonPatrolX-dragonWorldX
        var dragonMoveZ=dragonPatrolZ-dragonWorldZ
        val dragonGrowth = 1f + (dragonAgeDays / 220f).coerceIn(0f, .42f)
        var dragonSpeed = (5.6f + dragonBond * .012f) * if (dragonHunger >= 75) .72f else 1f
        if(dragonTarget!=null) {
            val huntX=dragonTarget.x-dragonWorldX
            val huntZ=dragonTarget.z-dragonWorldZ
            val huntDistance2=huntX*huntX+huntZ*huntZ
            if(huntDistance2>100f) { dragonMoveX=huntX; dragonMoveZ=huntZ; dragonSpeed=8.8f }
            else { dragonMoveX=huntX*.18f; dragonMoveZ=huntZ*.18f; dragonSpeed=2.2f }
            if(dragonAttackTimer<=0f && huntDistance2<2304f) {
                val hungerPenalty = if (dragonHunger >= 75) 3 else 0
                val bondBonus = dragonBond / 25
                bolts.add(Bolt3D(dragonWorldX,dragonWorldZ,dragonTarget,ModelInstance(boltModel),(8+land/4+bondBonus-hungerPenalty).coerceAtLeast(2)))
                dragonAttackTimer=.95f
                status="اژدها دشمن را در هر نقطهٔ نقشه شکار کرد و آتش پرتاب کرد!"
            }
        } else if(dragonPatrolTimer<=0f || dragonMoveX*dragonMoveX+dragonMoveZ*dragonMoveZ<8f) {
            val mapReach=(72f+land.coerceAtMost(30)*.55f).coerceAtMost(90f)
            dragonPatrolX=Random.nextFloat()*mapReach*2f-mapReach
            dragonPatrolZ=Random.nextFloat()*mapReach*2f-mapReach
            dragonPatrolTimer=5f+Random.nextFloat()*7f
            dragonMoveX=dragonPatrolX-dragonWorldX
            dragonMoveZ=dragonPatrolZ-dragonWorldZ
        }
        val moveLength=kotlin.math.sqrt((dragonMoveX*dragonMoveX+dragonMoveZ*dragonMoveZ).toDouble()).toFloat()
        if(moveLength>.001f) {
            dragonFacingAngle=MathUtils.atan2(dragonMoveX,dragonMoveZ)*MathUtils.radiansToDegrees
            val step=(dragonSpeed*dt).coerceAtMost(moveLength)
            dragonWorldX=(dragonWorldX+dragonMoveX/moveLength*step).coerceIn(-96f,96f)
            dragonWorldZ=(dragonWorldZ+dragonMoveZ/moveLength*step).coerceIn(-96f,96f)
        }
        val dragonX=dragonWorldX
        val dragonZ=dragonWorldZ
        val dragonY=8.5f+MathUtils.sin(time*1.7f)*.45f
        val dragonFacing=dragonFacingAngle
        dragonBody.transform.setToTranslation(dragonX,dragonY,dragonZ)
        dragonBody.transform.scale(2.15f * dragonGrowth,.72f * dragonGrowth,.82f * dragonGrowth)
        dragonBody.transform.rotate(Vector3.Y,dragonFacing)
        val headX=dragonX+MathUtils.sin(dragonFacing*MathUtils.degreesToRadians)*1.8f
        val headZ=dragonZ+MathUtils.cos(dragonFacing*MathUtils.degreesToRadians)*1.8f
        dragonNeck.transform.setToTranslation(headX-.45f,dragonY-.05f,headZ+.28f)
        dragonNeck.transform.rotate(Vector3.Y,dragonFacing)
        dragonNeck.transform.rotate(Vector3.X,-22f)
        dragonHead.transform.setToTranslation(headX,dragonY+.32f,headZ)
        dragonHead.transform.scale(1.12f * dragonGrowth,.78f * dragonGrowth,1.25f * dragonGrowth)
        dragonHead.transform.rotate(Vector3.Y,dragonFacing)
        dragonSnout.transform.setToTranslation(headX+MathUtils.sin(dragonFacing*MathUtils.degreesToRadians)*.58f,dragonY+.14f,headZ+MathUtils.cos(dragonFacing*MathUtils.degreesToRadians)*.58f)
        dragonSnout.transform.rotate(Vector3.Y,dragonFacing)
        dragonJaw.transform.setToTranslation(headX+MathUtils.sin(dragonFacing*MathUtils.degreesToRadians)*.63f,dragonY-.12f,headZ+MathUtils.cos(dragonFacing*MathUtils.degreesToRadians)*.68f)
        dragonJaw.transform.rotate(Vector3.Y,dragonFacing)
        dragonHornLeft.transform.setToTranslation(headX-.38f,dragonY+.86f,headZ-.16f)
        dragonHornLeft.transform.rotate(Vector3.X,180f)
        dragonHornRight.transform.setToTranslation(headX+.38f,dragonY+.86f,headZ-.16f)
        dragonHornRight.transform.rotate(Vector3.X,180f)
        dragonEyeLeft.transform.setToTranslation(headX-.28f,dragonY+.42f,headZ+.28f)
        dragonEyeRight.transform.setToTranslation(headX+.28f,dragonY+.42f,headZ+.28f)
        dragonWingLeft.transform.setToTranslation(dragonX-1.15f * dragonGrowth,dragonY+.35f * dragonGrowth,dragonZ)
        dragonWingLeft.transform.rotate(Vector3.Z,35f+MathUtils.sin(time*5.5f)*24f)
        dragonWingRight.transform.setToTranslation(dragonX+1.15f * dragonGrowth,dragonY+.35f * dragonGrowth,dragonZ)
        dragonWingRight.transform.rotate(Vector3.Z,-35f-MathUtils.sin(time*5.5f)*24f)
        dragonTail.transform.setToTranslation(dragonX,dragonY-.08f,dragonZ+2.45f)
        dragonTail.transform.rotate(Vector3.X,90f)
        dragonTail.transform.rotate(Vector3.Y,dragonFacing)
        dragonSpine.transform.setToTranslation(dragonX,dragonY+.68f,dragonZ+.15f)
        dragonSpine.transform.rotate(Vector3.X,180f)
        val legSwing=MathUtils.sin(time*5.5f)*13f
        dragonLegFrontLeft.transform.setToTranslation(dragonX-.82f,dragonY-.62f,dragonZ-.48f)
        dragonLegFrontLeft.transform.rotate(Vector3.Z,legSwing)
        dragonLegFrontRight.transform.setToTranslation(dragonX+.82f,dragonY-.62f,dragonZ-.48f)
        dragonLegFrontRight.transform.rotate(Vector3.Z,-legSwing)
        dragonLegBackLeft.transform.setToTranslation(dragonX-.82f,dragonY-.62f,dragonZ+.62f)
        dragonLegBackLeft.transform.rotate(Vector3.Z,-legSwing)
        dragonLegBackRight.transform.setToTranslation(dragonX+.82f,dragonY-.62f,dragonZ+.62f)
        dragonLegBackRight.transform.rotate(Vector3.Z,legSwing)
        batch.render(dragonBody,env); batch.render(dragonNeck,env); batch.render(dragonHead,env)
        batch.render(dragonSnout,env); batch.render(dragonJaw,env)
        batch.render(dragonEyeLeft,env); batch.render(dragonEyeRight,env)
        batch.render(dragonHornLeft,env); batch.render(dragonHornRight,env); batch.render(dragonSpine,env)
        batch.render(dragonWingLeft,env); batch.render(dragonWingRight,env); batch.render(dragonTail,env)
        batch.render(dragonLegFrontLeft,env); batch.render(dragonLegFrontRight,env)
        batch.render(dragonLegBackLeft,env); batch.render(dragonLegBackRight,env)
        // The first egg hatches into the original juvenile dragon.
        dragonEggTimer += dt
        if(dragonEggTimer < 28f) {
            dragonEgg.transform.setToTranslation(18f,1.05f+MathUtils.sin(time*2f)*.04f,-24f)
            batch.render(dragonEgg,env)
        } else {
            dragonBabyTimer += dt
            dragonBabyAttackTimer = (dragonBabyAttackTimer - dt).coerceAtLeast(0f)
            // Juvenile dragon now joins nearby hunts instead of only circling its nest.
            val babyTarget = dragonTarget?.takeIf {
                val dx = it.x - dragonBabyX
                val dz = it.z - dragonBabyZ
                dx * dx + dz * dz < 1600f
            }
            val babyTargetX = babyTarget?.x ?: (18f + MathUtils.cos(time * .28f) * 7f)
            val babyTargetZ = babyTarget?.z ?: (-24f + MathUtils.sin(time * .28f) * 6f)
            val babyDx = babyTargetX - dragonBabyX
            val babyDz = babyTargetZ - dragonBabyZ
            val babyDistance2 = babyDx * babyDx + babyDz * babyDz
            val babySpeed = if (babyTarget != null) 3.5f else 2.2f
            dragonBabyX += babyDx.coerceIn(-babySpeed * dt, babySpeed * dt)
            dragonBabyZ += babyDz.coerceIn(-babySpeed * dt, babySpeed * dt)
            if (babyTarget != null && babyDistance2 < 576f && dragonBabyAttackTimer <= 0f) {
                bolts.add(Bolt3D(dragonBabyX, dragonBabyZ, babyTarget, ModelInstance(boltModel), maxOf(2, land / 8)))
                dragonBabyAttackTimer = 2.8f
            }
            val babyY=2.2f+MathUtils.sin(time*3f)*.22f
            val babyFacing=MathUtils.atan2(babyTargetX-dragonBabyX,babyTargetZ-dragonBabyZ)*MathUtils.radiansToDegrees
            dragonBabyBody.transform.setToTranslation(dragonBabyX,babyY,dragonBabyZ)
            dragonBabyBody.transform.scale(.82f,.42f,.48f)
            dragonBabyBody.transform.rotate(Vector3.Y,babyFacing)
            dragonBabyHead.transform.setToTranslation(dragonBabyX+MathUtils.sin(babyFacing*MathUtils.degreesToRadians)*.72f,babyY+.16f,dragonBabyZ+MathUtils.cos(babyFacing*MathUtils.degreesToRadians)*.72f)
            dragonBabyHead.transform.scale(.62f,.48f,.68f)
            dragonBabyHead.transform.rotate(Vector3.Y,babyFacing)
            dragonBabyWingLeft.transform.setToTranslation(dragonBabyX-.48f,babyY+.18f,dragonBabyZ)
            dragonBabyWingLeft.transform.scale(.42f,.42f,.42f)
            dragonBabyWingLeft.transform.rotate(Vector3.Z,35f+MathUtils.sin(time*7f)*28f)
            dragonBabyWingRight.transform.setToTranslation(dragonBabyX+.48f,babyY+.18f,dragonBabyZ)
            dragonBabyWingRight.transform.scale(.42f,.42f,.42f)
            dragonBabyWingRight.transform.rotate(Vector3.Z,-35f-MathUtils.sin(time*7f)*28f)
            dragonBabyTail.transform.setToTranslation(dragonBabyX,babyY-.08f,dragonBabyZ+.9f)
            dragonBabyTail.transform.scale(.5f,.5f,.5f)
            dragonBabyTail.transform.rotate(Vector3.X,90f)
            dragonBabyTail.transform.rotate(Vector3.Y,babyFacing)
            batch.render(dragonBabyBody,env); batch.render(dragonBabyHead,env)
            batch.render(dragonBabyWingLeft,env); batch.render(dragonBabyWingRight,env); batch.render(dragonBabyTail,env)
        }
        // The lair produces repeatable offspring over time, capped to protect mobile performance.
        if (dragonEggTimer >= 28f) {
            nextDragonEggTimer += dt
            if (nextDragonEggTimer >= 75f && additionalDragonlings.size < 5) {
                additionalDragonlings.add(createDragonling(18f, -24f))
                nextDragonEggTimer = 0f
                status = "تخم تازه در آشیانه باز شد؛ اژدهای جوان دیگری به گله پیوست."
                Gdx.app.getPreferences("demon-save").putInteger("dragonlingCount", additionalDragonlings.size).flush()
            }
        }
        additionalDragonlings.forEachIndexed { index, baby ->
            baby.attackCooldown = (baby.attackCooldown - dt).coerceAtLeast(0f)
            val target = enemies.minByOrNull { e -> (e.x - baby.x) * (e.x - baby.x) + (e.z - baby.z) * (e.z - baby.z) }
                ?.takeIf { e -> (e.x - baby.x) * (e.x - baby.x) + (e.z - baby.z) * (e.z - baby.z) < 2304f }
            val targetX = target?.x ?: (18f + MathUtils.cos(time * .2f + index) * (5f + index))
            val targetZ = target?.z ?: (-24f + MathUtils.sin(time * .2f + index) * (5f + index))
            val dx = targetX - baby.x; val dz = targetZ - baby.z
            val dist = kotlin.math.sqrt(dx * dx + dz * dz).coerceAtLeast(.001f)
            val speed = if (target != null) 3.2f else 1.6f
            baby.x += dx / dist * (speed * dt).coerceAtMost(dist)
            baby.z += dz / dist * (speed * dt).coerceAtMost(dist)
            val y = 2.0f + MathUtils.sin(time * 3f + index) * .18f
            val facing = MathUtils.atan2(dx, dz) * MathUtils.radiansToDegrees
            baby.body.transform.setToTranslation(baby.x, y, baby.z); baby.body.transform.scale(.72f,.38f,.44f); baby.body.transform.rotate(Vector3.Y,facing)
            baby.head.transform.setToTranslation(baby.x + MathUtils.sin(facing * MathUtils.degreesToRadians) * .62f, y + .14f, baby.z + MathUtils.cos(facing * MathUtils.degreesToRadians) * .62f); baby.head.transform.scale(.54f,.42f,.58f); baby.head.transform.rotate(Vector3.Y,facing)
            baby.wingLeft.transform.setToTranslation(baby.x - .42f, y + .14f, baby.z); baby.wingLeft.transform.scale(.36f,.36f,.36f); baby.wingLeft.transform.rotate(Vector3.Z, 35f + MathUtils.sin(time * 7f + index) * 26f)
            baby.wingRight.transform.setToTranslation(baby.x + .42f, y + .14f, baby.z); baby.wingRight.transform.scale(.36f,.36f,.36f); baby.wingRight.transform.rotate(Vector3.Z, -35f - MathUtils.sin(time * 7f + index) * 26f)
            baby.tail.transform.setToTranslation(baby.x, y - .06f, baby.z + .75f); baby.tail.transform.scale(.42f,.42f,.42f); baby.tail.transform.rotate(Vector3.X,90f); baby.tail.transform.rotate(Vector3.Y,facing)
            batch.render(baby.body,env); batch.render(baby.head,env); batch.render(baby.wingLeft,env); batch.render(baby.wingRight,env); batch.render(baby.tail,env)
            if (target != null && baby.attackCooldown <= 0f && dist < 32f) {
                bolts.add(Bolt3D(baby.x, baby.z, target, ModelInstance(boltModel), maxOf(2, land / 10)))
                baby.attackCooldown = 3.2f
            }
        }
        realmResidents.forEach { r ->
            r.body.transform.setToTranslation(r.x,.95f,r.z)
            r.head.transform.setToTranslation(r.x,1.72f,r.z)
            batch.render(r.body,env); batch.render(r.head,env)
        }
        realmTravellers.forEach { t ->
            val pos=rivalCastlePositions[t.realm]
            val x=pos.first*t.progress; val z=pos.second*t.progress
            t.body.transform.setToTranslation(x,.95f,z)
            t.head.transform.setToTranslation(x,1.72f,z)
            batch.render(t.body,env); batch.render(t.head,env)
        }
        people3d.forEach { p ->
            val bob=MathUtils.sin(p.phase)*.045f
            p.shadow.transform.setToTranslation(p.x,.08f,p.z)
            val stride = MathUtils.sin(p.phase * 2.4f) * 18f
            val facing = MathUtils.atan2(p.tx - p.x, p.tz - p.z) * MathUtils.radiansToDegrees
            p.legs.transform.setToTranslation(p.x, .34f+bob,p.z)
            p.legs.transform.rotate(Vector3.Y, facing)
            p.legs.transform.rotate(Vector3.X, stride)
            p.body.transform.setToTranslation(p.x,.98f+bob,p.z)
            p.body.transform.rotate(Vector3.Y, facing)
            p.head.transform.setToTranslation(p.x,1.78f+bob,p.z)
            p.head.transform.rotate(Vector3.Y, facing)
            p.arms.transform.setToTranslation(p.x,.98f+bob,p.z)
            p.arms.transform.rotate(Vector3.Y, facing)
            p.arms.transform.rotate(Vector3.X, -stride * .65f)
            p.morale = (p.morale + (if (p.hunger > 70f) -dt*1.8f else dt*.12f)).coerceIn(0f,100f)
            batch.render(p.shadow,env);batch.render(p.legs,env);batch.render(p.body,env);batch.render(p.arms,env);batch.render(p.head,env)
            p.goalMarker?.let { marker -> marker.transform.setToTranslation(p.x,2.38f+bob,p.z); batch.render(marker,env) }
            if(p.kind=="guard") {
                p.helmet?.let { it.transform.setToTranslation(p.x,2.02f+bob,p.z); it.transform.rotate(Vector3.Y,facing); batch.render(it,env) }
                p.shield?.let { it.transform.setToTranslation(p.x-.43f,1.0f+bob,p.z+.12f); it.transform.rotate(Vector3.Y,facing); batch.render(it,env) }
                p.weapon?.let { it.transform.setToTranslation(p.x+.42f,1.15f+bob,p.z-.08f); it.transform.rotate(Vector3.Z,-18f); it.transform.rotate(Vector3.Y,facing); batch.render(it,env) }
            }
        }
        batch.end()
    }

    private fun triggerRealmEvent() {
        // 56 autonomous world events: the original six plus fifty new outcomes.
        when(Random.nextInt(106)) {
            0 -> { wood=(wood+18+land).coerceAtMost(9999); status="رویداد: کاروان چوب از جنگل رسید؛ ذخیره چوب افزایش یافت." }
            1 -> { food=(food+16).coerceAtMost(9999); happiness=(happiness+3).coerceAtMost(100); status="رویداد: جشن روستا برگزار شد؛ غذا و شادی افزایش یافت." }
            2 -> { enemies.add(Enemy3D(26f,Random.nextFloat()*12f-6f,7+wave,ModelInstance(enemyModel),ModelInstance(enemyHeadModel))); status="رویداد خطرناک: گروهی از مهاجمان دیده شدند!" }
            3 -> { gold=(gold+12).coerceAtMost(9999); status="رویداد: تاجر دوره‌گرد به دروازه رسید و مالیات پرداخت کرد." }
            4 -> { villageWalls.filter { it.hp>0 }.take(3).forEach { it.hp=(it.hp+18).coerceAtMost(100); it.instance.transform.setToTranslation(it.x,.85f,it.z) }; status="رویداد: استادکاران دیوارهای آسیب‌دیده را تعمیر کردند." }
            5 -> { research++; status="رویداد: کتیبه‌ای باستانی کشف شد؛ پژوهش افزایش یافت." }
            6 -> { gold=(gold+20+land).coerceAtMost(9999); realmReputation+=2; status="خبر خوب: پاداش بازرگانی دوردست به خزانه رسید." }
            7 -> { food=(food-12).coerceAtLeast(0); status="خشکسالی کوتاه: ذخیره غذا کم شد؛ کشاورزان تولید را افزایش می‌دهند." }
            8 -> { water=(water+25).coerceAtMost(9999); weather="بارانی"; status="باران بهاری: آب‌انبارها پر شدند." }
            9 -> { food=(food+28).coerceAtMost(9999); happiness=(happiness+2).coerceAtMost(100); status="برداشت پربرکت: انبار غله پر شد." }
            10 -> { wood=(wood-8).coerceAtLeast(0); happiness=(happiness-2).coerceAtLeast(0); season="زمستان"; status="سرمای ناگهانی: سوخت بیشتری برای خانه‌ها مصرف شد." }
            11 -> { gold=(gold+10).coerceAtMost(9999); stone=(stone+8).coerceAtMost(9999); status="گروه اکتشاف از معدن دوردست با منابع برگشت." }
            12 -> { if(people3d.size<180) { addPerson("worker",Random.nextFloat()*80f-40f,Random.nextFloat()*80f-40f); happiness=(happiness+1).coerceAtMost(100) }; status="خانواده‌ای از سرزمین همسایه به قلمرو مهاجرت کرد." }
            13 -> { castleHp=(castleHp+12).coerceAtMost(100); status="معمار سلطنتی طرح دفاعی را بهبود داد؛ استحکام قلعه افزایش یافت." }
            14 -> { army=(army+2).coerceAtMost(999); repeat(2) { if(people3d.size<180) addPerson("guard",Random.nextFloat()*6f-3f,18f) }; status="داوطلبان تازه به سپاه پیوستند." }
            15 -> { research=(research+2).coerceAtMost(999); status="کتابخانهٔ سلطنتی دانش کهن را رمزگشایی کرد." }
            16 -> { if(enemies.isNotEmpty()) { enemies.minByOrNull { it.hp }?.let { it.hp-=8 }; status="تلهٔ دفاعی مخفی به یکی از مهاجمان آسیب زد." } else { stone=(stone+10).coerceAtMost(9999); status="مهندسان یک انبار سنگ تازه پیدا کردند." } }
            17 -> { allies=(allies+1).coerceAtMost(8); realmReputation+=4; status="فرستادهٔ همسایه پیمان دوستی پیشنهاد کرد؛ اتحاد تقویت شد." }
            18 -> { weather="مه‌آلود"; status="مه غلیظ در دره نشست؛ دشمنان دیرتر مسیر را پیدا می‌کنند." }
            19 -> { weather="طوفانی"; enemies.take(2).forEach { it.hp-=3 }; status="طوفان به اردوگاه مهاجمان آسیب زد." }
            20 -> { iron=(iron+18).coerceAtMost(9999); status="رگهٔ تازه‌ای از سنگ‌آهن در معدن کشف شد." }
            21 -> { stone=(stone+22).coerceAtMost(9999); status="سنگ‌تراشان دیواره‌ای از سنگ مرغوب پیدا کردند." }
            22 -> { wood=(wood+20).coerceAtMost(9999); status="چوب‌برها چوب مناسب ساخت‌وساز به انبار آوردند." }
            23 -> { water=(water+18).coerceAtMost(9999); happiness=(happiness+2).coerceAtMost(100); status="چشمهٔ پنهان پیدا شد؛ آب و شادی افزایش یافت." }
            24 -> { if(people3d.any { it.kind=="scout" }) { artifactCount++; completedQuests++; gold=(gold+12).coerceAtMost(9999); status="جاسوسان یادگاری باستانی یافتند و پاداش آوردند." } else { research++; status="کتیبه‌ای در کتابخانه کشف شد؛ پژوهش افزایش یافت." } }
            25 -> { villageWalls.filter { it.hp in 1..99 }.take(5).forEach { it.hp=(it.hp+20).coerceAtMost(100); it.instance.transform.setToTranslation(it.x,.85f,it.z) }; status="گروه تعمیرات اضطراری شکاف‌های دیوار را بست." }
            26 -> { happiness=(happiness+8).coerceAtMost(100); food=(food+8).coerceAtMost(9999); status="جشن پیروزی مردم را شاد کرد و مصرف انبار کاهش یافت." }
            27 -> { if(gold>=10) { gold-=10; research++; status="سرمایه‌گذاری در پژوهش نتیجه داد؛ دانش یک سطح بالا رفت." } else { wood=(wood+8).coerceAtMost(9999); status="کارگاه‌ها بدون هزینه ابزار ساده ساختند." } }
            28 -> { if(army>0) { army=(army-1).coerceAtLeast(0); happiness=(happiness-1).coerceAtLeast(0) }; status="یک گشت مرزی دیر بازگشت؛ فرماندهان گشت‌ها را بازسازمان‌دهی کردند." }
            29 -> { if(people3d.size<180 && food>10 && water>10) { addPerson("worker",Random.nextFloat()*80f-40f,Random.nextFloat()*80f-40f); food-=4; water-=3 }; status="مهاجران تازه به روستا رسیدند." }
            30 -> { treasuryLevel=(treasuryLevel+1).coerceAtMost(10); gold=(gold+8).coerceAtMost(9999); status="حسابرسی خزانه جلوی هدررفت را گرفت و درآمد افزایش یافت." }
            31 -> { if(defenseTowers.isNotEmpty()) { towerUpgradeLevel=(towerUpgradeLevel+1).coerceAtMost(8); defenseTowers.forEach { it.level=towerUpgradeLevel; buildTowerVisual(it) }; status="مهندسان برج‌ها را تقویت کردند." } else { stone=(stone+12).coerceAtMost(9999); status="نقشهٔ برج دفاعی جدید پیدا شد؛ سنگ ذخیره شد." } }
            32 -> { gold=(gold+15).coerceAtMost(9999); realmReputation+=2; status="کاروان سلطنتی مالیات منصفانه‌ای پرداخت کرد." }
            33 -> { if(food>25) { food-=10; happiness=(happiness+6).coerceAtMost(100); status="آشپزخانهٔ عمومی غذای گرم میان مردم توزیع کرد." } else { happiness=(happiness-2).coerceAtLeast(0); status="کمبود آذوقه نگرانی مردم را بالا برد." } }
            34 -> { if(water>25) { water-=8; happiness=(happiness+4).coerceAtMost(100); status="آب‌رسانی تازه محله‌های دور را به چشمه وصل کرد." } else { status="آب کم است؛ سیاست خودکار اولویت را به آب‌انبار می‌دهد." } }
            35 -> { enemies.forEach { if(kotlin.math.abs(it.x)>18f || kotlin.math.abs(it.z)>18f) it.hp-=2 }; status="گشت اژدها مهاجمان دوردست را ترساند." }
            36 -> { gold=(gold+8).coerceAtMost(9999); iron=(iron+6).coerceAtMost(9999); status="تاجر ابزار، آهن و طلا را با نرخ مطلوب مبادله کرد." }
            37 -> { if(land<40 && wood>=15 && stone>=15) { wood-=15; stone-=15; land++; rebuildCastle(); status="شورای خودکار زمین تازه‌ای برای گسترش قلعه آماده کرد." } else { realmReputation++; status="نقشه‌برداران مرزهای قلمرو را دقیق‌تر ثبت کردند." } }
            38 -> { if(castleHp<70) castleHp=(castleHp+15).coerceAtMost(100) else happiness=(happiness+3).coerceAtMost(100); status="استادکاران سلطنتی تعمیرات و نگهداری را بهبود دادند." }
            39 -> { if(people3d.any { it.kind=="worker" }) { research++; status="استادکار روستا روش کارآمدتری برای تولید ابزار یافت." } else { wood=(wood+10).coerceAtMost(9999); status="انباردارها ذخایر چوب را مرتب کردند." } }
            40 -> { season=when(season) {"بهار"->"تابستان";"تابستان"->"پاییز";"پاییز"->"زمستان";else->"بهار"}; status="تغییر فصل رخ داد: $season؛ تولید و نیازهای مردم خودکار تنظیم می‌شود." }
            41 -> { if(happiness<50) happiness=(happiness+10).coerceAtMost(100) else realmReputation+=3; status="فرمانروایی عادلانه اعتماد مردم و شهرت قلمرو را افزایش داد." }
            42 -> { if(enemies.isNotEmpty()) { enemies.minByOrNull { it.x*it.x+it.z*it.z }?.let { it.hp-=10 }; status="کمانداران نخبه به نزدیک‌ترین مهاجم ضربه زدند." } else { army=(army+1).coerceAtMost(999); status="تمرین نظامی یک نگهبان آماده‌تر ساخت." } }
            43 -> { food=(food+12).coerceAtMost(9999); water=(water+12).coerceAtMost(9999); status="انبارهای پشتیبان برای شرایط اضطراری شارژ شدند." }
            44 -> { artifactCount++; research=(research+1).coerceAtMost(999); status="سنگ‌نوشته‌ای باستانی پیدا شد؛ یک یادگار و دانش تازه به دست آمد." }
            45 -> { if(allies<8) allies++; gold=(gold+5).coerceAtMost(9999); status="دیپلماسی خودکار روابط همسایگان را بهبود داد." }
            46 -> { wood=(wood+8).coerceAtMost(9999); stone=(stone+8).coerceAtMost(9999); iron=(iron+5).coerceAtMost(9999); status="کاروان تدارکات سه نوع مادهٔ خام به قلمرو رساند." }
            47 -> { happiness=(happiness-3).coerceAtLeast(0); if(food<50) food=(food-5).coerceAtLeast(0); status="شایعه‌ای در بازار پخش شد؛ سیاست جمعیت برای آرامش فعال شد." }
            48 -> { if(people3d.size<180 && happiness>=45) { addPerson("scout",Random.nextFloat()*80f-40f,Random.nextFloat()*80f-40f); status="یک داوطلب آموزش دیده و به گروه اکتشاف پیوست." } else { gold=(gold+6).coerceAtMost(9999); status="گزارش جاسوسان پاداش مالی به همراه داشت." } }
            49 -> { if(villageWallHp<100) villageWalls.filter { it.hp<100 }.take(6).forEach { it.hp=(it.hp+15).coerceAtMost(100); it.instance.transform.setToTranslation(it.x,.85f,it.z) }; status="گروه مهندسی استحکامات پیرامونی را تقویت کرد." }
            50 -> { if(dynastyGeneration<999 && people3d.size>=25 && happiness>=50) { heirReady=true; status="وارث خاندان آمادهٔ جانشینی شد." } else { happiness=(happiness+3).coerceAtMost(100); status="مراسم سلطنتی مردم را گرد هم آورد." } }
            51 -> { worldAwayProgress++; realmReputation+=2; gold=(gold+7).coerceAtMost(9999); status="سفیران در سرزمین دوردست شهرت قلمرو را افزایش دادند." }
            52 -> { if(food>30 && water>30) { food-=6; water-=6; happiness=(happiness+5).coerceAtMost(100); status="پزشکان و آبرسانان بیماری را مهار کردند." } else { happiness=(happiness-3).coerceAtLeast(0); status="بیماری فصلی تهدیدی برای مردم است؛ ذخایر را بالا ببر." } }
            53 -> { if(iron>=10) { iron-=10; army=(army+2).coerceAtMost(999); status="آهنگران دو سلاح تازه برای سپاه ساختند." } else { iron=(iron+8).coerceAtMost(9999); status="آهنگران معدن کم‌عمق تازه‌ای کشف کردند." } }
            54 -> { if(enemies.isNotEmpty()) { enemies.forEach { it.hp-=2 }; status="طلسم نگهبان موجی از جادو به مهاجمان وارد کرد." } else { magicFlash=.8f; status="کریستال قلعه شارژ شد؛ دفاع جادویی آماده است." } }
            55 -> { wood=(wood+25).coerceAtMost(9999); status="کاروان الوار برای بازسازی خانه‌ها رسید." }
            56 -> { if(food>=10) { food-=10; happiness=(happiness+7).coerceAtMost(100) }; status="جشن نان تازه روحیهٔ مردم را بالا برد." }
            57 -> { water=(water+30).coerceAtMost(9999); status="باران کوهستانی آب‌انبارها را پر کرد." }
            58 -> { iron=(iron+24).coerceAtMost(9999); status="معدنچیان رگهٔ تازه‌ای از آهن یافتند." }
            59 -> { gold=(gold+24).coerceAtMost(9999); status="کاروان بازرگانان خراج دوردست را پرداخت." }
            60 -> { stone=(stone+30).coerceAtMost(9999); status="معدن سنگ جدیدی در مرز قلمرو کشف شد." }
            61 -> { enemies.forEach { it.hp-=4 }; status="کمانداران از برج‌ها به دشمن تیراندازی کردند." }
            62 -> { if(enemies.size<12) enemies.add(Enemy3D(30f,Random.nextFloat()*18f-9f,9+wave,ModelInstance(enemyModel),ModelInstance(enemyHeadModel))); status="پیشاهنگان دشمن به قلمرو نزدیک شدند." }
            63 -> { castleHp=(castleHp+20).coerceAtMost(100); status="استادکاران سازه‌های آسیب‌دیدهٔ قلعه را تقویت کردند." }
            64 -> { villageWalls.filter { it.hp>0 }.take(8).forEach { it.hp=(it.hp+10).coerceAtMost(100) }; status="گروه مهندسی دیوارهای پیرامونی را مرمت کرد." }
            65 -> { research=(research+3).coerceAtMost(999); status="پژوهشگران طرح تازه‌ای برای دفاع قلعه تکمیل کردند." }
            66 -> { happiness=(happiness+10).coerceAtMost(100); status="بازار جشنواره‌ای برگزار کرد و شادی بالا رفت." }
            67 -> { happiness=(happiness-7).coerceAtLeast(0); food=(food-8).coerceAtLeast(0); status="کمبود آذوقه بازار را ناآرام کرد." }
            68 -> { repeat(2) { if(people3d.size<180) addPerson("worker",Random.nextFloat()*70f-35f,Random.nextFloat()*70f-35f) }; status="خانواده‌های تازه برای زندگی به قلمرو آمدند." }
            69 -> { if(people3d.size<180) addPerson("scout",Random.nextFloat()*70f-35f,Random.nextFloat()*70f-35f); artifactCount++; status="گروه اکتشاف یادگاری باستانی پیدا کرد." }
            70 -> { army=(army+3).coerceAtMost(999); repeat(3) { if(people3d.size<180) addPerson("guard",Random.nextFloat()*8f-4f,16f) }; status="داوطلبان آموزش‌دیده به نگهبانان پیوستند." }
            71 -> { people3d.firstOrNull { it.kind=="worker" }?.kind="scout"; status="یک کارگر آموزش دید و به دیده‌بانان پیوست." }
            72 -> { people3d.firstOrNull { it.kind=="scout" }?.kind="worker"; wood=(wood+8).coerceAtMost(9999); status="دیده‌بان به روستا بازگشت و به تولید کمک کرد." }
            73 -> { if(allies<8) allies++; realmReputation+=5; status="همسایه‌ای پیمان همکاری پیشنهاد کرد." }
            74 -> { if(allies>0) allies--; gold=(gold-5).coerceAtLeast(0); status="اختلاف مرزی یکی از اتحادها را تضعیف کرد." }
            75 -> { realmReputation+=8; status="قهرمانی سپاه آوازهٔ قلمرو را پخش کرد." }
            76 -> { realmReputation=(realmReputation-4).coerceAtLeast(0); happiness=(happiness-3).coerceAtLeast(0); status="اختلاف مالیاتی شهرت دربار را کاهش داد." }
            77 -> { season="بهار"; food=(food+14).coerceAtMost(9999); status="بهار زودرس تولید غذا را تقویت کرد." }
            78 -> { season="زمستان"; wood=(wood-6).coerceAtLeast(0); status="سرمای سخت مصرف سوخت خانه‌ها را افزایش داد." }
            79 -> { weather="بارانی"; water=(water+16).coerceAtMost(9999); status="باران آب‌انبارها را پر کرد." }
            80 -> { weather="طوفانی"; enemies.take(3).forEach { it.hp-=5 }; status="طوفان اردوگاه مهاجمان را به‌هم ریخت." }
            81 -> { weather="مه‌آلود"; status="مه غلیظ حرکت نیروهای دوردست را پنهان کرد." }
            82 -> { treasuryLevel=(treasuryLevel+1).coerceAtMost(10); gold=(gold+12).coerceAtMost(9999); status="خزانه‌دار هزینه‌ها را بهینه کرد." }
            83 -> { wood=(wood+10).coerceAtMost(9999); stone=(stone+10).coerceAtMost(9999); status="کاروان مصالح ساختمانی وارد شد." }
            84 -> { iron=(iron+12).coerceAtMost(9999); army=(army+1).coerceAtMost(999); status="آهنگران سلاح تازه‌ای برای سپاه ساختند." }
            85 -> { food=(food+18).coerceAtMost(9999); water=(water+10).coerceAtMost(9999); status="انبارهای پشتیبان برای زمستان آماده شدند." }
            86 -> { if(gold>=8) { gold-=8; research=(research+2).coerceAtMost(999) } else wood=(wood+6).coerceAtMost(9999); status="کتابخانه دانش مهندسی تازه‌ای ثبت کرد." }
            87 -> { if(defenseTowers.isNotEmpty()) { defenseTowers.forEach { it.level=(it.level+1).coerceAtMost(8); buildTowerVisual(it) }; towerUpgradeLevel=(towerUpgradeLevel+1).coerceAtMost(8) }; status="مهندسان برج‌های دفاعی را ارتقا دادند." }
            88 -> { villageWalls.take(4).forEach { it.hp=(it.hp-8).coerceAtLeast(0) }; status="زمین‌لرزه به بخش‌هایی از دیوار آسیب زد." }
            89 -> { castleHp=(castleHp-8).coerceAtLeast(0); status="آتش‌سوزی به سازه‌های قلعه آسیب زد." }
            90 -> { enemies.minByOrNull { it.hp }?.hp=0; enemies.removeAll { it.hp<=0 }; status="گشتیان یک مهاجم را از پا درآوردند." }
            91 -> { enemies.forEach { it.hp=(it.hp-2).coerceAtLeast(0) }; status="طلسم دفاعی به مهاجمان آسیب زد." }
            92 -> { if(enemies.size<12) enemies.add(Enemy3D(-30f,Random.nextFloat()*20f-10f,12+wave,ModelInstance(enemyModel),ModelInstance(enemyHeadModel))); status="گروه مهاجم تازه از مرز غربی دیده شد." }
            93 -> { artifactCount++; completedQuests++; research=(research+1).coerceAtMost(999); status="لوح باستانی یک مأموریت را تکمیل کرد." }
            94 -> { achievementCount++; realmReputation+=3; gold=(gold+6).coerceAtMost(9999); status="مدیریت پایدار قلمرو پاداش گرفت." }
            95 -> { dynastyTimer+=12f; if(people3d.size>=20) heirReady=true; status="شورای سلطنتی دربارهٔ جانشینی تشکیل جلسه داد." }
            96 -> { if(people3d.size<180 && food>5 && water>5) { addPerson("worker",Random.nextFloat()*60f-30f,Random.nextFloat()*60f-30f); food-=3; water-=2 }; status="مهاجری تازه به قلعه رسید." }
            97 -> { happiness=(happiness+5).coerceAtMost(100); food=(food+5).coerceAtMost(9999); status="آشپزخانهٔ عمومی به نیازمندان غذا رساند." }
            98 -> { people3d.firstOrNull { it.kind=="worker" }?.kind="guard"; army=(army+1).coerceAtMost(999); status="نگهبان ذخیره برای حفاظت از دروازه آموزش دید." }
            99 -> { if(wood>=10 && stone>=8) { wood-=10; stone-=8; castleHp=(castleHp+10).coerceAtMost(100) }; status="تعمیرات فوری استحکام قلعه را افزایش داد." }
            100 -> { water=(water+20).coerceAtMost(9999); happiness=(happiness+2).coerceAtMost(100); status="چاه آب تازه‌ای نزدیک شهر کشف شد." }
            101 -> { iron=(iron+10).coerceAtMost(9999); stone=(stone+12).coerceAtMost(9999); status="کارگران رگهٔ سنگ و آهن کشف کردند." }
            102 -> { if(allies>0) { gold=(gold+15).coerceAtMost(9999); food=(food+10).coerceAtMost(9999) } else realmReputation+=2; status="قرارداد تبادل کالا با همسایه بررسی شد." }
            103 -> { if(land<40 && wood>=20 && stone>=15) { wood-=20; stone-=15; land++; rebuildCastle() }; status="نقشه‌برداران زمین تازه‌ای برای توسعه یافتند." }
            104 -> { magicFlash=.8f; enemies.take(4).forEach { it.hp-=6 }; status="موج آتش اهریمنی به صف مهاجمان برخورد کرد." }
            105 -> { achievementCount++; completedQuests++; artifactCount++; realmReputation+=5; gold=(gold+15).coerceAtMost(9999); status="یادگار کهن پیدا شد و پاداش افسانه‌ای دریافت شد." }
            else -> { achievementCount++; completedQuests++; realmReputation+=2; gold=(gold+10).coerceAtMost(9999); status="دستاورد تازهٔ قلمرو باز شد؛ شهرت و خزانه افزایش یافت." }
        }
        enemies.removeAll { it.hp<=0 }
    }

    private fun save() {
        Gdx.app.getPreferences("demon-save").putInteger("day",day).putInteger("land",land)
            .putInteger("wood",wood).putInteger("stone",stone).putInteger("food",food)
            .putInteger("water",water).putInteger("iron",iron).putInteger("gold",gold)
            .putInteger("army",army).putInteger("castleHp",castleHp).putInteger("people",people3d.size)
            .putInteger("research",research).putInteger("allies",allies).putInteger("happiness",happiness)
            .putInteger("wave",wave).putInteger("completedQuests",completedQuests).putInteger("artifactCount",artifactCount)
            .putInteger("dynastyGeneration",dynastyGeneration).putInteger("realmReputation",realmReputation)
            .putInteger("treasuryLevel",treasuryLevel).putInteger("achievementCount",achievementCount)
            .putInteger("dynastyGeneration",dynastyGeneration).putInteger("worldAwayProgress",worldAwayProgress)
            .putInteger("weatherIndex",when(weather) {"آرام"->0;"بارانی"->1;"مه‌آلود"->2;else->3})
            .putInteger("policyFocus",policyFocus).putInteger("civilizationAge",civilizationAge).putInteger("seasonIndex",when(season) {"بهار"->0;"تابستان"->1;"پاییز"->2;else->3})
            .putInteger("dragonlingCount", additionalDragonlings.size.coerceIn(0, 5))
            .putInteger("dragonAgeDays", dragonAgeDays).putInteger("dragonHunger", dragonHunger)
            .putInteger("dragonBond", dragonBond)
            .putInteger("forestHealth", advancedSystems.forestHealth)
            .putInteger("dragonTemperament", advancedSystems.dragonTemperament)
            .putInteger("enemyAdaptation", advancedSystems.enemyAdaptation)
            .putInteger("forestSoilMoisture", advancedSystems.soilMoisture)
            .putInteger("wildfireRisk", advancedSystems.wildfireRisk)
            .putInteger("wildfireEvents", advancedSystems.wildfireEvents)
            .putInteger("strikeCooldownDays", strikeCooldownDays)
            .putInteger("rivalBorderPressure", rivalBorderPressure)
            .putInteger("migrationCount", migrationCount)
            .putString("realmChronicle", realmChronicle.joinToString("\\n"))
            .putString("minedVoxelIds", minedVoxelIds.joinToString(","))
            .putString("placedVoxelBlocks", voxelBlocks.filter { it.placedByPlayer }
                .joinToString(";") { "${it.kind}|${it.x}|${it.z}|${it.id}" })
            .putFloat("heroX", heroX).putFloat("heroZ", heroZ)
            .putBoolean("roamingMode", roamingMode)
            .putLong("savedAtMs", System.currentTimeMillis()).flush()
        status="پیشرفت بازی به‌صورت خودکار ذخیره شد."
    }
    private fun loadSave() {
        val p=Gdx.app.getPreferences("demon-save")
        val savedAtMs = p.getLong("savedAtMs", 0L)
        day=p.getInteger("day",1);land=p.getInteger("land",1);civilizationAge=p.getInteger("civilizationAge",0).coerceIn(0,5);wood=p.getInteger("wood",120)
        heroX=p.getFloat("heroX",0f).coerceIn(-92f,92f)
        heroZ=p.getFloat("heroZ",11f).coerceIn(-92f,92f)
        roamingMode=p.getBoolean("roamingMode",false)
        if(roamingMode) { heroAutoCombat=false; cameraDistance=10f; cameraElevation=22f; cameraTargetX=heroX; cameraTargetZ=heroZ }
        stone=p.getInteger("stone",90);food=p.getInteger("food",100);water=p.getInteger("water",100)
        iron=p.getInteger("iron",30);gold=p.getInteger("gold",50);army=p.getInteger("army",8)
        castleHp=p.getInteger("castleHp",100)
        research=p.getInteger("research",0); allies=p.getInteger("allies",0)
        happiness=p.getInteger("happiness",72); wave=p.getInteger("wave",0)
        completedQuests=p.getInteger("completedQuests",0); artifactCount=p.getInteger("artifactCount",0)
        dynastyGeneration=p.getInteger("dynastyGeneration",1); realmReputation=p.getInteger("realmReputation",0)
        treasuryLevel=p.getInteger("treasuryLevel",1)
        achievementCount=p.getInteger("achievementCount",0)
        worldAwayProgress=p.getInteger("worldAwayProgress",0)
        policyFocus=p.getInteger("policyFocus",0).coerceIn(0,3)
        dynastyGeneration=p.getInteger("dynastyGeneration",dynastyGeneration)
        weather=when(p.getInteger("weatherIndex",0)) {1->"بارانی";2->"مه‌آلود";3->"طوفانی";else->"آرام"}
        season=when(p.getInteger("seasonIndex",0)) {1->"تابستان";2->"پاییز";3->"زمستان";else->"بهار"}
        dragonAgeDays = p.getInteger("dragonAgeDays", 1).coerceIn(1, 3650)
        dragonHunger = p.getInteger("dragonHunger", 18).coerceIn(0, 100)
        dragonBond = p.getInteger("dragonBond", 55).coerceIn(0, 100)
        advancedSystems.restore(
            p.getInteger("forestHealth", 82),
            p.getInteger("dragonTemperament", 64),
            p.getInteger("enemyAdaptation", 0),
            p.getInteger("forestSoilMoisture", 62),
            p.getInteger("wildfireRisk", 8),
            p.getInteger("wildfireEvents", 0)
        )
        strikeCooldownDays = p.getInteger("strikeCooldownDays", 0).coerceIn(0, 3)
        rivalBorderPressure = p.getInteger("rivalBorderPressure", 0).coerceIn(0, 20)
        migrationCount = p.getInteger("migrationCount", 0).coerceAtLeast(0)
        realmChronicle.clear()
        p.getString("realmChronicle", "").split("\\n").filter { it.isNotBlank() }.takeLast(12).forEach { realmChronicle.addLast(it) }
        val count=p.getInteger("people",people3d.size).coerceIn(15,180)
        while(people3d.size>count) people3d.removeAt(people3d.lastIndex)
        while(people3d.size<count) addPerson("worker",Random.nextFloat()*10f-5f,Random.nextFloat()*10f-5f)
        val nowMs = System.currentTimeMillis()
        val offlineDays = if (savedAtMs > 0L && nowMs > savedAtMs)
            (((nowMs - savedAtMs) / 120_000L).coerceIn(0L, 120L)).toInt() else 0
        if (offlineDays > 0) applyOfflineProgress(offlineDays)
        rebuildCastle()
        applyCivilizationVisuals()
        // Refresh the timestamp immediately so the same absence is never counted twice.
        save()
        if (offlineDays > 0) status = "قلمرو در غیاب تو $offlineDays روز پیشرفت کرد؛ منابع و فصل‌ها به‌روز شدند."
    }

    private fun applyOfflineProgress(daysAway: Int) {
        repeat(daysAway) {
            day++
            val workers = people3d.count { it.kind == "worker" }
            val scouts = people3d.count { it.kind == "scout" }
            food = (food + workers / 2 + scouts - maxOf(1, people3d.size / 8)).coerceIn(0, 9999)
            water = (water + 12 + land + workers / 4 + research / 2 + scouts / 2 - maxOf(1, people3d.size / 10)).coerceIn(0, 9999)
            wood = (wood + (workers / 3) * (1 + research / 3)).coerceIn(0, 9999)
            stone = (stone + (workers / 5) * (1 + research / 3)).coerceIn(0, 9999)
            iron = (iron + maxOf(2, land + workers / 18 + research)).coerceIn(0, 9999)
            gold = (gold + scouts / 3).coerceIn(0, 9999)
            if (day % 4 == 0) season = when (season) {
                "بهار" -> "تابستان"
                "تابستان" -> "پاییز"
                "پاییز" -> "زمستان"
                else -> "بهار"
            }
            if (season == "زمستان") {
                food = (food - workers / 3).coerceAtLeast(0)
                happiness = (happiness - 2).coerceAtLeast(0)
            } else happiness = (happiness + 1).coerceAtMost(100)
            if (day % 3 == 0 && food > 20 && water > 20 && people3d.size < 180) {
                addPerson("worker", Random.nextFloat() * 10f - 5f, Random.nextFloat() * 10f - 5f)
                food = (food - 5).coerceAtLeast(0)
                water = (water - 4).coerceAtLeast(0)
            }
            if (day % 5 == 0) {
                worldAwayProgress++
                realmReputation = (realmReputation + 1).coerceAtMost(9999)
                if (worldAwayProgress % 3 == 0) gold = (gold + 5).coerceAtMost(9999)
            }
            if (day % 7 == 0 && people3d.size >= 25 && happiness >= 55) heirReady = true
            // Offline raids are bounded and infrequent; an absent player can return to a damaged castle.
            if (day % 11 == 0 && Random.nextFloat() < .35f) {
                val guardCount = people3d.count { it.kind == "guard" }
                if (guardCount < maxOf(1, army / 2)) castleHp = (castleHp - 2).coerceAtLeast(0)
                else castleHp = (castleHp - 1).coerceAtLeast(0)
            }
        }
        worldAwayProgress = (worldAwayProgress + daysAway).coerceAtMost(999999)
    }

    override fun dispose() {
        batch.dispose()
        listOf(groundModel,tileA,tileB,voxelWoodBlockModel,voxelDirtBlockModel,voxelCrystalBlockModel,wallModel,platformModel,throneBaseModel,towerModel,towerDarkModel,towerFloorModel,houseRoofModel,doorModel,houseWindowModel,timberBeamModel,windowFrameModel,roofRidgeModel,farmFurrowModel,cropSproutModel,grassTuftModel,guardHelmetModel,guardShieldModel,guardWeaponModel,leatherStrapModel,workerMarkerModel,guardMarkerModel,scoutMarkerModel,rainDropModel,snowFlakeModel,stonePaverModel,bushModel,roofModel,spikeModel,enemyModel,defenseTowerModel,towerBaseModel,towerDeckModel,crenelModel,campModel,houseModel,fountainModel,farmModel,workshopModel,kitchenModel,villageWallModel,archerPostModel,boltModel,blackMagicModel,orbModel,treeModel,treeTrunkModel,treeCrownModel,treeUpperCrownModel,windowGlowModel,bannerModel,roadModel,mineModel,oreModel,ironOreModel,stoneOreModel,goldOreModel,forgeModel,forgeRoofModel,anvilModel,chimneyModel,horseBodyModel,horseHeadModel,riderModel,riderHeadModel,dragonBodyModel,dragonWingModel,dragonHeadModel,dragonSnoutModel,dragonHornModel,dragonSpikeModel,dragonTailModel,dragonNeckModel,dragonLegModel,dragonEyeModel,dragonJawModel,workerBody,guardBody,scoutBody,skinModel,legModel,armModel,shadowModel).forEach { it.dispose() }
        civilizationVisualModels.forEach { it.dispose() }
        biomeModels.forEach { it.dispose() }
        groundTexture.dispose(); stoneTexture.dispose(); woodTexture.dispose()
    }
}
